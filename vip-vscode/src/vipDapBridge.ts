import { ChildProcessWithoutNullStreams, spawn } from "child_process";
import * as path from "path";
import { LaunchInfo } from "./debugLaunch";
import { encodeVipDap, VipDapDecoder } from "./vipDapFraming";

/**
 * The bridge between VS Code's Debug Adapter Protocol client and `vipDA.exe`.
 *
 * Two things differ from what VS Code expects:
 *
 *  - The adapter's framing is Visual Prolog's `ContentLength:` framing, not DAP's
 *    `Content-Length:` framing (see `vipDapFraming.ts`).
 *  - The adapter's `launch` request carries a camelCase `launchInfo` object, and its `initialize`
 *    request expects `adapterID` to be `DA` and `clientID` to be the installation's
 *    `appData\_Rules` folder. Without the rules folder the adapter refuses to launch.
 *
 * The adapter also cannot read from the overlapped pipes Node creates for a child process, so it
 * is started through `vipDapPipe.ps1`, which starts it with .NET's pipes and copies bytes between
 * the two.
 */

export interface DapMessage {
    readonly [key: string]: any;
}

/** The initialize request as the Visual Prolog IDE sends it. */
export function withInitialize(message: DapMessage, rulesDirectory: string): DapMessage {
    const args = message.arguments && typeof message.arguments === "object" ? { ...message.arguments } : {};
    return { ...message, arguments: { ...args, adapterID: "DA", clientID: rulesDirectory } };
}

/** The launch request with the `launchInfo` object `vipDA.exe` reads. */
export function withLaunchInfo(message: DapMessage, launchInfo: LaunchInfo): DapMessage {
    return { ...message, arguments: { launchInfo } };
}

/** The request fields of `setBreakpoints` the bridge remembers. */
export interface SetBreakpointsRequest {
    readonly source?: { readonly path?: string; readonly name?: string };
    readonly breakpoints?: ReadonlyArray<{ readonly line?: number; readonly column?: number }>;
}

/**
 * `vipDA.exe` answers `setBreakpoints` with an empty list and reports the resolved breakpoints
 * later in a non-standard `breakpoint` event. VS Code needs one entry per requested breakpoint in
 * the response, with `verified`, to show the breakpoint as set.
 */
export function completeSetBreakpoints(response: DapMessage, request: SetBreakpointsRequest | undefined, firstId: number): DapMessage {
    if (response.success === false) {
        return response;
    }
    const body = response.body && typeof response.body === "object" ? response.body : {};
    const current = Array.isArray(body.breakpoints) ? body.breakpoints : [];
    const requested = request && Array.isArray(request.breakpoints) ? request.breakpoints : [];
    if (current.length > 0) {
        return response;
    }
    if (requested.length === 0) {
        return { ...response, body: { ...body, breakpoints: [] } };
    }
    const source = request && request.source && request.source.path ? request.source : undefined;
    const breakpoints = requested.map((breakpoint, index) => ({
        id: firstId + index,
        verified: true,
        line: breakpoint.line,
        ...(breakpoint.column !== undefined ? { column: breakpoint.column } : {}),
        ...(source ? { source } : {}),
    }));
    return { ...response, body: { ...body, breakpoints } };
}

/**
 * Fixes the adapter's `initialized` event, its non-standard `breakpoint` event, and its `threads`
 * response.
 *
 * `vipDA.exe` lists a thread as `{ "threadId": 40976, "name": "Main thread" }`; the protocol's
 * `Thread` type has `id`. VS Code keys its thread model by `id`, so without it every thread is
 * `undefined`: no call stack is requested when the program stops, and requests made from a thread
 * (`stackTrace`, `continue`, `next`, …) lose their `threadId` and the adapter exits on them.
 */
export function normalizeAdapterMessage(message: DapMessage): DapMessage {
    if (message && message.type === "event" && !message.event && message.body === "initialized") {
        return { seq: message.seq, type: "event", event: "initialized" };
    }
    if (message && message.type === "event" && message.event === "breakpoint" && message.body && message.body.reason === "touched") {
        const breakpoint = message.body.breakpoint && typeof message.body.breakpoint === "object"
            ? { verified: true, ...message.body.breakpoint }
            : message.body.breakpoint;
        return { ...message, body: { ...message.body, reason: "changed", breakpoint } };
    }
    if (message && message.type === "response" && message.command === "threads" && message.body && Array.isArray(message.body.threads)) {
        const threads = message.body.threads.map((thread: DapMessage) =>
            thread && typeof thread === "object" && thread.id === undefined && thread.threadId !== undefined
                ? { ...thread, id: thread.threadId }
                : thread,
        );
        return { ...message, body: { ...message.body, threads } };
    }
    return message;
}

/** Where the installation's rules files are; the adapter reads them from the initialize request. */
export function rulesDirectoryOf(installationDirectory: string): string {
    return path.join(installationDirectory, "appData", "_Rules") + path.sep;
}

export interface VipDapBridgeOptions {
    /** `vipDapPipe.ps1` in the extension's `resources` folder. */
    readonly pipeScript: string;
    /** The adapter executable, `vipDA.exe`. */
    readonly adapter: string;
    /** Arguments of the adapter, e.g. `/nopresent`. */
    readonly adapterArgs: readonly string[];
    /** Working directory of the adapter and the program. */
    readonly cwd: string;
    readonly rulesDirectory: string;
    readonly launchInfo: LaunchInfo;
    readonly onMessage: (message: DapMessage) => void;
    readonly onError: (message: string) => void;
    readonly onExit: (code: number | null, signal: string | null) => void;
    readonly log?: (message: string) => void;
}

/** A running `vipDA.exe` behind the framing and launch-request bridge. */
export class VipDapBridge {
    private readonly child: ChildProcessWithoutNullStreams;
    private readonly decoder: VipDapDecoder;
    private readonly pendingSetBreakpoints = new Map<number, SetBreakpointsRequest>();
    private nextBreakpointId = 1;
    private launchRequestSeq: number | undefined;
    private syntheticSeq = 1_000_000;
    /** Sequence numbers of the messages sent to VS Code: one increasing series for all of them. */
    private clientSeq = 1;
    private disposed = false;

    constructor(private readonly options: VipDapBridgeOptions) {
        this.decoder = new VipDapDecoder((text) => {
            options.onMessage({ seq: this.clientSeq++, type: "event", event: "output", body: { category: "stdout", output: text } });
        });
        const powershell = path.join(process.env.SystemRoot ?? "C:\\Windows", "System32", "WindowsPowerShell", "v1.0", "powershell.exe");
        const args = [
            "-NoProfile",
            "-NonInteractive",
            "-InputFormat",
            "None",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            options.pipeScript,
            options.adapter,
            ...options.adapterArgs,
        ];
        this.child = spawn(powershell, args, { cwd: options.cwd, stdio: ["pipe", "pipe", "pipe"], windowsHide: true });
        this.child.on("error", (error) => options.onError(`the debug adapter pipe failed: ${error.message}`));
        this.child.stdin.on("error", (error) => options.onError(`the debug adapter pipe failed: ${error.message}`));
        this.child.stdout.on("data", (chunk: Buffer) => {
            let messages: unknown[];
            try {
                messages = this.decoder.push(chunk);
            } catch (e) {
                options.onError(`the debug adapter sent unreadable data: ${e instanceof Error ? e.message : String(e)}`);
                return;
            }
            for (const message of messages) {
                const incoming = message as DapMessage;
                let normalized = normalizeAdapterMessage(incoming);
                if (normalized.type === "response" && normalized.command === "launch" && normalized.success !== false && this.launchRequestSeq !== undefined && normalized.request_seq === this.launchRequestSeq) {
                    this.launchRequestSeq = undefined;
                    // The request the Visual Prolog IDE sends right after the launch response.
                    this.send({ seq: this.syntheticSeq++, type: "request", command: "ideRequest", arguments: { request: "disabledModules", text: "[\"vipdebug.dll\"]" } });
                }
                if (normalized.type === "response" && normalized.command === "setBreakpoints" && typeof normalized.request_seq === "number") {
                    const request = this.pendingSetBreakpoints.get(normalized.request_seq);
                    this.pendingSetBreakpoints.delete(normalized.request_seq);
                    const count = request && Array.isArray(request.breakpoints) ? request.breakpoints.length : 0;
                    normalized = completeSetBreakpoints(normalized, request, this.nextBreakpointId);
                    this.nextBreakpointId += count;
                }
                // VS Code gets its own increasing sequence, so an event synthesized by the bridge
                // never leaves an adapter message with a smaller `seq` behind it.
                options.onMessage({ ...normalized, seq: this.clientSeq++ });
            }
        });
        this.child.stderr.on("data", (chunk: Buffer) => {
            const text = chunk.toString("utf8").trim();
            if (text) {
                options.log?.(`debug adapter pipe: ${text}`);
            }
        });
        this.child.on("exit", (code, signal) => {
            this.disposed = true;
            options.onExit(code, signal);
        });
    }

    /** Sends a request, response or event from VS Code to the adapter. */
    send(message: DapMessage): void {
        if (this.disposed || this.child.stdin.destroyed || !this.child.stdin.writable) {
            return;
        }
        let outgoing = message;
        if (message.type === "request" && message.command === "initialize") {
            outgoing = withInitialize(message, this.options.rulesDirectory);
        } else if (message.type === "request" && message.command === "launch") {
            outgoing = withLaunchInfo(message, this.options.launchInfo);
            this.launchRequestSeq = typeof message.seq === "number" ? message.seq : undefined;
        } else if (message.type === "request" && message.command === "setBreakpoints" && message.arguments && typeof message.arguments === "object") {
            const args = message.arguments as { source?: { path?: string }; breakpoints?: unknown };
            const source = args.source && typeof args.source.path === "string"
                ? { ...args.source, path: path.win32.normalize(args.source.path) }
                : args.source;
            outgoing = { ...message, arguments: { ...args, ...(source ? { source } : {}) } };
            if (typeof message.seq === "number") {
                this.pendingSetBreakpoints.set(message.seq, outgoing.arguments as SetBreakpointsRequest);
            }
        }
        this.child.stdin.write(encodeVipDap(outgoing), (error) => {
            if (error) {
                this.options.onError(`the debug adapter pipe failed: ${error.message}`);
            }
        });
    }

    /** Ends the adapter: closing its input makes it finish and exit. */
    dispose(): void {
        if (this.disposed) {
            return;
        }
        this.disposed = true;
        try {
            this.child.stdin.end();
        } catch {
            // The pipe is already closed.
        }
        const pid = this.child.pid;
        const timer = setTimeout(() => {
            if (this.child.exitCode === null) {
                if (pid) {
                    try {
                        const killer = spawn("taskkill", ["/pid", String(pid), "/T", "/F"], { stdio: "ignore", windowsHide: true });
                        killer.unref();
                    } catch {
                        this.child.kill();
                    }
                } else {
                    this.child.kill();
                }
            }
        }, 1500);
        timer.unref?.();
        this.child.once("exit", () => clearTimeout(timer));
    }
}
