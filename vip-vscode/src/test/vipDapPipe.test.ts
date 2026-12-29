import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import * as assert from "node:assert/strict";
import { test } from "node:test";
import { DapMessage } from "../vipDapBridge";
import { launchInfo } from "../debugLaunch";
import { DapSession } from "./dapSession";

/**
 * A stand-in for `vipDA.exe`: it speaks the adapter's framing on its standard streams, answers
 * the requests a session makes, and writes text outside frames in the chunks a test asks for.
 */
const standIn = String.raw`"use strict";

const terminator = Buffer.from("\r\r\n\r\r\n", "ascii");

// vipDA pretty-prints its JSON with CRLF and counts the body without the carriage returns.
function frameOf(message) {
    const pretty = Buffer.from(JSON.stringify(message, null, 1).replace(/\n/g, "\r\n"), "utf8");
    const count = pretty.filter((byte) => byte !== 0x0d).length;
    return Buffer.concat([Buffer.from("ContentLength: " + count + "\r\r\n\r\r\n", "ascii"), pretty]);
}

let seq = 0;
const frame = (message) => frameOf(Object.assign({ seq: ++seq }, message));
const write = (bytes) => process.stdout.write(bytes);
const later = (ms, bytes) => setTimeout(() => write(bytes), ms);
const reply = (request, body) => write(frame(Object.assign({ type: "response", request_seq: request.seq, success: true, command: request.command }, body ? { body } : {})));

// While a frame goes out in parts, nothing else is written: as with the real adapter, the rest
// of a frame follows at once.
let splitting = false;
const held = [];

function handle(request) {
    if (splitting) {
        held.push(request);
        return;
    }
    switch (request.command) {
        case "initialize":
            reply(request, { seen: request.arguments, supportsConfigurationDoneRequest: true });
            // The form the adapter uses, without the event's name.
            write(frame({ type: "event", body: "initialized" }));
            break;
        case "launch":
            reply(request, { seen: request.arguments });
            break;
        case "setBreakpoints": {
            // Text with a blank line, then a frame that arrives in two parts.
            splitting = true;
            const whole = frame({ type: "response", request_seq: request.seq, success: true, command: "setBreakpoints", body: { breakpoints: [] } });
            write(Buffer.concat([Buffer.from("Before the stop\r\n\r\n", "latin1"), whole.subarray(0, whole.length - 12)]));
            later(200, whole.subarray(whole.length - 12));
            setTimeout(() => {
                splitting = false;
                held.splice(0).forEach(handle);
            }, 250);
            break;
        }
        case "configurationDone":
            reply(request);
            // A blank line right before a whole frame, then text that no frame follows.
            write(Buffer.concat([Buffer.from("At the stop\r\n\r\n", "latin1"), frame({ type: "event", event: "stopped", body: { reason: "breakpoint", threadId: 4242, allThreadsStopped: true } })]));
            later(50, Buffer.from("After the stop\r\n\r\n", "latin1"));
            break;
        case "threads":
            reply(request, { threads: [{ threadId: 4242, name: "Main thread" }] });
            break;
        case "stackTrace":
            reply(request, { stackFrames: [{ id: 7, name: "main::report/1", line: 25, column: 0, source: { name: "main.pro", path: "c:\\demo\\main.pro" } }], totalFrames: 1 });
            break;
        case "continue":
            reply(request, { allThreadsContinued: true });
            break;
        default:
            // The disconnect, and the requests the bridge adds.
            reply(request);
    }
}

let buffered = Buffer.alloc(0);
process.stdin.on("data", (chunk) => {
    buffered = Buffer.concat([buffered, chunk]);
    for (;;) {
        const at = buffered.indexOf(terminator);
        if (at < 0) {
            return;
        }
        const count = parseInt(/ContentLength\s*:\s*(\d+)/i.exec(buffered.subarray(0, at).toString("ascii"))[1], 10);
        if (buffered.length < at + terminator.length + count) {
            return;
        }
        const start = at + terminator.length;
        const request = JSON.parse(buffered.subarray(start, start + count).toString("utf8"));
        buffered = buffered.subarray(start + count);
        handle(request);
    }
});
process.stdin.on("end", () => process.exit(0));
`;

const notWindows = process.platform !== "win32" && "the bridge starts the adapter through PowerShell";

test("the bridge reaches an adapter through the PowerShell pipe helper, both ways", { skip: notWindows, timeout: 60000 }, async () => {
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "vip-vscode-pipe-"));
    const script = path.join(scratch, "standIn.js");
    fs.writeFileSync(script, standIn);
    const rulesDirectory = "C:\\VIP\\appData\\_Rules\\";
    const info = launchInfo("C:\\demo\\exe\\demo.exe", "C:\\demo\\exe", ["-config", "my config.json"], "C:\\demo\\demo.vipprj", "C:\\demo\\deb", false);
    const session = new DapSession({ adapter: process.execPath, adapterArgs: [script], cwd: scratch, rulesDirectory, launchInfo: info });
    try {
        const source = { path: "c:\\demo\\main.pro" };

        // What VS Code sends, and what the adapter gets instead.
        const init = await session.request("initialize", { adapterID: "visual-prolog", clientID: "vscode" });
        assert.equal(init.success, true);
        assert.deepEqual(init.body.seen, { adapterID: "DA", clientID: rulesDirectory });
        await session.event((m) => m.event === "initialized", "the initialized event");
        const launched = session.request("launch", { noDebug: false });

        const breakpoints = await session.request("setBreakpoints", { source, breakpoints: [{ line: 25 }] });
        assert.equal(breakpoints.success, true);
        assert.deepEqual(breakpoints.body.breakpoints, [{ id: 1, verified: true, line: 25, source }]);
        assert.deepEqual((await launched).body.seen, { launchInfo: info });

        await session.request("configurationDone", {});
        const stopped = await session.event((m) => m.event === "stopped", "the stopped event");
        assert.equal(stopped.body.threadId, 4242);
        const threads = await session.request("threads");
        assert.deepEqual(threads.body.threads, [{ threadId: 4242, name: "Main thread", id: 4242 }]);
        assert.equal((await session.request("stackTrace", { threadId: 4242 })).body.stackFrames[0].name, "main::report/1");
        assert.equal((await session.request("continue", { threadId: 4242 })).body.allThreadsContinued, true);
        await session.request("disconnect", {});

        // The text outside frames: whole, blank lines included, each written once.
        await session.event((m) => m.event === "output" && String(m.body.output).includes("After the stop"), "the last text");
        assert.equal(session.output.join(""), "Before the stop\r\n\r\nAt the stop\r\n\r\nAfter the stop\r\n\r\n");
        // The text in front of a frame is passed on before the frame, not after it.
        const at = (predicate: (m: DapMessage) => boolean): number => session.messages.findIndex(predicate);
        assert.ok(at((m) => m.event === "output" && m.body.output.includes("Before the stop")) < at((m) => m.type === "response" && m.command === "setBreakpoints"));
        assert.deepEqual(session.errors, []);
        assert.deepEqual(await session.close(), { code: 0, signal: null });
    } finally {
        await session.close();
    }
    fs.rmSync(scratch, { recursive: true, force: true, maxRetries: 10, retryDelay: 100 });
});
