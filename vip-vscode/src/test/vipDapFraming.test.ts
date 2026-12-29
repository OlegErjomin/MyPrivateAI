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
