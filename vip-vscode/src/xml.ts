/**
 * A small tolerant XML reader for the files Visual Prolog keeps its projects in (`.vipprj` and
 * `.vipsln`). Besides the element tree it keeps the offset of every tag, so that a file can be
 * edited in place and what was not touched stays byte for byte as the IDE wrote it.
 */

export interface XmlElement {
    readonly name: string;
    /** In the order of the start tag. */
    readonly attributes: Readonly<Record<string, string>>;
    readonly children: readonly XmlElement[];
    /** The text between the tags with entities decoded. */
    readonly text: string;
    /**
     * Offsets in the document: of the `<` of the start tag, after the start tag, of the `<` of
     * the end tag — the start tag's for an empty element — and after the end tag. The last two
     * are -1 for an element that is never closed.
     */
    readonly start: number;
    readonly openEnd: number;
    readonly closeStart: number;
    readonly end: number;
}

interface OpenElement {
    name: string;
    attributes: Record<string, string>;
    children: OpenElement[];
    text: string;
    start: number;
    openEnd: number;
    closeStart: number;
    end: number;
    parent: OpenElement | undefined;
}

const TAG = /<!--[\s\S]*?(?:-->|$)|<\?[\s\S]*?(?:\?>|$)|<!\[CDATA\[[\s\S]*?(?:\]\]>|$)|<\/([A-Za-z_][\w.:-]*)\s*>|<([A-Za-z_][\w.:-]*)((?:\s+[\w.:-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(\/?)>/g;
const ATTRIBUTE = /([\w.:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g;

export function decodeEntities(text: string): string {
    return text.replace(/&(#x[0-9a-fA-F]+|#\d+|[A-Za-z][A-Za-z0-9]*);/g, (entity: string, body: string): string => {
        if (body[0] === "#") {
            const code = body[1] === "x" || body[1] === "X" ? parseInt(body.slice(2), 16) : parseInt(body.slice(1), 10);
            return Number.isFinite(code) && code >= 0 && code <= 0x10ffff ? String.fromCodePoint(code) : entity;
        }
        switch (body) {
            case "lt": return "<";
            case "gt": return ">";
            case "amp": return "&";
            case "quot": return '"';
            case "apos": return "'";
            default: return entity;
        }
    });
}

export function encodeAttribute(text: string): string {
    return text.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");
}

/** The text element, for writing a new one in the same way. */
export function elementText(name: string, attributes: Readonly<Record<string, string>>): string {
    const list = Object.entries(attributes).map(([key, value]) => ` ${key}="${encodeAttribute(value)}"`).join("");
    return list ? `<${name}${list} />` : `<${name} />`;
}

/** The root element, or undefined when the text has none. */
export function parseXml(text: string): XmlElement | undefined {
    const document: OpenElement = { name: "", attributes: {}, children: [], text: "", start: 0, openEnd: 0, closeStart: -1, end: -1, parent: undefined };
    let current = document;
    let last = 0;
    TAG.lastIndex = 0;
    for (let m = TAG.exec(text); m; m = TAG.exec(text)) {
        current.text += decodeEntities(text.slice(last, m.index));
        if (m[1] !== undefined) {
            // An end tag closes the nearest open element of that name; one without is ignored.
            let open: OpenElement | undefined = current;
            while (open && open !== document && open.name !== m[1]) {
                open = open.parent;
            }
            if (open && open !== document) {
                open.closeStart = m.index;
                open.end = TAG.lastIndex;
                current = open.parent as OpenElement;
            }
        } else if (m[2] !== undefined) {
            const element: OpenElement = { name: m[2], attributes: {}, children: [], text: "", start: m.index, openEnd: TAG.lastIndex, closeStart: -1, end: -1, parent: current };
            for (const a of m[3].matchAll(ATTRIBUTE)) {
                element.attributes[a[1]] = decodeEntities(a[2] ?? a[3] ?? "");
            }
            if (m[4]) {
                element.closeStart = m.index;
                element.end = TAG.lastIndex;
            }
            current.children.push(element);
            if (!m[4]) {
                current = element;
            }
        }
        last = TAG.lastIndex;
    }
    current.text += decodeEntities(text.slice(last));
    return document.children[0];
}

export function childrenOf(element: XmlElement, name: string): XmlElement[] {
    return element.children.filter((child) => child.name === name);
}

export function childOf(element: XmlElement, name: string): XmlElement | undefined {
    return element.children.find((child) => child.name === name);
}
