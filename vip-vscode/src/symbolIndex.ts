import * as fs from "fs";
import * as path from "path";
import { Context, Declaration, FileDeclarations, parseDeclarations, Scope } from "./declarations";
import { parseIncludes } from "./packFiles";
import { contains } from "./paths";
import { expandVariables, resolveProjectPath, VipProject } from "./vipProject";

/**
 * The declarations of many files, by name, and the rules that tell what a name in a file stands
 * for. Nothing here types anything: `list::length` is the `length` of the scope named `list`, and
 * a bare `length` is looked for where Visual Prolog looks for it — in the scope itself, in what
 * it supports, in what it `open`s, in its namespace — and, failing all that, among all the
 * scopes. An implementation's clauses are indexed with the declarations, so that the one leads
 * to the other.
 */

/** A scope with the file it is declared in. */
export interface ScopeEntry {
    readonly kind: "scope";
    readonly scope: Scope;
    readonly file: string;
}

/** A declaration or a clause with its scope and file. */
export interface MemberEntry {
    readonly kind: "member";
    readonly declaration: Declaration;
    readonly scope: Scope;
    readonly file: string;
}

export type Entry = ScopeEntry | MemberEntry;

/** A use of a name; `arity` is `-1` when the use does not show one. */
export interface Use {
    readonly name: string;
    readonly arity: number;
}

/** A path as the index keys it: Windows does not tell `List.cl` from `list.cl`. */
export const keyOf = (file: string): string => path.resolve(file).toLowerCase();

const isFile = (file: string): boolean => {
    try {
        return fs.statSync(file).isFile();
    } catch {
        return false;
    }
};

/** Whether a declaration can be what a use with this arity calls. */
export const takesArity = (declaration: Declaration, arity: number): boolean =>
    arity < 0 || declaration.arity < 0 || declaration.arity === arity || (declaration.variadic && arity >= declaration.arity);

/** `pfc\pie` and `pie` name the same namespace to a file in `pfc`: either ends with the other. */
const sameNamespace = (a: string, b: string): boolean => {
    const x = a.toLowerCase();
    const y = b.toLowerCase();
    return x === "" || y === "" || x === y || x.endsWith("\\" + y) || y.endsWith("\\" + x);
};

export class SymbolIndex {
    private readonly files = new Map<string, FileDeclarations>();
    private readonly entriesOfFile = new Map<string, Entry[]>();
    private readonly scopesByName = new Map<string, ScopeEntry[]>();
    private readonly scopesByNamespace = new Map<string, ScopeEntry[]>();
    private readonly membersByName = new Map<string, MemberEntry[]>();
    private readonly byScope = new WeakMap<Scope, ScopeEntry>();
    private scopes: ScopeEntry[] = [];
    private members: MemberEntry[] | undefined;

    /** The files indexed. */
    get size(): number {
        return this.files.size;
    }

    has(file: string): boolean {
        return this.files.has(keyOf(file));
    }

    /** The declarations of a file as they are indexed. */
    get(file: string): FileDeclarations | undefined {
        return this.files.get(keyOf(file));
    }

    /** Indexes a file's declarations, replacing what it had. */
    set(file: string, declarations: FileDeclarations): void {
        const key = keyOf(file);
        this.delete(file);
        this.files.set(key, declarations);
        const entries: Entry[] = [];
        for (const scope of declarations.scopes) {
            const entry: ScopeEntry = { kind: "scope", scope, file };
            this.byScope.set(scope, entry);
            entries.push(entry);
            push(this.scopesByName, scope.name, entry);
            push(this.scopesByNamespace, scope.namespace, entry);
            this.scopes.push(entry);
            for (const declaration of scope.members) {
                const member: MemberEntry = { kind: "member", declaration, scope, file };
                entries.push(member);
                push(this.membersByName, declaration.name, member);
            }
        }
        this.entriesOfFile.set(key, entries);
        this.members = undefined;
    }

    /** Indexes the text of a file. */
    add(file: string, text: string): void {
        this.set(file, parseDeclarations(text));
    }

    delete(file: string): void {
        const key = keyOf(file);
        const entries = this.entriesOfFile.get(key);
        if (!entries) {
            return;
        }
        this.entriesOfFile.delete(key);
        this.files.delete(key);
        const gone = new Set(entries);
        this.scopes = this.scopes.filter((entry) => !gone.has(entry));
        for (const [name, list] of this.scopesByName) {
            this.scopesByName.set(name, list.filter((entry) => !gone.has(entry)));
        }
        for (const [name, list] of this.scopesByNamespace) {
            this.scopesByNamespace.set(name, list.filter((entry) => !gone.has(entry)));
        }
        for (const [name, list] of this.membersByName) {
            this.membersByName.set(name, list.filter((entry) => !gone.has(entry)));
        }
        this.members = undefined;
    }

    clear(): void {
        for (const key of [...this.entriesOfFile.keys()]) {
            this.delete(key);
        }
    }

    /** The scope entries named `name`, in every namespace. */
    scopesNamed(name: string): readonly ScopeEntry[] {
        return this.scopesByName.get(name) ?? [];
    }

    /** The scopes declared in a namespace. */
    scopesIn(namespace: string): readonly ScopeEntry[] {
        return this.scopesByNamespace.get(namespace) ?? [];
    }

    /** The declarations and clauses named `name`, in every scope. */
    membersNamed(name: string): readonly MemberEntry[] {
        return this.membersByName.get(name) ?? [];
    }

    allScopes(): readonly ScopeEntry[] {
        return this.scopes;
    }

    allMembers(): readonly MemberEntry[] {
        if (!this.members) {
            this.members = [...this.membersByName.values()].flat();
        }
        return this.members;
    }

    /** The entry of a scope the index holds; undefined for one of a file not indexed. */
    entryOf(scope: Scope): ScopeEntry | undefined {
        return this.byScope.get(scope);
    }
}

function push<T>(map: Map<string, T[]>, key: string, value: T): void {
    const list = map.get(key);
    if (list) {
        list.push(value);
    } else {
        map.set(key, [value]);
    }
}

/**
 * The scopes a qualifier names: `list`, `pfc\pie\pie`, `async\asyncSocket`. The last part is the
 * scope's name, the rest its namespace; a namespace matches by its end, so `pie` finds a scope
 * declared in `pfc\pie`. An implementation is not named from outside and does not count. Of
 * several scopes by one name — `font` is four in the PFC — those in the namespaces the context
 * opens or sits in are meant; with a context that reaches none, they all are.
 */
export function scopesQualified(index: SymbolIndex, qualifier: string, context?: Context): ScopeEntry[] {
    const cut = qualifier.lastIndexOf("\\");
    const name = cut < 0 ? qualifier : qualifier.slice(cut + 1);
    const namespace = cut < 0 ? "" : qualifier.slice(0, cut);
    const found = index.scopesNamed(name).filter((entry) => entry.scope.kind !== "implement");
    if (namespace !== "") {
        return found.filter((entry) => sameNamespace(entry.scope.namespace, namespace));
    }
    if (!context) {
        return found;
    }
    const reached = (entry: ScopeEntry): boolean => entry.scope.namespace === "" || entry.scope.namespace === context.namespace || context.opens.some((open) => sameNamespace(entry.scope.namespace, open));
    const near = found.filter(reached);
    return near.length > 0 ? near : found;
}

/** What a scope supports, and what those support in turn. */
export function supportedBy(index: SymbolIndex, entry: ScopeEntry): ScopeEntry[] {
    const result: ScopeEntry[] = [];
    const visit = (from: ScopeEntry, seen: Set<ScopeEntry>): void => {
        for (const name of from.scope.supports) {
            // Of several scopes by that name, the one in the same namespace is meant.
            const found = scopesQualified(index, name).sort((a, b) => Number(b.scope.namespace === from.scope.namespace) - Number(a.scope.namespace === from.scope.namespace));
            for (const scope of found) {
                if (!seen.has(scope) && scope !== entry) {
                    seen.add(scope);
                    result.push(scope);
                    visit(scope, seen);
                }
            }
        }
    };
    visit(entry, new Set([entry]));
    return result;
}

/** The scope an implementation implements: the class or interface of its name. */
function implemented(index: SymbolIndex, entry: ScopeEntry): ScopeEntry[] {
    return scopesQualified(index, entry.scope.name).filter((scope) => sameNamespace(scope.scope.namespace, entry.scope.namespace));
}

/**
 * The scopes whose members a context can name without their scope: its own, what those
 * support, and the scopes it `open`s — a class's or an interface's members, not a namespace's.
 */
export function memberScopes(index: SymbolIndex, context: Context): ScopeEntry[] {
    const result: ScopeEntry[] = [];
    const add = (entry: ScopeEntry | undefined): void => {
        if (entry && !result.includes(entry)) {
            result.push(entry);
        }
    };
    const own = context.scope ? index.entryOf(context.scope) : undefined;
    if (own) {
        add(own);
        // `implement x`: the members of the class or interface `x` are the implementation's.
        for (const declared of own.scope.kind === "implement" ? implemented(index, own) : []) {
            add(declared);
            supportedBy(index, declared).forEach(add);
        }
        supportedBy(index, own).forEach(add);
    }
    for (const open of context.opens) {
        scopesQualified(index, open).forEach(add);
    }
    return result;
}

/** The scopes a context can name as a whole: those of the namespaces it `open`s and of its own. */
function namedScopes(index: SymbolIndex, context: Context): ScopeEntry[] {
    const result: ScopeEntry[] = [];
    const add = (entry: ScopeEntry): void => {
        if (!result.includes(entry)) {
            result.push(entry);
        }
    };
    for (const open of context.opens) {
        index.scopesIn(open).forEach(add);
    }
    if (context.namespace) {
        index.scopesIn(context.namespace).forEach(add);
    }
    return result;
}

/** What a name stands for in a context, best first: the members and the scopes by that name. */
export function resolveName(index: SymbolIndex, context: Context, use: Use): Entry[] {
    const found: Entry[] = [];
    const add = (entry: Entry): void => {
        if (!found.includes(entry)) {
            found.push(entry);
        }
    };
    for (const scope of memberScopes(index, context)) {
        for (const member of index.membersNamed(use.name)) {
            if (member.scope === scope.scope && member.file === scope.file && takesArity(member.declaration, use.arity)) {
                add(member);
            }
        }
    }
    for (const scope of namedScopes(index, context)) {
        if (scope.scope.name === use.name) {
            add(scope);
        }
    }
    if (found.length === 0) {
        // Last resort: a scope of that name anywhere.
        index.scopesNamed(use.name).forEach(add);
    }
    return found;
}

/** What a scope's member stands for, called on an object: `This:draw`, `Stream:close`. */
export function resolveMember(index: SymbolIndex, context: Context, use: Use): MemberEntry[] {
    const scopes = new Set(memberScopes(index, context).map((entry) => entry.scope));
    return index.membersNamed(use.name).filter((member) => scopes.has(member.scope) && !member.declaration.isStatic && member.declaration.kind !== "constructor" && member.declaration.kind !== "clause" && takesArity(member.declaration, use.arity));
}

/** The members of the scopes a qualifier names, for completion after `qualifier::`. */
export function membersOf(index: SymbolIndex, qualifier: string): MemberEntry[] {
    const scopes = new Set(scopesQualified(index, qualifier).map((entry) => entry.scope));
    const result: MemberEntry[] = [];
    const seen = new Set<string>();
    for (const member of index.allMembers()) {
        if (member.declaration.kind !== "clause" && scopes.has(member.scope)) {
            const key = member.declaration.name + "/" + member.declaration.text;
            if (!seen.has(key)) {
                seen.add(key);
                result.push(member);
            }
        }
    }
    return result;
}

/** The clauses that define a declaration: those of the implementations of its scope — its own, for a member declared in an implementation. */
export function clausesOf(index: SymbolIndex, member: MemberEntry): MemberEntry[] {
    const owner = index.entryOf(member.scope);
    if (!owner || member.declaration.kind === "clause") {
        return [];
    }
    // The class an implementation implements, and what that class supports.
    const reaches = (implementation: ScopeEntry): boolean => {
        if (implementation === owner) {
            return true;
        }
        const declared = implemented(index, implementation);
        return declared.includes(owner) || declared.some((scope) => supportedBy(index, scope).includes(owner));
    };
    const implementations = index.allScopes().filter((entry) => entry.scope.kind === "implement" && reaches(entry));
    const files = new Set(implementations.map((entry) => keyOf(entry.file)));
    return index.membersNamed(member.declaration.name).filter((clause) => clause.declaration.kind === "clause" && files.has(keyOf(clause.file)) && takesArity(member.declaration, clause.declaration.arity));
}

/** The class, interface and implementation files below a folder. */
export function sourceFilesUnder(folder: string): string[] {
    const found: string[] = [];
    const walk = (directory: string): void => {
        let entries: fs.Dirent[];
        try {
            entries = fs.readdirSync(directory, { withFileTypes: true });
        } catch {
            return;
        }
        for (const entry of entries) {
            const full = path.join(directory, entry.name);
            if (entry.isDirectory()) {
                walk(full);
            } else if (/\.(cl|i|pro)$/i.test(entry.name)) {
                found.push(full);
            }
        }
    };
    walk(folder);
    return found.sort((a, b) => a.toLowerCase().localeCompare(b.toLowerCase()));
}

/** Every class, interface and implementation of the installation's PFC. */
export function librarySourceFiles(proDir: string): string[] {
    return sourceFilesUnder(path.join(proDir, "pfc"));
}

/**
 * The sources a project's own packs bring in: for each pack of the project, the classes and
 * interfaces its header includes and the implementations the pack includes — the includes
 * resolved as the compiler does, through the include directories of the project. The PFC is
 * left to `librarySourceFiles`.
 */
export function projectSourceFiles(project: VipProject, projectFile: string, proDir: string): string[] {
    const root = path.dirname(projectFile);
    const includeDirectories = project.includeDirectories.map((directory) => path.resolve(root, expandVariables(directory, { ProDir: proDir })));
    const seen = new Set<string>();
    const sources: string[] = [];
    const resolve = (from: string, file: string): string | undefined => {
        for (const base of [...includeDirectories, path.dirname(from)]) {
            const candidate = path.resolve(base, file);
            if (isFile(candidate)) {
                return candidate;
            }
        }
        return undefined;
    };
    const own = (file: string): boolean => contains(root, file) && !contains(path.join(proDir, "pfc"), file);
    const visit = (file: string): void => {
        const key = keyOf(file);
        if (seen.has(key)) {
            return;
        }
        seen.add(key);
        let text: string;
        try {
            text = fs.readFileSync(file, "latin1");
        } catch {
            return;
        }
        for (const include of parseIncludes(text)) {
            if (!/\.(ph|pack|cl|i|pro)$/i.test(include.file)) {
                continue;
            }
            const found = resolve(file, include.file);
            if (!found || !own(found)) {
                continue;
            }
            if (/\.(cl|i|pro)$/i.test(found)) {
                if (!sources.some((source) => sameFile(source, found))) {
                    sources.push(found);
                }
            } else {
                visit(found);
            }
        }
    };
    for (const item of project.items) {
        if (/\.pack$/i.test(item.filename)) {
            const pack = resolveProjectPath(projectFile, item.filename, proDir);
            if (isFile(pack)) {
                visit(pack);
            }
        }
    }
    return sources;
}

const sameFile = (a: string, b: string): boolean => keyOf(a) === keyOf(b);
