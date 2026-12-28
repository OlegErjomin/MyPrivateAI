import { SourceKind } from "./packFiles";

/**
 * The source files of a new class, laid out as the ones of this code base: `open core` in every
 * scope, the constructor in the class declaration, a clause of its own in the implementation.
 * The files go to the folder of the package that holds them, as the IDE puts them.
 */

export type ClassKind =
    /** `name.i`, `name.cl` and `name.pro`; the class supports the interface and `new` creates its objects. */
    | "interface"
    /** The same without a constructor: for class predicates and facts only. */
    | "interface-static"
    /** `name.cl` and `name.pro`; the class supports nothing, so it cannot create objects: class predicates and facts only. */
    | "plain"
    /** `name.i` alone. */
    | "interface-only";

export const CLASS_KINDS: readonly { readonly classKind: ClassKind; readonly label: string; readonly detail: string }[] = [
    { classKind: "interface", label: "$(circuit-board) Class with interface", detail: "name.i, name.cl, name.pro — a constructor new/0 creates the objects" },
    { classKind: "interface-static", label: "$(circuit-board) Class with interface, no constructor", detail: "name.i, name.cl, name.pro — class predicates and facts only" },
    { classKind: "plain", label: "$(class) Class without interface", detail: "name.cl, name.pro — class predicates and facts only" },
    { classKind: "interface-only", label: "$(symbol-interface) Interface only", detail: "name.i" },
];

export interface SourceFile {
    /** Relative to the project's directory, with backslashes. */
    readonly file: string;
    readonly content: string;
}

export interface ClassPlan {
    readonly files: readonly SourceFile[];
    /** What the package header (`.ph`) includes: the interface and the class declaration. */
    readonly headerIncludes: readonly { readonly kind: SourceKind; readonly file: string }[];
    /** What the package file (`.pack`) includes: the implementation. */
    readonly packIncludes: readonly string[];
}

const EOL = "\r\n";
const text = (...lines: string[]): string => lines.join(EOL) + EOL;

/** A path as a project names it: relative to the project's directory, with backslashes. */
export const projectPath = (...segments: string[]): string => segments.filter(Boolean).join("\\");

export function interfaceText(name: string): string {
    return text(`interface ${name}`, "    open core", "", `end interface ${name}`);
}

export function classText(name: string, supports: string | undefined, constructor: boolean): string {
    return text(
        `class ${name}${supports ? ` : ${supports}` : ""}`,
        "    open core",
        "",
        ...(constructor ? ["constructors", "    new : ().", ""] : []),
        `end class ${name}`,
    );
}

export function implementationText(name: string, constructor: boolean): string {
    return text(
        `implement ${name}`,
        "    open core",
        "",
        "clauses",
        ...(constructor ? ["    new() :-", "        succeed.", ""] : []),
        `end implement ${name}`,
    );
}

/** A name a class can have: a lowercase identifier that is not a keyword. */
export function isClassName(name: string): boolean {
    return /^[a-z][A-Za-z0-9_]*$/.test(name) && !/^(?:class|interface|implement|end|predicates|domains|constants|facts|properties|constructors|clauses|goal|namespace|open|inherits|supports|resolve|delegate|monitor|where|from|guard)$/.test(name);
}

/**
 * The files of a class and where they go. `packageDirectory` is the folder of the package the
 * class belongs to, relative to the project's directory; a package includes a file by that path.
 */
export function planClass(name: string, kind: ClassKind, packageDirectory: string): ClassPlan {
    const file = (extension: string): string => projectPath(packageDirectory, name + extension);
    const files: SourceFile[] = [];
    const headerIncludes: { kind: SourceKind; file: string }[] = [];
    const packIncludes: string[] = [];
    if (kind !== "plain") {
        files.push({ file: file(".i"), content: interfaceText(name) });
        headerIncludes.push({ kind: "interface", file: file(".i") });
    }
    if (kind !== "interface-only") {
        const constructor = kind === "interface";
        files.push({ file: file(".cl"), content: classText(name, kind === "plain" ? undefined : name, constructor) });
        files.push({ file: file(".pro"), content: implementationText(name, constructor) });
        headerIncludes.push({ kind: "class", file: file(".cl") });
        packIncludes.push(file(".pro"));
    }
    return { files, headerIncludes, packIncludes };
}
