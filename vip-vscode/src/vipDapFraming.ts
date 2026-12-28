/**
 * The framing `vipDA.exe` uses on its standard input and output. It is not the `Content-Length`
 * framing of the Debug Adapter Protocol: the header is `ContentLength: <n>` (no hyphen) and the
 * header lines end in CR CR LF, because the adapter writes text through a pipe that turns every
 * LF into CR LF. The length `n` is the length of the body without carriage returns; on the wire
 * the body has CR LF line endings. VS Code speaks standard DAP framing, so the bridge translates
 * between the two.
 */

/** The header terminator `vipDA.exe` writes: `\r\r\n\r\r\n`. */
const VIP_TERMINATOR = Buffer.from("\r\r\n\r\r\n", "ascii");

/** The standard DAP header terminator, accepted as a fallback. */
const DAP_TERMINATOR = Buffer.from("\r\n\r\n", "ascii");

/** A message in the Visual Prolog adapter's framing. */
export function encodeVipDap(message: unknown): Buffer {
    const body = Buffer.from(JSON.stringify(message), "utf8");
    const header = Buffer.from(`ContentLength: ${body.length}\r\r\n\r\r\n`, "ascii");
    return Buffer.concat([header, body]);
}

/** Decodes a stream of messages in the Visual Prolog adapter's framing. */
export class VipDapDecoder {
    private buffer: Buffer = Buffer.alloc(0);

    /** Adds a chunk of the adapter's output and returns every complete message in it. */
    push(chunk: Buffer): unknown[] {
        this.buffer = this.buffer.length === 0 ? chunk : Buffer.concat([this.buffer, chunk]);
        const messages: unknown[] = [];
        for (;;) {
            const header = this.findHeader();
            if (!header) {
                break;
            }
            const match = /ContentLength\s*:\s*(\d+)/i.exec(header.text);
            if (!match) {
                // Not a frame this decoder knows: drop the header and look for the next one.
                this.buffer = this.buffer.subarray(header.end);
                continue;
            }
            const length = parseInt(match[1], 10);
            const bytes: number[] = [];
            let pos = header.end;
            while (pos < this.buffer.length && bytes.length < length) {
                const byte = this.buffer[pos++];
                if (byte !== 0x0d) {
                    bytes.push(byte);
                }
            }
            if (bytes.length < length) {
                break;
            }
            this.buffer = this.buffer.subarray(pos);
            messages.push(JSON.parse(Buffer.from(bytes).toString("utf8")));
        }
        return messages;
    }

    /** The header at the start of the buffer and the offset where its body starts. */
    private findHeader(): { text: string; end: number } | undefined {
        const vip = this.buffer.indexOf(VIP_TERMINATOR);
        const dap = this.buffer.indexOf(DAP_TERMINATOR);
        let at = -1;
        let width = 0;
        if (vip >= 0 && (dap < 0 || vip <= dap)) {
            at = vip;
            width = VIP_TERMINATOR.length;
        } else if (dap >= 0) {
            at = dap;
            width = DAP_TERMINATOR.length;
        }
        if (at < 0) {
            return undefined;
        }
        return { text: this.buffer.subarray(0, at).toString("ascii"), end: at + width };
    }
}
