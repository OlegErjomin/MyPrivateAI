import * as path from "path";
import { DapMessage, VipDapBridge, VipDapBridgeOptions } from "../vipDapBridge";

/** `vipDapPipe.ps1`, as the debug adapter factory starts it. */
export const pipeScript = path.join(__dirname, "..", "..", "resources", "vipDapPipe.ps1");

export interface SessionOptions {
    readonly adapter: string;
    readonly adapterArgs?: readonly string[];
    readonly cwd: string;
    readonly rulesDirectory: string;
    readonly launchInfo: VipDapBridgeOptions["launchInfo"];
}

/** What a session waits for. */
interface Waiter {
    readonly label: string;
    readonly matches: (message: DapMessage) => boolean;
    readonly resolve: (message: DapMessage) => void;
    readonly reject: (error: Error) => void;
    timer?: NodeJS.Timeout;
}

/**
 * A Debug Adapter Protocol client on a running bridge, driving it as VS Code does. Every message
 * is recorded; a request is answered by a promise, an event is awaited.
 */
export class DapSession {
    readonly messages: DapMessage[] = [];
    /** The text passed on as `output`, in the order it arrived. */
    readonly output: string[] = [];
    readonly errors: string[] = [];
    /** What the adapter wrote to its error stream. */
    readonly notes: string[] = [];
    /** How the adapter ended. */
    readonly exit: Promise<{ code: number | null; signal: string | null }>;

    private readonly bridge: VipDapBridge;
    private readonly pending = new Map<number, Waiter>();
    private readonly events: Waiter[] = [];
    private readonly consumed = new WeakSet<DapMessage>();
    private seq = 1;
    private resolveExit!: (ended: { code: number | null; signal: string | null }) => void;

    constructor(options: SessionOptions) {
        this.exit = new Promise((resolve) => {
            this.resolveExit = resolve;
        });
        this.bridge = new VipDapBridge({
            pipeScript,
            adapter: options.adapter,
            adapterArgs: options.adapterArgs ?? [],
            cwd: options.cwd,
            rulesDirectory: options.rulesDirectory,
            launchInfo: options.launchInfo,
            onMessage: (message) => this.receive(message),
            onError: (message) => this.errors.push(message),
            onExit: (code, signal) => {
                for (const waiter of this.waiting()) {
                    this.fail(waiter, new Error(`the adapter exited while ${waiter.label} was waited for (code ${code ?? "-"}, signal ${signal ?? "-"})`));
                }
                this.resolveExit({ code, signal });
            },
            log: (message) => this.notes.push(message),
        });
    }

    /** Sends a request and answers with its response. */
    request(command: string, args: unknown = {}, timeout = 30000): Promise<DapMessage> {
        const seq = this.seq++;
        const response = this.wait(`the ${command} response`, timeout, (waiter) => this.pending.set(seq, waiter), (message) => message.type === "response" && message.request_seq === seq);
        this.bridge.send({ seq, type: "request", command, arguments: args });
        return response;
    }

    /**
     * The next event `matches` — or one that arrived earlier and was not taken yet, so that a
     * session does not depend on whether the event was awaited before or after it came.
     */
    event(matches: (event: DapMessage) => boolean, label: string, timeout = 30000): Promise<DapMessage> {
        const earlier = this.messages.find((message) => message.type === "event" && matches(message) && !this.consumed.has(message));
        if (earlier) {
            this.consumed.add(earlier);
            return Promise.resolve(earlier);
        }
        return this.wait(label, timeout, (waiter) => this.events.push(waiter), (message) => message.type === "event" && matches(message));
    }

    /** Ends the adapter and lets go of what is still waited for. */
    dispose(): void {
        this.bridge.dispose();
        for (const waiter of this.waiting()) {
            this.fail(waiter, new Error(`the session was disposed while ${waiter.label} was waited for`));
        }
    }

    /**
     * Ends the adapter and waits for it to be gone, so that nothing holds its working folder.
     * Answers how it ended, or nothing when it did not within ten seconds.
     */
    async close(): Promise<{ code: number | null; signal: string | null } | undefined> {
        this.dispose();
        let timer: NodeJS.Timeout | undefined;
        const ended = await Promise.race([
            this.exit,
            new Promise<undefined>((resolve) => {
                timer = setTimeout(() => resolve(undefined), 10000);
            }),
        ]);
        clearTimeout(timer);
        return ended;
    }

    private receive(message: DapMessage): void {
        this.messages.push(message);
        if (message.type === "event" && message.event === "output") {
            this.output.push(String(message.body?.output ?? ""));
        }
        if (message.type === "response") {
            const waiter = typeof message.request_seq === "number" ? this.pending.get(message.request_seq) : undefined;
            if (waiter) {
                this.pending.delete(message.request_seq);
                this.finish(waiter, message);
                return;
            }
        }
        const index = this.events.findIndex((waiter) => waiter.matches(message));
        if (index >= 0) {
            const [waiter] = this.events.splice(index, 1);
            this.consumed.add(message);
            this.finish(waiter, message);
        }
    }

    /** A promise for the first message `matches`; `add` puts the waiter where the message finds it. */
    private wait(label: string, timeout: number, add: (waiter: Waiter) => void, matches: (message: DapMessage) => boolean): Promise<DapMessage> {
        let resolve!: (message: DapMessage) => void;
        let reject!: (error: Error) => void;
        const promise = new Promise<DapMessage>((res, rej) => {
            resolve = res;
            reject = rej;
        });
        const waiter: Waiter = { label, matches, resolve, reject };
        waiter.timer = setTimeout(() => {
            this.forget(waiter);
            this.fail(waiter, new Error([
                `timeout waiting for ${label}`,
                `${this.messages.length} messages so far`,
                this.errors.length ? `errors: ${this.errors.join("; ")}` : "",
                this.notes.length ? `adapter stderr: ${this.notes.join(" | ").slice(0, 300)}` : "",
            ].filter(Boolean).join("; ")));
        }, timeout);
        add(waiter);
        // A rejection that nobody awaits (a request sent and not waited for when the test fails
        // elsewhere) must not end the test as an unhandled rejection.
        promise.catch(() => undefined);
        return promise;
    }

    private waiting(): Waiter[] {
        return [...this.pending.values(), ...this.events];
    }

    private forget(waiter: Waiter): void {
        for (const [seq, pending] of this.pending) {
            if (pending === waiter) {
                this.pending.delete(seq);
            }
        }
        const index = this.events.indexOf(waiter);
        if (index >= 0) {
            this.events.splice(index, 1);
        }
    }

    private fail(waiter: Waiter, error: Error): void {
        clearTimeout(waiter.timer);
        waiter.reject(error);
    }

    private finish(waiter: Waiter, message: DapMessage): void {
        clearTimeout(waiter.timer);
        waiter.resolve(message);
    }
}
