/**
 * Lexical helpers shared by the providers. They know just enough of the Visual Prolog lexis to
 * tell code from comments and string literals (Language Reference, Lexical Elements):
 * - a percent sign starts a comment that runs to the end of the line;
 * - slash-star comments nest, and inside them a percent comment hides the closing star-slash
 *   until the end of the line;
 * - literals in double or single quotes end at the closing quote or at the end of the line;
 * - at-strings (`@"…"`, `@(…)`, `@<…>` ...) take any non-letter character as delimiter,
 *   brackets close with their mirror, and a doubled closing character stands for one in the string.
 */

/** The closing character of an @-string: brackets mirror, everything else closes with itself. */
const CLOSER: Readonly<Record<string, string>> = { "(": ")", "[": "]", "{": "}", "<": ">", ")": "(", "]": "[", "}": "{", ">": "<" };

function lineEnd(text: string, from: number): number {
    let i = from;
    while (i < text.length && text[i] !== "\n" && text[i] !== "\r") {
        i++;
    }
    return i;
}

/** Blanks `[from, to)` in place, keeping line breaks so that positions do not move. */
type Blanker = (from: number, to: number) => void;

/** `start` is at the opening quote. Returns the index after the literal. */
function skipQuoted(text: string, quote: string, start: number, blank: Blanker): number {
    let i = start + 1;
    while (i < text.length) {
        const c = text[i];
        if (c === quote) {
            i++;
            break;
        }
        if (c === "\\") {
            i += 2;
            continue;
        }
        if (c === "\n" || c === "\r") {
            break; // a literal never continues on the next line
        }
        i++;
    }
    blank(start, i);
    return i;
}

/** `start` is at the `@`. Returns the index after the literal. */
function skipAtString(text: string, start: number, blank: Blanker): number {
    const closer = CLOSER[text[start + 1]] ?? text[start + 1];
    let i = start + 2;
    while (i < text.length) {
        if (text[i] === closer) {
            if (text[i + 1] === closer) {
                i += 2; // a doubled closing character is one character inside the string
                continue;
            }
            i++;
            break;
        }
        i++;
    }
    blank(start, i);
    return i;
}

/**
 * Returns `text` with every character of a comment or a string literal replaced by a space.
 * The result has the same length and the same line breaks, so that a position in it is the same
 * position in the original, and structural regular expressions only ever see code. With
 * `keepStrings` the literals stay — for text that is shown, where a constant's value matters.
 */
export function stripCommentsAndStrings(text: string, keepStrings = false): string {
    const out = text.split("");
    const blank: Blanker = (from, to) => {
        for (let i = from; i < to; i++) {
            if (out[i] !== "\n" && out[i] !== "\r") {
                out[i] = " ";
            }
        }
    };
    const blankLiteral: Blanker = keepStrings ? () => undefined : blank;
    let blockDepth = 0;
    let i = 0;
    while (i < text.length) {
        const c = text[i];
        if (c === "\n" || c === "\r") {
            i++;
            continue;
        }
        if (blockDepth > 0) {
            if (c === "%") {
                const end = lineEnd(text, i);
                blank(i, end);
                i = end;
            } else if (c === "/" && text[i + 1] === "*") {
                blank(i, i + 2);
                blockDepth++;
                i += 2;
            } else if (c === "*" && text[i + 1] === "/") {
                blank(i, i + 2);
                blockDepth--;
                i += 2;
            } else {
                out[i] = " ";
                i++;
            }
            continue;
        }
        if (c === "%") {
            const end = lineEnd(text, i);
            blank(i, end);
            i = end;
        } else if (c === "/" && text[i + 1] === "*") {
            blank(i, i + 2);
            blockDepth = 1;
            i += 2;
        } else if (c === '"' || c === "'") {
            i = skipQuoted(text, c, i, blankLiteral);
        } else if (c === "@" && text[i + 1] !== undefined && !/[A-Za-z0-9_\s]/.test(text[i + 1])) {
            i = skipAtString(text, i, blankLiteral);
        } else {
            i++; // code, or `@T`: a type parameter
        }
    }
    return out.join("");
}

/** Splits text into lines, dropping a leading BOM and the line terminators. */
export function splitLines(text: string): string[] {
    return (text.charCodeAt(0) === 0xfeff ? text.slice(1) : text).split(/\r\n|\n|\r/);
}
