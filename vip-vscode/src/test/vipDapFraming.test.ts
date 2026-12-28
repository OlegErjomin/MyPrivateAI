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
