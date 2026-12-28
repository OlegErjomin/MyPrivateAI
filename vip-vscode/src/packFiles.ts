import { Insertion, applyInsertion, lineEnding, lineStarts } from "./edit";

/**
 * Package files (`.pack`) and package headers (`.ph`) are lists of `#include @"file"` lines, and
 * the IDE groups them with comment lines that name the parts of the file:
 *
 *     #include @"utils\utils.ph"      #requires @"utils\utils.pack"
 *     % privately used packages       % publicly used packages
 *     #include @"pfc\core.ph"         #include @"pfc\core.ph"
 *     % implementations               % exported interfaces
 *     #include @"utils\utils.pro"     % exported classes
 *                                      #include @"utils\utils.cl"
 *
 * A source file is included by its path relative to the project's directory.
 */

/** What a source file declares: an implementation (`.pro`), a class (`.cl`) or an interface (`.i`). */
export type SourceKind = "implementation" | "class" | "interface";

export const SOURCE_EXTENSION: Readonly<Record<SourceKind, string>> = { implementation: ".pro", class: ".cl", interface: ".i" };

export interface Include {
    /** `include` or `requires`, as written after the `#`. */
    readonly directive: string;
    /** The file inside `@"..."`. */
    readonly file: string;
    /** Offsets in the document: of the `#` and after the closing quote. */
    readonly start: number;
    readonly end: number;
    /** 0-based. */
    readonly line: number;
}

const INCLUDE = /^[ \t]*#[ \t]*(include|requires)[ \t]+@"((?:[^"\r\n]|"")*)"/;
/** The comment line that names the part of the file a kind of source file goes to. */
const PART: Readonly<Record<SourceKind, string>> = { implementation: "% implementations", class: "% exported classes", interface: "% exported interfaces" };

const includeLine = (file: string): string => `#include @"${file}"`;

/** The `#include` and `#requires` lines of a package file or package header. */
export function parseIncludes(text: string): Include[] {
    const includes: Include[] = [];
    const starts = lineStarts(text);
    for (let line = 0; line < starts.length; line++) {
        const from = starts[line];
        const to = line + 1 < starts.length ? starts[line + 1] : text.length;
        const m = INCLUDE.exec(text.slice(from, to));
        if (m) {
            includes.push({ directive: m[1], file: m[2].replace(/""/g, '"'), start: from, end: from + m[0].length, line });
        }
    }
    return includes;
}

/**
 * Where a source file goes in its package: after the last include of its kind, else under the
 * comment that names its part of the file, else in a part of its own at the end.
 */
export function planInclude(text: string, kind: SourceKind, file: string): Insertion {
    const eol = lineEnding(text);
    const starts = lineStarts(text);
    /** The include on a line of its own right after line `line`. */
    const afterLine = (line: number): Insertion => {
        const end = line + 1 < starts.length ? starts[line + 1] : text.length;
        return /\r|\n/.test(text[end - 1] ?? "") ? { offset: end, text: includeLine(file) + eol } : { offset: end, text: eol + includeLine(file) };
    };
    const last = parseIncludes(text)
        .filter((other) => other.directive === "include" && other.file.toLowerCase().endsWith(SOURCE_EXTENSION[kind]))
        .pop();
    if (last) {
        return afterLine(last.line);
    }
    const part = text.split(/\r\n|\n|\r/).findIndex((line) => line.trim() === PART[kind]);
    if (part >= 0) {
        return afterLine(part);
    }
    // A blank line separates the new part from what is above it; an empty file has none of that.
    const lead = text === "" ? "" : eol + (/\r?\n$/.test(text) ? "" : eol);
    return { offset: text.length, text: `${lead}${PART[kind]}${eol}${includeLine(file)}${eol}` };
}

export function addInclude(text: string, kind: SourceKind, file: string): string {
    return applyInsertion(text, planInclude(text, kind, file));
}

type Part = readonly [title: string, files: readonly string[]];

/** The parts of a file one under the other; a blank line separates a part from files above it. */
function joinParts(parts: readonly Part[]): string {
    const eol = "\r\n";
    let text = "";
    let filesAbove = false;
    for (const [title, files] of parts) {
        text += (filesAbove ? eol : "") + title + eol + files.map((file) => includeLine(file) + eol).join("");
        filesAbove = files.length > 0;
    }
    return text;
}

/** A package file as the IDE lays it out. `header` is the package's own header, as the project sees it. */
export function newPackText(header: string, implementations: readonly string[], privatePackages: readonly string[] = []): string {
    return includeLine(header) + "\r\n\r\n" + joinParts([["% privately used packages", privatePackages], [PART.implementation, implementations]]);
}

/** A package header as the IDE lays it out. `pack` is the package file, as the project sees it. */
export function newPackageHeaderText(pack: string, classes: readonly string[], interfaces: readonly string[] = [], publicPackages: readonly string[] = []): string {
    return `#requires @"${pack}"\r\n` + joinParts([["% publicly used packages", publicPackages], [PART.interface, interfaces], [PART.class, classes]]);
}
