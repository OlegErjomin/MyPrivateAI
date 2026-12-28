/**
 * An insertion into a text. The providers that change a file compute insertions instead of a new
 * text, so that the editor applies one small edit and the rest of the file — its encoding, its
 * line ends, what the IDE wrote — stays as it is.
 */
export interface Insertion {
    readonly offset: number;
    readonly text: string;
    /** How many characters of the text the insertion replaces; none when it only inserts. */
    readonly remove?: number;
}

export function applyInsertion(text: string, insertion: Insertion): string {
    return text.slice(0, insertion.offset) + insertion.text + text.slice(insertion.offset + (insertion.remove ?? 0));
}

/** The line end a text uses, CRLF when it has none. */
export function lineEnding(text: string): string {
    return text.includes("\r\n") ? "\r\n" : text.includes("\n") ? "\n" : "\r\n";
}

/** Splits a text into lines with their offsets: `starts[i]` is where line `i` begins. */
export function lineStarts(text: string): number[] {
    const starts = [0];
    for (let i = 0; i < text.length; i++) {
        if (text[i] === "\n") {
            starts.push(i + 1);
        } else if (text[i] === "\r" && text[i + 1] !== "\n") {
            starts.push(i + 1);
        }
    }
    return starts;
}

/** Splits a command line the way the Windows C runtime does: spaces separate, quotes group. */
export function splitCommandLine(commandLine: string): string[] {
    const args: string[] = [];
    const re = /\s*(?:"([^"]*)"|(\S+))/g;
    let m: RegExpExecArray | null;
    while ((m = re.exec(commandLine)) && m[0] !== "") {
        args.push(m[1] ?? m[2]);
    }
    return args;
}
