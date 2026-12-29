import * as assert from "node:assert/strict";
import { test } from "node:test";
import { encodeVipDap, VipDapDecoder } from "../vipDapFraming";

const message = { seq: 1, type: "request", command: "initialize", arguments: { adapterID: "DA" } };

test("a message is framed with ContentLength and CR CR LF header endings", () => {
    const encoded = encodeVipDap(message);
    const body = Buffer.from(JSON.stringify(message), "utf8");
    const header = Buffer.from(`ContentLength: ${body.length}\r\r\n\r\r\n`, "ascii");
    assert.deepEqual(encoded, Buffer.concat([header, body]));
    assert.deepEqual(encoded.subarray(0, header.length), header);
});

test("decoder reads one message and several messages from a chunk", () => {
    const decoder = new VipDapDecoder();
    const a = { seq: 1, type: "response", success: true };
    const b = { seq: 2, type: "event", event: "initialized" };
    assert.deepEqual(decoder.push(encodeVipDap(a)), [a]);
    assert.deepEqual(decoder.push(Buffer.concat([encodeVipDap(a), encodeVipDap(b)])), [a, b]);
});

test("the program's output before a frame is passed as text", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const a = { seq: 1, type: "response", success: true };
    assert.deepEqual(decoder.push(Buffer.concat([Buffer.from("Hello Agent\r\n"), encodeVipDap(a)])), [a]);
    assert.equal(text.join(""), "Hello Agent\r\n");
});

test("the program's output without a following frame is passed as text at once", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    assert.deepEqual(decoder.push(Buffer.from(">> ")), []);
    assert.equal(text.join(""), ">> ");
});

test("a header split across chunks is not mistaken for program output", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const a = { seq: 2, type: "event", event: "initialized" };
    const frame = encodeVipDap(a);
    const output: unknown[] = [];
    for (let i = 0; i < frame.length; i++) {
        output.push(...decoder.push(frame.subarray(i, i + 1)));
    }
    assert.deepEqual(output, [a]);
    assert.equal(text.join(""), "");
});

test("a split UTF-8 character in the program's output is reassembled", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const bytes = Buffer.from("Привет\r\n", "utf8");
    decoder.push(bytes.subarray(0, 3));
    decoder.push(bytes.subarray(3));
    assert.equal(text.join(""), "Привет\r\n");
});

test("blank lines in the program's output are kept", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const a = { seq: 3, type: "event", event: "exited" };
    // A blank line is CR LF CR LF, the terminator of a standard DAP header.
    assert.deepEqual(decoder.push(Buffer.concat([Buffer.from("First\r\n\r\n"), encodeVipDap(a)])), [a]);
    assert.deepEqual(decoder.push(Buffer.from("Second\r\n\r\nThird\r\n\r\n")), []);
    assert.equal(text.join(""), "First\r\n\r\nSecond\r\n\r\nThird\r\n\r\n");
});

test("the program's output before a frame that arrives in parts is passed once", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const a = { seq: 4, type: "event", event: "stopped", body: { reason: "breakpoint", threadId: 1 } };
    // The text, the header and the start of the body in one chunk; the rest in the next.
    const frame = encodeVipDap(a);
    const all = Buffer.concat([Buffer.from("Hello Agent\r\n"), frame]);
    const split = "Hello Agent\r\n".length + frame.indexOf("{") + 5;
    assert.deepEqual(decoder.push(all.subarray(0, split)), []);
    assert.deepEqual(decoder.push(all.subarray(split)), [a]);
    assert.equal(text.join(""), "Hello Agent\r\n");
});

test("the program's output around a frame, a byte at a time", () => {
    const text: string[] = [];
    const decoder = new VipDapDecoder((t) => text.push(t));
    const a = { seq: 5, type: "event", event: "exited" };
    const all = Buffer.concat([Buffer.from("Hello\r\n\r\nAgent\r\n"), encodeVipDap(a), Buffer.from("Bye\r\n")]);
    const output: unknown[] = [];
    for (let i = 0; i < all.length; i++) {
        output.push(...decoder.push(all.subarray(i, i + 1)));
    }
    assert.deepEqual(output, [a]);
    assert.equal(text.join(""), "Hello\r\n\r\nAgent\r\nBye\r\n");
});

test("decoder handles a frame split across chunks and CRLF in the body", () => {
    const decoder = new VipDapDecoder();
    // vipDA pretty-prints its JSON with CRLF; ContentLength counts the body without CRs.
    const body = '{\r\n"seq": 3,\r\n"type": "event",\r\n"event": "thread"\r\n}';
    const lf = body.replace(/\r/g, "");
    const frame = Buffer.concat([Buffer.from(`ContentLength: ${lf.length}\r\r\n\r\r\n`, "ascii"), Buffer.from(body, "utf8")]);
    assert.deepEqual(decoder.push(frame.subarray(0, 10)), []);
    assert.deepEqual(decoder.push(frame.subarray(10, 30)), []);
    assert.deepEqual(decoder.push(frame.subarray(30)), [{ seq: 3, type: "event", event: "thread" }]);
});
