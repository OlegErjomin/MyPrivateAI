/**
 * The framing `vipDA.exe` uses on its standard input and output. It is not the `Content-Length`
 * framing of the Debug Adapter Protocol: the header is `ContentLength: <n>` (no hyphen) and the
 * header lines end in CR CR LF, because the adapter writes text through a pipe that turns every
 * LF into CR LF. The length `n` is the length of the body without carriage returns; on the wire
 * the body has CR LF line endings. VS Code speaks standard DAP framing, so the bridge translates
 * between the two.
 */

import { StringDecoder } from "string_decoder";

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

/**
 * Decodes a stream of messages in the Visual Prolog adapter's framing.
 *
 * The debugged program shares the adapter's standard output, so the text the program writes
 * (`console::write`, …) arrives on the same stream, between the adapter's frames or right before a
 * frame header. That text is passed to `onText`, where the bridge turns it into `output` events.
 */
export class VipDapDecoder {
    private buffer: Buffer = Buffer.alloc(0);
    /** The program's text is UTF-8 and comes in arbitrary chunks; this keeps a split character. */
    private readonly text = new StringDecoder("utf8");

    constructor(private readonly onText?: (text: string) => void) {}

    /** Adds a chunk of the adapter's output and returns every complete message in it. */
    push(chunk: Buffer): unknown[] {
        this.buffer = this.buffer.length === 0 ? chunk : Buffer.concat([this.buffer, chunk]);
        const messages: unknown[] = [];
        for (;;) {
            let header = this.findHeader();
            if (!header) {
                this.flushText();
                break;
            }
            const prefix = this.buffer.subarray(0, header.at).toString("latin1");
            const match = /ContentLength\s*:\s*(\d+)/i.exec(prefix);
            if (!match) {
                // Not a frame: text outside a frame, up to and including the terminator — a
                // blank line in it; look for the next header.
                this.takeText(header.end);
                continue;
            }
            if (match.index > 0) {
                // Text outside a frame, right before the header. It is taken off the buffer at
                // once, so a frame that is still incomplete does not make the next chunk emit it
                // again.
                const text = match.index;
                this.takeText(text);
                header = { at: header.at - text, end: header.end - text };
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
    private findHeader(): { at: number; end: number } | undefined {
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
        return { at, end: at + width };
    }

    /** Passes the start of the buffer to `onText` as text outside a frame, and removes it. */
    private takeText(end: number): void {
        if (end > 0) {
            const decoded = this.text.write(this.buffer.subarray(0, end));
            if (decoded) {
                this.onText?.(decoded);
            }
        }
        this.buffer = this.buffer.subarray(end);
    }

    /**
     * Emits the text of a buffer that holds no header terminator yet — the program's output that
     * has no frame after it (a prompt, for example) — keeping a possible incomplete header.
     */
    private flushText(): void {
        if (!this.onText) {
            return;
        }
        const text = this.buffer.toString("latin1").toLowerCase();
        let keepFrom = this.buffer.length;
        const keyword = text.lastIndexOf("contentlength");
        if (keyword >= 0 && /^contentlength\s*(?::\s*\d*\s*[\r\n]*)?$/.test(text.slice(keyword))) {
            keepFrom = keyword;
        } else {
            for (let k = Math.min(14, text.length); k > 0; k--) {
                const suffix = text.slice(text.length - k);
                if ("contentlength".startsWith(suffix) || /^contentlength\s*:\s*$/.test(suffix)) {
                    keepFrom = this.buffer.length - k;
                    break;
                }
            }
        }
        this.takeText(keepFrom);
    }
}
