import { splitArguments } from "./declarations";

/**
 * What a name is at a position of a source text: itself, what qualifies it, how it is called.
 * The text is the document with comments and string literals blanked (`stripCommentsAndStrings`),
 * so a name in a comment is not there.
 */

/** How a name is reached: `scope::name`, `object:name`, or by itself. */
export type Access = "::" | ":" | "";

export interface UseSite {
    readonly name: string;
    /** The scope before `::`, as written: `list`, `pfc\pie\pie`; empty for the others. */
    readonly qualifier: string;
    readonly access: Access;
    /** The expression before `:` of an object member, as written: `This`. */
    readonly receiver: string;
    /** The arguments of the call that follows: `-1` when no parenthesis list follows. */
    readonly arity: number;
    /** Offsets of the name in the text. */
    readonly start: number;
    readonly end: number;
}

/** A call the position is an argument of. */
export interface EnclosingCall {
    readonly qualifier: string;
    readonly name: string;
    /** Which argument, from zero. */
    readonly argument: number;
}

const isNameChar = (c: string | undefined): boolean => c !== undefined && /[A-Za-z0-9_]/.test(c);
const isBlank = (c: string | undefined): boolean => c === " " || c === "\t";

/** The list that follows a name: how many arguments it has; `-1` when none follows. */
export function arityAfter(clean: string, end: number, limit = 4000): number {
    let i = end;
    while (i < clean.length && isBlank(clean[i])) {
        i++;
    }
    if (clean[i] !== "(") {
        return -1;
    }
    let depth = 0;
    let commas = 0;
    let empty = true;
    for (let k = i; k < clean.length && k - i < limit; k++) {
        const c = clean[k];
        if (c === "(" || c === "[" || c === "{") {
            depth++;
        } else if (c === ")" || c === "]" || c === "}") {
            depth--;
            if (depth === 0) {
                return empty ? 0 : commas + 1;
            }
        } else if (depth === 1 && c === ",") {
            commas++;
            empty = false;
        } else if (!isBlank(c)) {
            empty = false;
        }
    }
    return -1;
}

/** The name at `offset`, when the cursor is on it or right behind it. */
export function useSiteAt(clean: string, offset: number): UseSite | undefined {
    let end = offset;
    while (end < clean.length && isNameChar(clean[end])) {
        end++;
    }
    let start = offset;
    while (start > 0 && isNameChar(clean[start - 1])) {
        start--;
    }
    if (start === end || !/[A-Za-z_]/.test(clean[start])) {
        return undefined;
    }
    const name = clean.slice(start, end);
    let at = start;
    while (at > 0 && isBlank(clean[at - 1])) {
        at--;
    }
    let qualifier = "";
    let access: Access = "";
    let receiver = "";
    if (at >= 2 && clean[at - 1] === ":" && clean[at - 2] === ":") {
        access = "::";
        let q = at - 2;
        while (q > 0 && /[A-Za-z0-9_\\]/.test(clean[q - 1])) {
            q--;
        }
        qualifier = clean.slice(q, at - 2);
    } else if (at >= 1 && clean[at - 1] === ":" && clean[at + name.length] !== "-" && clean[at - 2] !== ":") {
        access = ":";
        let r = at - 1;
        while (r > 0 && isNameChar(clean[r - 1])) {
            r--;
        }
        receiver = clean.slice(r, at - 1);
    }
    return { name, qualifier, access, receiver, arity: arityAfter(clean, end), start, end };
}

/** The call whose arguments the position is in: `foo(a, |` is the second argument of `foo`. */
export function enclosingCall(clean: string, offset: number): EnclosingCall | undefined {
    let depth = 0;
    let commas = 0;
    for (let i = offset - 1; i >= 0; i--) {
        const c = clean[i];
        if (c === ")" || c === "]" || c === "}") {
            depth++;
        } else if (c === "(") {
            if (depth === 0) {
                let end = i;
                while (end > 0 && isBlank(clean[end - 1])) {
                    end--;
                }
                let start = end;
                while (start > 0 && isNameChar(clean[start - 1])) {
                    start--;
                }
                const site = start < end ? useSiteAt(clean, start) : undefined;
                return site && { qualifier: site.qualifier, name: site.name, argument: commas };
            }
            depth--;
        } else if (c === "," && depth === 0) {
            commas++;
        }
    }
    return undefined;
}

/** The parameters of a declaration as signature help shows them: one per argument, `...` included. */
export function parametersOf(arguments_: string): string[] {
    return arguments_ === "" ? [] : splitArguments(arguments_);
}
