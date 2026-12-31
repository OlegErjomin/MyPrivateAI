import { splitLines, stripCommentsAndStrings } from "./lexis";

/**
 * What a source file declares, for navigation: its scopes — class, interface, implement — with
 * the `open` directives and the interfaces they support, and what their sections declare, each
 * with the text of its declaration and the comment that documents it. It is read line by line,
 * like the structure (`structure.ts`): a scope opens with its keyword and closes with `end`, a
 * section keyword stands alone on its line, and a declaration ends with a period at the end of a
 * line — one that has not met its period continues on the next lines. Nothing is type-checked:
 * a name is what it says, and that is all navigation needs.
 */

export type ScopeKind = "class" | "interface" | "implement";
export type SectionKind = "constants" | "domains" | "predicates" | "constructors" | "properties" | "facts" | "clauses";
export type DeclarationKind = "predicate" | "constructor" | "property" | "fact" | "domain" | "constant" | "clause";

/** A line and a column, both 0-based. */
export interface Position {
    readonly line: number;
    readonly column: number;
}

export interface Declaration {
    readonly kind: DeclarationKind;
    readonly name: string;
    /** The type parameters a domain declares: `pair{A, B}` declares `pair` with `A, B`; empty for the others. */
    readonly typeParams: string;
    /** Declared in a `class` section, reached as `Scope::name` rather than through an object. */
    readonly isStatic: boolean;
    /** The declaration from its name on, comments removed, on one line; of a clause, its head. */
    readonly text: string;
    /** The arguments of a predicate, constructor or fact as written between the parentheses. */
    readonly arguments: string;
    /** How many arguments the declaration names; `-1` when it has no argument list. */
    readonly arity: number;
    /** The argument list ends with `...`: the predicate takes that many arguments or more. */
    readonly variadic: boolean;
    /** What follows `->` up to the mode; empty for a predicate without a result. */
    readonly returns: string;
    /** The mode as written; empty when the declaration leaves it to the default. */
    readonly mode: string;
    /** The comment right above or right below the declaration, its `%` and `@short`, `@detail` markers removed. */
    readonly doc: string;
    /** Of the name. */
    readonly start: Position;
    /** The line of the period that ends the declaration. */
    readonly endLine: number;
}

export interface Scope {
    readonly kind: ScopeKind;
    readonly name: string;
    /** The namespace the file declares above the scope, `pfc\pie`; empty at the top level. */
    readonly namespace: string;
    /** The interfaces after `supports` — or after the `:` of a class — without their type arguments. */
    readonly supports: readonly string[];
    /** The namespaces and scopes opened in it. */
    readonly opens: readonly string[];
    /** The comment right above the scope. */
    readonly doc: string;
    /** Of the name. */
    readonly start: Position;
    /** The line of `end class`, `end interface` or `end implement`; the last line of the scope when it is not closed. */
    readonly endLine: number;
    readonly members: readonly Declaration[];
}

/** What a line of a file is in: the scope, the namespace, and every `open` in force. */
export interface Context {
    readonly scope: Scope | undefined;
    readonly namespace: string;
    /** Of the scope and of the file. */
    readonly opens: readonly string[];
}

export interface FileDeclarations {
    readonly scopes: readonly Scope[];
    /** The `open`s outside every scope. */
    readonly opens: readonly string[];
    /** What the line is in. */
    contextAt(line: number): Context;
}

const IDENT = "[A-Za-z_][A-Za-z0-9_]*";
const LOWER = "[a-z][A-Za-z0-9_]*";

const NAMESPACE = new RegExp("^[ \\t]*namespace[ \\t]+(" + IDENT + "(?:\\\\" + IDENT + ")*)");
const SCOPE_CLOSE = /^[ \t]*end[ \t]+(?:class|interface|implement)\b/;
const SECTION = new RegExp("^[ \\t]*(class[ \\t]+)?(constants|domains|predicates|constructors|properties|facts|clauses)(?:[ \\t]*-[ \\t]*" + IDENT + ")?[ \\t]*$");
const OPEN = new RegExp("^[ \\t]*open[ \\t]+(.+)$");
// After the section keywords: `class predicates` is a section, not a class named `predicates`.
const SCOPE_OPEN = new RegExp("^[ \\t]*(class|interface|implement)[ \\t]+(" + IDENT + ")[ \\t]*(.*)$");
/** A name and the type parameters a domain may declare with it. */
const NAMED = "(" + LOWER + ")(\\{[^}\\n]*\\})?";

/** The start of an item in each section; the first two groups are the name and its type parameters. */
const ITEM_START: Readonly<Record<SectionKind, RegExp>> = {
    constants: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*(?::|=)"),
    domains: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*="),
    predicates: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*:"),
    constructors: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*:"),
    properties: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*:"),
    facts: new RegExp("^[ \\t]*" + NAMED + "[ \\t]*(?::|=)"),
    // The head of a clause; `name guard { ... }` is a guarded clause of a monitor.
    clauses: new RegExp("^[ \\t]*(" + LOWER + ")[ \\t]*(?:\\(|guard\\b)"),
};

const SECTION_ITEM: Readonly<Record<SectionKind, DeclarationKind>> = {
    constants: "constant",
    domains: "domain",
    predicates: "predicate",
    constructors: "constructor",
    properties: "property",
    facts: "fact",
    clauses: "clause",
};

const MODE = new RegExp("\\b(procedure|determ|multi|nondeterm|failure|erroneous|suspending)\\b[^]*$");
/** A flow pattern at the end of a declaration: `(i)`, `(i, o)`. */
const FLOW = /\s*\(\s*[io]\s*(?:,\s*[io]\s*)*\)\s*$/i;

const collapse = (text: string): string => text.replace(/\s+/g, " ").trim();

/** The declaration as it is shown, on one line: `length : (Elem* List) -> positive Length.`, `pair{A, B} = …`, a clause's head. */
export function signatureOf(declaration: Declaration): string {
    if (declaration.kind === "clause") {
        return declaration.text;
    }
    // A domain's type parameters are part of its text, stuck to the name: `{A, B} = …`.
    return declaration.text.startsWith("{") ? declaration.name + declaration.text : declaration.name + " " + declaration.text;
}

/** The comma-separated parts of a list, the commas inside brackets aside. */
export function splitArguments(text: string): string[] {
    const parts: string[] = [];
    let depth = 0;
    let start = 0;
    for (let i = 0; i < text.length; i++) {
        const c = text[i];
        if (c === "(" || c === "[" || c === "{") {
            depth++;
        } else if (c === ")" || c === "]" || c === "}") {
            depth = Math.max(0, depth - 1);
        } else if (c === "," && depth === 0) {
            parts.push(text.slice(start, i));
            start = i + 1;
        }
    }
    parts.push(text.slice(start));
    return parts.map((part) => part.trim());
}

/** Where the bracket opened at `open` closes; `-1` when it never does. */
function matchingBracket(text: string, open: number): number {
    let depth = 0;
    for (let i = open; i < text.length; i++) {
        const c = text[i];
        if (c === "(" || c === "[" || c === "{") {
            depth++;
        } else if (c === ")" || c === "]" || c === "}") {
            depth--;
            if (depth === 0) {
                return i;
            }
        }
    }
    return -1;
}

/** The clause head: up to the `:-` at depth zero that separates it from the body. */
function headOf(text: string): string {
    let depth = 0;
    for (let i = 0; i + 1 < text.length; i++) {
        const c = text[i];
        if (c === "(" || c === "[" || c === "{") {
            depth++;
        } else if (c === ")" || c === "]" || c === "}") {
            depth = Math.max(0, depth - 1);
        } else if (depth === 0 && c === ":" && text[i + 1] === "-") {
            return text.slice(0, i);
        }
    }
    return text;
}

interface Signature {
    readonly text: string;
    readonly arguments: string;
    readonly arity: number;
    readonly variadic: boolean;
    readonly returns: string;
    readonly mode: string;
}

/**
 * What a declaration says of itself: for a predicate, constructor or fact the arguments, their
 * number, the result and the mode; for a clause, its head.
 */
function describe(kind: DeclarationKind, name: string, raw: readonly string[], start: Position): Signature {
    // A clause's head is shown with its name, a declaration from its name on.
    const from = kind === "clause" ? start.column : start.column + name.length;
    const whole = collapse(stripCommentsAndStrings([raw[0].slice(from), ...raw.slice(1)].join("\n"), true));
    const none: Signature = { text: whole, arguments: "", arity: -1, variadic: false, returns: "", mode: "" };
    if (kind === "clause") {
        const head = collapse(headOf(whole).replace(/\.\s*$/, ""));
        const open = head.indexOf("(");
        const close = open < 0 ? -1 : matchingBracket(head, open);
        const arguments_ = close < 0 ? "" : head.slice(open + 1, close).trim();
        return { text: head, arguments: arguments_, arity: arguments_ === "" ? 0 : splitArguments(arguments_).length, variadic: false, returns: "", mode: "" };
    }
    if (kind === "constant" || kind === "domain" || kind === "property") {
        return none;
    }
    const colon = whole.indexOf(":");
    const rest = colon < 0 ? "" : whole.slice(colon + 1).trimStart();
    const close = rest[0] === "(" ? matchingBracket(rest, 0) : -1;
    if (close < 0) {
        return none;
    }
    const arguments_ = rest.slice(1, close).trim();
    const parameters = arguments_ === "" ? [] : splitArguments(arguments_);
    // The attributes in brackets and the `language` clause that may end a declaration.
    let after = rest.slice(close + 1).replace(/\.\s*$/, "").replace(/\s*(?:\[[^\]]*\]\s*)+$/, "").replace(/\s*\blanguage\b[^]*$/i, "");
    const mode = MODE.exec(after);
    if (mode) {
        after = after.slice(0, mode.index);
    }
    return {
        text: whole,
        arguments: arguments_,
        arity: parameters.filter((part) => part !== "...").length,
        variadic: parameters[parameters.length - 1] === "...",
        returns: after.replace(/^\s*->/, "").replace(FLOW, "").trim(),
        mode: mode ? mode[1] : "",
    };
}

/** The text of comment lines: the `%` and the `@short`, `@detail` markers removed, a paragraph per tag. */
function commentText(all: readonly string[]): string {
    // A block with tags starts at its first tag: what is above is the file's header.
    const firstTag = all.findIndex((line) => /^%+\s*@(?:short|detail)\b/i.test(line.trim()));
    const lines = firstTag < 0 ? all : all.slice(firstTag);
    const paragraphs: string[] = [];
    let current: string[] = [];
    const flush = (): void => {
        if (current.length > 0) {
            paragraphs.push(current.join(" "));
            current = [];
        }
    };
    for (const line of lines) {
        const text = line.trim().replace(/^%+\s?/, "");
        if (/^@end\b/i.test(text)) {
            break;
        }
        const tag = /^@(short|detail)\b\s*/i.exec(text);
        if (tag) {
            flush();
        }
        const words = (tag ? text.slice(tag[0].length) : text).trim();
        if (words !== "") {
            current.push(words);
        }
    }
    flush();
    return paragraphs.join("\n\n");
}

const isComment = (line: string): boolean => line.trim().startsWith("%");

/** The comment lines right after a line, up to a blank line or a line that is not a comment. */
function commentAfter(raw: readonly string[], from: number): string[] {
    let i = from;
    while (i < raw.length && isComment(raw[i])) {
        i++;
    }
    return raw.slice(from, i);
}

/** The comment lines right above a line, with no blank line in between. */
function commentAbove(raw: readonly string[], to: number): string[] {
    let i = to;
    while (i > 0 && isComment(raw[i - 1])) {
        i--;
    }
    return raw.slice(i, to);
}

/** The comment block above a scope: a blank line between it and the keyword is allowed. */
function scopeDoc(raw: readonly string[], to: number): string {
    let i = to;
    while (i > 0 && raw[i - 1].trim() === "") {
        i--;
    }
    return commentText(commentAbove(raw, i));
}

/** The interfaces a `supports` list names, without their type arguments. */
const supportsOf = (list: string): string[] => splitArguments(list.replace(/^supports\b/, "").replace(/^[,:]\s*/, "")).map((part) => part.split("{")[0].trim()).filter(Boolean);

interface OpenScope {
    kind: ScopeKind;
    name: string;
    namespace: string;
    supports: string[];
    opens: string[];
    doc: string;
    start: Position;
    endLine: number;
    members: Declaration[];
}

interface OpenItem {
    kind: DeclarationKind;
    name: string;
    typeParams: string;
    isStatic: boolean;
    start: Position;
    /** The lines of the declaration so far. */
    lines: string[];
}

export function parseDeclarations(text: string): FileDeclarations {
    const raw = splitLines(text);
    const clean = splitLines(stripCommentsAndStrings(text));
    const lastLine = clean.length - 1;

    const scopes: Scope[] = [];
    const fileOpens: string[] = [];
    const namespaces: { line: number; name: string }[] = [];
    let scope: OpenScope | undefined;
    let section: { kind: SectionKind; isStatic: boolean } | undefined;
    let item: OpenItem | undefined;
    let namespace = "";

    const closeItem = (endLine: number): void => {
        if (item && scope) {
            // The comment right above the declaration — or, when the section keyword stands
            // between them, right above the keyword.
            const header = item.start.line - 1;
            const above = commentAbove(raw, item.start.line);
            const documented = above.length > 0 ? above : header >= 0 && SECTION.test(clean[header]) ? commentAbove(raw, header) : [];
            scope.members.push({
                kind: item.kind,
                name: item.name,
                typeParams: item.typeParams,
                isStatic: item.isStatic,
                doc: documented.length > 0 ? commentText(documented) : commentText(commentAfter(raw, endLine + 1)),
                start: item.start,
                endLine,
                ...describe(item.kind, item.name, item.lines, item.start),
            });
        }
        item = undefined;
    };
    const closeScope = (endLine: number): void => {
        if (scope) {
            scope.endLine = endLine;
            scopes.push(scope);
        }
        scope = undefined;
        section = undefined;
    };
    /** The list starting on this line, joined with the lines a trailing comma continues it on. */
    const continued = (first: string, line: number): { list: string; last: number } => {
        let list = first;
        let last = line;
        while (list.trim().endsWith(",") && last < lastLine) {
            list += " " + clean[++last].trim();
        }
        return { list, last };
    };

    for (let i = 0; i <= lastLine; i++) {
        const line = clean[i];
        const t = line.trim();
        if (item) {
            if (SCOPE_OPEN.test(line) || SCOPE_CLOSE.test(line) || SECTION.test(line)) {
                closeItem(i - 1); // never ended: it ends above
            } else {
                item.lines.push(raw[i]);
                if (t.endsWith(".")) {
                    closeItem(i);
                }
                continue;
            }
        }
        if (t === "") {
            continue;
        }
        let m = NAMESPACE.exec(line);
        if (m) {
            namespace = m[1];
            namespaces.push({ line: i, name: namespace });
            continue;
        }
        if (SCOPE_CLOSE.test(line)) {
            closeScope(i);
            continue;
        }
        if (SECTION.test(line)) {
            const header = SECTION.exec(line) as RegExpExecArray;
            section = { kind: header[2] as SectionKind, isStatic: !!header[1] };
            continue;
        }
        if ((m = OPEN.exec(line))) {
            const { list, last } = continued(m[1].trim(), i);
            i = last;
            (scope ? scope.opens : fileOpens).push(...splitArguments(list).filter(Boolean));
            continue;
        }
        if ((m = SCOPE_OPEN.exec(line))) {
            if (scope) {
                closeScope(i - 1); // an unclosed scope ends where the next one begins
            }
            // `supports` may stand on the line after the scope's keyword.
            const inline = m[3].trim();
            const rest = inline || (i < lastLine && /^\s*(?:supports\b|:)/.test(clean[i + 1]) ? clean[i + 1].trim() : "");
            scope = {
                kind: m[1] as ScopeKind,
                name: m[2],
                namespace,
                supports: [],
                opens: [],
                doc: scopeDoc(raw, i),
                start: { line: i, column: line.indexOf(m[0]) + m[0].indexOf(m[2]) },
                endLine: lastLine,
                members: [],
            };
            if (rest.startsWith(":") || rest.startsWith("supports")) {
                const list = continued(rest, inline ? i : i + 1);
                i = list.last;
                scope.supports.push(...supportsOf(list.list));
            }
            section = undefined;
            continue;
        }
        if (section && scope && (m = ITEM_START[section.kind].exec(line))) {
            item = { kind: SECTION_ITEM[section.kind], name: m[1], typeParams: (m[2] ?? "").slice(1, -1).trim(), isStatic: section.isStatic, start: { line: i, column: m[0].indexOf(m[1]) }, lines: [raw[i]] };
            if (t.endsWith(".")) {
                closeItem(i);
            }
        }
    }
    closeItem(lastLine);
    closeScope(lastLine);

    return {
        scopes,
        opens: fileOpens,
        contextAt(line: number): Context {
            // The innermost of the scopes that hold the line: the one that starts lowest.
            const innermost = scopes.filter((s) => s.start.line <= line && line <= s.endLine).sort((a, b) => b.start.line - a.start.line)[0];
            const inForce = [...namespaces].reverse().find((entry) => entry.line <= line);
            return { scope: innermost, namespace: inForce?.name ?? "", opens: [...(innermost?.opens ?? []), ...fileOpens] };
        },
    };
}
