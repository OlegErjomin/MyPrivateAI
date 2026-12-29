import * as assert from "node:assert/strict";
import { test } from "node:test";
import { completeSetBreakpoints, normalizeAdapterMessage, withInitialize, withLaunchInfo } from "../vipDapBridge";

test("initialize gets adapterID DA and the rules folder as clientID", () => {
    const request = { seq: 1, type: "request", command: "initialize", arguments: { adapterID: "visual-prolog", clientID: "vscode", linesStartAt1: true } };
    const out = withInitialize(request, "C:\\VIP\\appData\\_Rules\\");
    assert.deepEqual(out.arguments, {
        adapterID: "DA",
        clientID: "C:\\VIP\\appData\\_Rules\\",
        linesStartAt1: true,
    });
    assert.equal(request.arguments.adapterID, "visual-prolog", "the original message is not changed");
});

test("launch gets the launchInfo object and nothing else", () => {
    const info = { executablePath: "C:\\p\\a.exe", runArguments: "", startPath: "C:\\p", projectFilename: "C:\\p\\a.vipprj", debPath: "C:\\p\\deb", dLLPath: "", idePID: 0 };
    const out = withLaunchInfo({ seq: 2, type: "request", command: "launch", arguments: { project: "C:\\p\\a.vipprj", args: [] } }, info);
    assert.deepEqual(out.arguments, { launchInfo: info });
});

test("the adapter's malformed initialized event is corrected", () => {
    assert.deepEqual(normalizeAdapterMessage({ seq: 52, type: "event", body: "initialized" }), { seq: 52, type: "event", event: "initialized" });
    const thread = { seq: 2, type: "event", event: "thread", body: { reason: "changed" } };
    assert.equal(normalizeAdapterMessage(thread), thread);
});

test("a threads response gets the protocol's id on every thread", () => {
    const response = { seq: 70, type: "response", request_seq: 5, success: true, command: "threads", body: { threads: [{ threadId: 40976, name: "Main thread" }, { threadId: 15836, name: "ntdll.dll thread" }] } };
    const out = normalizeAdapterMessage(response);
    assert.deepEqual(out.body.threads, [
        { threadId: 40976, id: 40976, name: "Main thread" },
        { threadId: 15836, id: 15836, name: "ntdll.dll thread" },
    ]);
    assert.equal((response.body.threads[0] as { id?: number }).id, undefined, "the original message is not changed");
    const standard = { seq: 71, type: "response", command: "threads", body: { threads: [{ id: 7, name: "t" }] } };
    assert.deepEqual(normalizeAdapterMessage(standard), standard);
    const empty = { seq: 72, type: "response", command: "threads", body: { threads: [] } };
    assert.deepEqual(normalizeAdapterMessage(empty), empty);
    const other = { seq: 73, type: "response", command: "stackTrace", body: { stackFrames: [] } };
    assert.equal(normalizeAdapterMessage(other), other);
});

test("the adapter's touched breakpoint event becomes a standard changed event", () => {
    assert.deepEqual(normalizeAdapterMessage({ seq: 66, type: "event", event: "breakpoint", body: { reason: "touched", breakpoint: { verified: true, id: 1 } } }), {
        seq: 66,
        type: "event",
        event: "breakpoint",
        body: { reason: "changed", breakpoint: { verified: true, id: 1 } },
    });
});

test("an empty setBreakpoints response gets the requested breakpoints", () => {
    const request = { source: { name: "main.pro", path: "C:\\p\\main.pro" }, breakpoints: [{ line: 15 }, { line: 16, column: 5 }] };
    const response = { seq: 53, type: "response", request_seq: 3, success: true, command: "setBreakpoints", body: { breakpoints: [] } };
    const out = completeSetBreakpoints(response, request, 1);
    assert.deepEqual(out.body.breakpoints, [
        { id: 1, verified: true, line: 15, source: request.source },
        { id: 2, verified: true, line: 16, column: 5, source: request.source },
    ]);
    assert.deepEqual(completeSetBreakpoints(response, { source: request.source, breakpoints: [] }, 1).body.breakpoints, []);
    const withIds = { ...response, body: { breakpoints: [{ id: 9, verified: true }] } };
    assert.equal(completeSetBreakpoints(withIds, request, 1), withIds);
});
