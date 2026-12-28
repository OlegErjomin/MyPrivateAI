import { splitLines, stripCommentsAndStrings } from "./lexis";

/**
 * Structure of a Visual Prolog compilation unit: namespaces, scopes (class, interface, implement)
 * and goal, their sections and the items declared or defined in them. It drives the Outline view,
 * the breadcrumbs and the folding, and it is found line by line: a section keyword stands alone
 * on its line, a scope ends with `end class`, `end interface` or `end implement`, a clause or a
 * declaration ends with a period at the end of a line, and a declaration that has not met its
 * period continues on the next lines.
 */

export type NodeKind =
    | "namespace" | "goal"
    | "class" | "interface" | "implement"
    | "constants" | "domains" | "predicates" | "constructors" | "properties" | "facts" | "clauses"
    | "constant" | "domain" | "predicate" | "constructor" | "property" | "fact" | "clause";

export interface StructureNode {
    readonly kind: NodeKind;
    /** Of a scope its identifier, of a section the keyword, of an item the declared name. */
    readonly name: string;
    /** What follows the name on the declaration; for a scope also the keyword before the name. */
    readonly detail: string;
    /** First line, the doc comment of an item included. Lines are 0-based. */
    readonly startLine: number;
    /** Last line, blank trailing lines excluded. */
    readonly endLine: number;
    readonly nameLine: number;
    readonly nameColumn: number;
    readonly children: readonly StructureNode[];
}

export interface Fold {
    /** 0-based, inclusive. */
    readonly startLine: number;
    readonly endLine: number;
    /** `node`: an outline node; `block`: an if, foreach, try or match statement. */
    readonly kind: "node" | "block";
}

const SECTION_KIND: Readonly<Record<string, NodeKind>> = {
    constants: "constants", domains: "domains", predicates: "predicates", constructors: "constructors",
    properties: "properties", facts: "facts", clauses: "clauses",
};

/** The kind of the items of each section. */
const ITEM_KIND: Readonly<Record<string, NodeKind>> = {
    constants: "constant", domains: "domain", predicates: "predicate", constructors: "constructor",
    properties: "property", facts: "fact", clauses: "clause",
};

const isSection = (kind: NodeKind): boolean => kind in SECTION_KIND;
const isItem = (kind: NodeKind): boolean => (Object.values(ITEM_KIND) as NodeKind[]).includes(kind);

const IDENT = "[A-Za-z_][A-Za-z0-9_]*";

const SCOPE_OPEN = new RegExp("^[ \\t]*(?:monitor[ \\t]+)?(class|interface|implement)\\b(?:[ \\t]+(" + IDENT + "(?:\\{[^}\\n]*\\})?))?");
const SCOPE_CLOSE = /^[ \t]*end[ \t]+(class|interface|implement)\b/;
const SECTION = new RegExp("^[ \\t]*(?:class[ \\t]+)?(constants|domains|predicates|constructors|properties|facts|clauses)(?:[ \\t]*-[ \\t]*(" + IDENT + "))?[ \\t]*$");
const NAMESPACE = new RegExp("^[ \\t]*namespace[ \\t]+(" + IDENT + "(?:\\\\" + IDENT + ")*)");
const GOAL = /^[ \t]*goal\b/;

/** The start of an item in each section; the first group is the name. */
const COLON_ITEM = new RegExp("^[ \\t]*([a-z][A-Za-z0-9_]*)(?:\\{[^}\\n]*\\})?[ \\t]*:(?!-)");
const ITEM_START: Readonly<Record<string, RegExp>> = {
    constants: /^[ \t]*([a-z][A-Za-z0-9_]*)[ \t]*(?::|=)/,
    domains: /^[ \t]*([a-z][A-Za-z0-9_]*)[ \t]*=/,
    predicates: COLON_ITEM,
    constructors: COLON_ITEM,
    properties: COLON_ITEM,
    facts: COLON_ITEM,
    // The head of a clause; `name guard { ... }` is a guarded clause of a monitor.
    clauses: new RegExp("^[ \\t]*([a-z][A-Za-z0-9_]*)(?:\\{[^}\\n]*\\})?[ \\t]*(?:\\(|guard\\b)"),
};

/** The keyword that follows `end` on a line: the block it closes. */
const CLOSING_KEYWORD = /^[ \t]+(if|foreach|try|match)\b/;
/** Directives are consumed too, so that `#if` does not open a block. */
const BLOCK_TOKENS = /#[A-Za-z]+|\b(if|foreach|try|match|end)\b/g;

const DETAIL_LIMIT = 120;

function collapse(text: string): string {
    return text.replace(/\s+/g, " ").trim();
}

function clip(text: string): string {
    return text.length > DETAIL_LIMIT ? text.slice(0, DETAIL_LIMIT - 1) + "…" : text;
}

/** The lines of the text with comments and literals blanked. */
function blankLines(text: string): string[] {
    const clean = text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
    return splitLines(stripCommentsAndStrings(clean));
}

interface OpenNode {
    kind: NodeKind;
    name: string;
    detail: string;
    startLine: number;
    endLine: number;
    nameLine: number;
    nameColumn: number;
    children: OpenNode[];
}

/** The declaration after the name: the head of a clause up to `:-`, another item up to its period. */
function itemDetail(raw: readonly string[], node: OpenNode): string {
    const lines = [raw[node.nameLine].slice(node.nameColumn + node.name.length), ...raw.slice(node.nameLine + 1, node.endLine + 1)];
    const text = collapse(lines.join(" "));
    if (node.kind === "clause") {
        // The head of the clause: up to the `:-` that separates it from the body — the one inside
        // the braces of a guard does not —, a clause without a body without its period.
        let depth = 0;
        const body = text.split("").findIndex((c, i) => {
            if (c === "{") {
                depth++;
            } else if (c === "}") {
                depth = Math.max(0, depth - 1);
            }
            return depth === 0 && c === ":" && text.startsWith(":-", i);
        });
        return clip((body < 0 ? text : text.slice(0, body)).trim().replace(/\.$/, ""));
    }
    return clip(text.endsWith(".") ? text.slice(0, -1) : text);
}

export function parseStructure(text: string): readonly StructureNode[] {
    const clean = text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
    const raw = splitLines(clean);
    const blanked = splitLines(stripCommentsAndStrings(clean));

    const root: OpenNode = { kind: "namespace", name: "", detail: "", startLine: 0, endLine: 0, nameLine: 0, nameColumn: 0, children: [] };
    const stack: OpenNode[] = [root];
    let lastNonBlank = -1;

    const top = (): OpenNode => stack[stack.length - 1];
    const make = (kind: NodeKind, name: string, startLine: number, nameLine: number, nameColumn: number): OpenNode =>
        ({ kind, name, detail: "", startLine, endLine: startLine, nameLine, nameColumn, children: [] });
    /** Opens a node inside the innermost open one. */
    const push = (node: OpenNode): void => {
        top().children.push(node);
        stack.push(node);
    };
    /** Takes the node off the stack; it ends at the last non-blank line seen. */
    const popImplicit = (): OpenNode => {
        const node = stack.pop() as OpenNode;
        node.endLine = Math.max(node.endLine, lastNonBlank);
        if (isItem(node.kind)) {
            node.detail = itemDetail(raw, node);
        }
        return node;
    };

    for (let i = 0; i < blanked.length; i++) {
        const line = blanked[i];
        const t = line.trim();
        if (t === "") {
            continue;
        }
        const indent = line.length - line.trimStart().length;

        let m = NAMESPACE.exec(line);
        if (m) {
            // A namespace reaches to the end of the file or to the next namespace.
            while (stack.length > 1) {
                popImplicit();
            }
            push(make("namespace", m[1], i, i, indent + m[0].indexOf(m[1])));
        } else if ((m = SCOPE_CLOSE.exec(line))) {
            for (let k = stack.length - 1; k > 0; k--) {
                if (stack[k].kind === m[1]) {
                    while (stack.length > k + 1) {
                        popImplicit();
                    }
                    stack.pop()!.endLine = i;
                    break;
                }
            }
        } else if ((m = SECTION.exec(line))) {
            while (isItem(top().kind) || isSection(top().kind)) {
                popImplicit();
            }
            push(make(SECTION_KIND[m[1]], t, i, i, indent));
        } else if (GOAL.test(line)) {
            while (stack.length > 1) {
                popImplicit();
            }
            push(make("goal", "goal", i, i, indent));
        } else if ((m = SCOPE_OPEN.exec(line))) {
            // An unclosed scope ends where the next one begins.
            while (stack.length > 1 && top().kind !== "namespace") {
                popImplicit();
            }
            const kind = m[1] as NodeKind;
            const header = raw[i];
            if (m[2]) {
                const nameColumn = indent + m[0].length - m[2].length;
                const before = header.slice(indent, nameColumn).trim();
                const after = header.slice(nameColumn + m[2].length).trim();
                push({ ...make(kind, m[2], i, i, nameColumn), detail: collapse(before + " " + after) });
            } else {
                push({ ...make(kind, kind, i, i, indent), detail: kind });
            }
        } else if (isItem(top().kind)) {
            top().endLine = i;
            if (t.endsWith(".")) {
                popImplicit();
            }
        } else if (isSection(top().kind)) {
            m = ITEM_START[top().kind].exec(line);
            if (m) {
                // A doc comment right above belongs to the item.
                let start = i;
                while (start > 0 && blanked[start - 1].trim() === "" && raw[start - 1].trim() !== "") {
                    start--;
                }
                const node = make(ITEM_KIND[top().kind], m[1], start, i, m[0].indexOf(m[1]));
                node.endLine = i;
                push(node);
                if (t.endsWith(".")) {
                    popImplicit();
                }
            }
        }
        lastNonBlank = i;
    }
    while (stack.length > 1) {
        popImplicit();
    }
    return root.children;
}

/** Folds of the if, foreach, try and match statements in the lines of a blanked text. */
export function blockFolds(blanked: readonly string[]): Fold[] {
    const open: { keyword: string; line: number }[] = [];
    const folds: Fold[] = [];
    for (let i = 0; i < blanked.length; i++) {
        const t = blanked[i].trim();
        if (t === "") {
            continue;
        }
        BLOCK_TOKENS.lastIndex = 0;
        let m: RegExpExecArray | null;
        while ((m = BLOCK_TOKENS.exec(t))) {
            const keyword = m[1];
            if (!keyword) {
                continue; // a directive
            }
            if (keyword !== "end") {
                // A block opened after other code on its line folds from the next line, so that
                // the code it shares the line with stays visible.
                open.push({ keyword, line: m.index > 0 ? i + 1 : i });
                continue;
            }
            const closer = CLOSING_KEYWORD.exec(t.slice(m.index + m[0].length));
            if (!closer) {
                continue; // `end class` and such
            }
            BLOCK_TOKENS.lastIndex += closer[0].length; // the keyword closes, it does not open
            let k = open.length - 1;
            while (k >= 0 && open[k].keyword !== closer[1]) {
                k--;
            }
            if (k >= 0 && i > open[k].line) {
                folds.push({ startLine: open[k].line, endLine: i, kind: "block" });
            }
            if (k >= 0) {
                open.length = k;
            }
        }
    }
    return folds;
}

export function computeFolds(text: string, nodes: readonly StructureNode[] = parseStructure(text)): Fold[] {
    const folds: Fold[] = [];
    const visit = (list: readonly StructureNode[]): void => {
        for (const node of list) {
            if (node.endLine > node.startLine) {
                folds.push({ startLine: node.startLine, endLine: node.endLine, kind: "node" });
            }
            visit(node.children);
        }
    };
    visit(nodes);
    folds.push(...blockFolds(blankLines(text)));
    return folds.sort((a, b) => a.startLine - b.startLine || b.endLine - a.endLine);
}
