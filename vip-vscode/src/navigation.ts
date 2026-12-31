import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { Context, Declaration, DeclarationKind, Scope, signatureOf } from "./declarations";
import { stripCommentsAndStrings } from "./lexis";
import { contains, samePath } from "./paths";
import { clausesOf, Entry, keyOf, librarySourceFiles, MemberEntry, memberScopes, membersOf, projectSourceFiles, resolveMember, resolveName, ScopeEntry, scopesQualified, SymbolIndex, takesArity } from "./symbolIndex";
import { VipWorkspace } from "./viprolog";
import { enclosingCall, parametersOf, useSiteAt } from "./useSite";

/**
 * Navigation over the index: what a name in an editor stands for. The PFC and the sources of the
 * document's project are indexed in the background — once, the first time anything asks — and
 * the document itself is indexed as it is before every answer, so that what is typed is what is
 * resolved. It is all by name: an object's members are those of the scope the cursor is in, of
 * what it supports and of what it opens; a type is never inferred.
 */

const SOURCE = /\.(pro|cl|i)$/i;
/** The files whose change means the project's sources are to be found again. */
const STRUCTURE = /\.(vipprj|pack|ph)$/i;

const NO_CONTEXT: Context = { scope: undefined, namespace: "", opens: [] };

const SYMBOL_KIND: Readonly<Record<DeclarationKind, vscode.SymbolKind>> = {
    predicate: vscode.SymbolKind.Method,
    constructor: vscode.SymbolKind.Constructor,
    property: vscode.SymbolKind.Property,
    fact: vscode.SymbolKind.Field,
    domain: vscode.SymbolKind.Struct,
    constant: vscode.SymbolKind.Constant,
    clause: vscode.SymbolKind.Method,
};

/** A predicate with a result is a function; so is a `class` section's member. */
function kindOf(declaration: Declaration): vscode.SymbolKind {
    return declaration.kind === "predicate" && (declaration.returns !== "" || declaration.isStatic) ? vscode.SymbolKind.Function : SYMBOL_KIND[declaration.kind];
}

function locationOf(entry: Entry): vscode.Location {
    const position = entry.kind === "scope" ? entry.scope.start : entry.declaration.start;
    const length = entry.kind === "scope" ? entry.scope.name.length : entry.declaration.name.length;
    return new vscode.Location(vscode.Uri.file(entry.file), new vscode.Range(position.line, position.column, position.line, position.column + length));
}

/** Whether every character of the needle is in the text, in that order. */
function spells(text: string, needle: string): boolean {
    let i = 0;
    for (const c of text.toLowerCase()) {
        if (c === needle[i]) {
            i++;
        }
    }
    return i >= needle.length;
}

export class VipNavigation implements vscode.DefinitionProvider, vscode.HoverProvider, vscode.SignatureHelpProvider, vscode.WorkspaceSymbolProvider, vscode.CompletionItemProvider {
    private readonly index = new SymbolIndex();
    /** The PFC, indexed once per installation. */
    private library: { directory: string; files: string[]; keys: Set<string>; done: Promise<void> } | undefined;
    /** The sources of the project in work; found again when another project is asked for. */
    private project: { file: string; files: string[]; keys: Set<string>; done: Promise<void> } | undefined;
    /** Documents outside both, indexed as long as they are open. */
    private readonly visitors = new Set<string>();
    private readonly timers = new Map<string, NodeJS.Timeout>();
    /** The indexing under way; the next request takes its turn after it. */
    private busy: Promise<unknown> = Promise.resolve();

    constructor(private readonly vip: VipWorkspace) {}

    // --- the index ------------------------------------------------------------------------------

    /**
     * Indexes what a document can see — the PFC, its project's sources and the document itself as
     * it is — and answers the index. Without a document, the project in work is kept. The calls
     * take turns, so the library and a project are read once, not once per request.
     */
    ready(document?: vscode.TextDocument): Promise<SymbolIndex> {
        const run = this.busy.then(() => this.prepare(document));
        this.busy = run.catch(() => undefined);
        return run;
    }

    private async prepare(document?: vscode.TextDocument): Promise<SymbolIndex> {
        let project: vscode.Uri | undefined;
        try {
            project = await this.vip.projectFor(document?.uri, false);
        } catch {
            // No project: the library and the document still serve.
        }
        const installation = this.vip.installation(project);
        if (this.library && installation && !samePath(this.library.directory, installation.directory)) {
            // Another installation was picked: its PFC and the project are read again.
            this.forgetProject();
            for (const file of this.library.files) {
                if (!this.opened(file)) {
                    this.index.delete(file);
                }
            }
            this.library = undefined;
        }
        if (installation && !this.library) {
            const files = librarySourceFiles(installation.directory);
            this.library = { directory: installation.directory, files, keys: new Set(files.map(keyOf)), done: Promise.resolve() };
            // A few seconds once: the status bar says so, and that the first request waits for it.
            this.library.done = this.readInto(files, `the PFC of ${installation.directory}`);
            vscode.window.setStatusBarMessage(`$(sync~spin) Visual Prolog: indexing the PFC — ${files.length} files…`, this.library.done);
        }
        await this.library?.done;
        if (project && (!this.project || !samePath(this.project.file, project.fsPath))) {
            this.forgetProject();
            let files: string[] = [];
            try {
                files = projectSourceFiles(await this.vip.readProject(project), project.fsPath, installation?.directory ?? "");
            } catch {
                // A project that cannot be read: the library and the document still serve.
            }
            this.project = { file: project.fsPath, files, keys: new Set(files.map(keyOf)), done: Promise.resolve() };
            this.project.done = this.readInto(files, `the sources of ${path.basename(project.fsPath)}`);
        }
        await this.project?.done;
        if (document && document.languageId === "visual-prolog") { // an untitled buffer too: it is keyed by its own path
            const file = document.uri.fsPath;
            const key = keyOf(file);
            const known = this.library?.keys.has(key) || this.project?.keys.has(key) || false;
            if (known) {
                this.visitors.delete(key);
            } else {
                this.visitors.add(key);
            }
            this.index.add(file, document.getText());
        }
        return this.index;
    }

    /**
     * Reads the files into the index, an open editor's text winning over the disk, and yields to
     * the extension host between batches; how long it took goes to the log. The reads are plain
     * and synchronous, a batch at a time: through the thread pool, a few thousand small files
     * took ten times as long.
     */
    private async readInto(files: readonly string[], what: string): Promise<void> {
        const started = Date.now();
        let read = 0;
        for (let i = 0; i < files.length; i += 32) {
            for (const file of files.slice(i, i + 32)) {
                try {
                    this.index.add(file, this.opened(file)?.getText() ?? fs.readFileSync(file, "utf8"));
                    read++;
                } catch {
                    // Gone or unreadable: it is not indexed.
                }
            }
            await new Promise<void>((resolve) => setImmediate(resolve)); // the extension host breathes
        }
        this.vip.log.info(`Navigation: ${what} indexed — ${read} files in ${((Date.now() - started) / 1000).toFixed(1)} s`);
    }

    private opened(file: string): vscode.TextDocument | undefined {
        return vscode.workspace.textDocuments.find((document) => samePath(document.uri.fsPath, file));
    }

    /** Forgets the project in work: its files leave the index, unless an editor or the library keeps them. */
    private forgetProject(): void {
        const project = this.project;
        this.project = undefined;
        if (!project) {
            return;
        }
        for (const file of project.files) {
            if (!this.opened(file) && !this.library?.keys.has(keyOf(file))) {
                this.index.delete(file);
            }
        }
    }

    /** Indexes the PFC and the project in work before the first request. */
    warm(delay = 500): void {
        setTimeout(() => void this.ready().catch(() => undefined), delay);
    }

    /** Keeps the index what the editors and the disks say. */
    watch(): vscode.Disposable[] {
        const soon = (key: string, run: () => void): void => {
            clearTimeout(this.timers.get(key));
            this.timers.set(key, setTimeout(() => {
                this.timers.delete(key);
                run();
            }, 300));
        };
        const refresh = (file: string): void => void fs.promises.readFile(file, "utf8").then((text) => this.index.add(file, text), () => this.index.delete(file));
        const files = vscode.workspace.createFileSystemWatcher("**/*.{pro,cl,i,ph,pack,vipprj}");
        const changed = (uri: vscode.Uri, deleted: boolean): void => {
            const file = uri.fsPath;
            if (STRUCTURE.test(uri.path)) {
                // A pack, a header or a project file: the project's sources are found again.
                this.forgetProject();
            } else if (SOURCE.test(uri.path)) {
                if (deleted) {
                    this.index.delete(file);
                } else if (!this.opened(file)) {
                    soon("file:" + keyOf(file), () => void refresh(file)); // the editor's text wins while it is open
                }
            }
        };
        return [
            files,
            files.onDidChange((uri) => changed(uri, false)),
            files.onDidCreate((uri) => changed(uri, false)),
            files.onDidDelete((uri) => changed(uri, true)),
            vscode.workspace.onDidChangeTextDocument((event) => {
                const file = event.document.uri.fsPath;
                if (SOURCE.test(event.document.uri.path) && (this.index.has(file) || this.visitors.has(keyOf(file)))) {
                    // What an editor shows is what the index holds, from the next answer on.
                    soon("document:" + keyOf(file), () => this.index.add(file, event.document.getText()));
                }
            }),
            vscode.workspace.onDidCloseTextDocument((document) => {
                const file = document.uri.fsPath;
                if (this.visitors.delete(keyOf(file))) {
                    this.index.delete(file);
                } else if (SOURCE.test(document.uri.path) && this.index.has(file)) {
                    soon("closed:" + keyOf(file), () => void refresh(file)); // the disk's version again
                }
            }),
            this.vip.onDidChangeSelection.event(() => this.forgetProject()),
            { dispose: (): void => this.timers.forEach((timer) => clearTimeout(timer)) },
        ];
    }

    // --- what a position asks about ---------------------------------------------------------------

    /** The context of the document's line, from the document as just indexed. */
    private contextOf(document: vscode.TextDocument, line: number): Context {
        return this.index.get(document.uri.fsPath)?.contextAt(line) ?? NO_CONTEXT;
    }

    /** The members named like the use in the scopes a qualifier names. */
    private qualified(name: string, qualifier: string, arity: number, context: Context): MemberEntry[] {
        const scopes = new Set(scopesQualified(this.index, qualifier, context).map((entry) => entry.scope));
        const members = (of: Set<Scope>): MemberEntry[] => this.index.membersNamed(name).filter((member) => of.has(member.scope) && member.declaration.kind !== "clause" && takesArity(member.declaration, arity));
        const found = members(scopes);
        if (found.length > 0) {
            return found;
        }
        // A member of the implementation itself, private to it: `main::helper` inside main.pro.
        const cut = qualifier.lastIndexOf("\\");
        const implementations = new Set(this.index.scopesNamed(cut < 0 ? qualifier : qualifier.slice(cut + 1)).filter((entry) => entry.scope.kind === "implement").map((entry) => entry.scope));
        return members(implementations);
    }

    /** What the name at the position stands for. */
    private targets(document: vscode.TextDocument, position: vscode.Position, clean: string, forDefinition: boolean): Entry[] {
        const site = useSiteAt(clean, document.offsetAt(position));
        if (!site) {
            return [];
        }
        const context = this.contextOf(document, position.line);
        const found = site.access === "::" ? this.qualified(site.name, site.qualifier, site.arity, context) : site.access === ":" ? resolveMember(this.index, context, site) : resolveName(this.index, context, site);
        // The declaration the cursor is on.
        const cursorIsOn = (entry: Entry): boolean => {
            const start = entry.kind === "scope" ? entry.scope.start : entry.declaration.start;
            const length = entry.kind === "scope" ? entry.scope.name.length : entry.declaration.name.length;
            return samePath(entry.file, document.uri.fsPath) && start.line === position.line && start.column <= position.character && position.character <= start.column + length;
        };
        if (forDefinition) {
            // On a declaration, on to its clauses.
            const here = found.find((entry) => entry.kind === "member" && cursorIsOn(entry));
            if (here && here.kind === "member") {
                const clauses = clausesOf(this.index, here);
                if (clauses.length > 0) {
                    return clauses;
                }
            }
            // On a clause, on to its declaration: where the cursor is, is no destination.
            return found.filter((entry) => !cursorIsOn(entry));
        }
        return found;
    }

    // --- the providers -----------------------------------------------------------------------------

    async provideDefinition(document: vscode.TextDocument, position: vscode.Position): Promise<vscode.Location[]> {
        await this.ready(document);
        return this.targets(document, position, stripCommentsAndStrings(document.getText()), true).map(locationOf);
    }

    async provideHover(document: vscode.TextDocument, position: vscode.Position): Promise<vscode.Hover | undefined> {
        await this.ready(document);
        const clean = stripCommentsAndStrings(document.getText());
        const found = this.targets(document, position, clean, false);
        const site = useSiteAt(clean, document.offsetAt(position));
        if (!site || found.length === 0) {
            return undefined;
        }
        return new vscode.Hover(new vscode.MarkdownString(found.slice(0, 4).map((entry) => this.describe(entry).value).join("\n\n---\n\n")), new vscode.Range(document.positionAt(site.start), document.positionAt(site.end)));
    }

    async provideSignatureHelp(document: vscode.TextDocument, position: vscode.Position): Promise<vscode.SignatureHelp | undefined> {
        await this.ready(document);
        const call = enclosingCall(stripCommentsAndStrings(document.getText()), document.offsetAt(position));
        if (!call) {
            return undefined;
        }
        const context = this.contextOf(document, position.line);
        // The arguments are not complete yet: every arity is shown.
        const found = call.qualifier ? this.qualified(call.name, call.qualifier, -1, context) : resolveName(this.index, context, { name: call.name, arity: -1 });
        const candidates = found.filter((entry): entry is MemberEntry => entry.kind === "member" && entry.declaration.kind !== "clause" && entry.declaration.arity >= 0);
        if (candidates.length === 0) {
            return undefined;
        }
        const signatures = candidates.map((member) => {
            const d = member.declaration;
            const information = new vscode.SignatureInformation(`${call.qualifier ? call.qualifier + "::" : ""}${d.name}(${d.arguments})${d.returns ? " -> " + d.returns : ""}${d.mode ? " " + d.mode : ""}`);
            information.parameters = parametersOf(d.arguments).map((parameter) => new vscode.ParameterInformation(parameter));
            information.documentation = this.describe(member);
            return information;
        });
        const widest = Math.max(...signatures.map((information) => information.parameters.length));
        return { signatures, activeSignature: 0, activeParameter: Math.min(call.argument, Math.max(0, widest - 1)) };
    }

    async provideWorkspaceSymbols(query: string): Promise<vscode.SymbolInformation[]> {
        await this.ready();
        const needle = query.trim().toLowerCase();
        // Prefix matches first, then the shorter names; the best few hundred, VS Code sorts the rest.
        const rank = (name: string): number => (name.toLowerCase().startsWith(needle) ? 0 : 1) * 1000 + name.length;
        const found: { rank: number; symbol: vscode.SymbolInformation }[] = [];
        for (const entry of this.index.allScopes()) {
            if (entry.scope.kind !== "implement" && spells(entry.scope.name, needle)) {
                found.push({ rank: rank(entry.scope.name), symbol: new vscode.SymbolInformation(entry.scope.name, entry.scope.kind === "interface" ? vscode.SymbolKind.Interface : vscode.SymbolKind.Class, entry.scope.namespace, locationOf(entry)) });
            }
        }
        if (needle !== "") {
            for (const entry of this.index.allMembers()) {
                if (entry.declaration.kind !== "clause" && spells(entry.declaration.name, needle)) {
                    found.push({ rank: rank(entry.declaration.name) + 1, symbol: new vscode.SymbolInformation(entry.declaration.name, kindOf(entry.declaration), entry.scope.name, locationOf(entry)) });
                }
            }
        }
        return found.sort((a, b) => a.rank - b.rank).slice(0, 300).map((one) => one.symbol);
    }

    async provideCompletionItems(document: vscode.TextDocument, position: vscode.Position): Promise<vscode.CompletionList | undefined> {
        await this.ready(document);
        const before = stripCommentsAndStrings(document.getText()).slice(0, document.offsetAt(position));
        const context = this.contextOf(document, position.line);
        // After `scope::`: its members.
        const qualified = /([A-Za-z_][A-Za-z0-9_]*(?:\\[A-Za-z_][A-Za-z0-9_]*)*)::([A-Za-z_][A-Za-z0-9_]*)?$/.exec(before);
        if (qualified) {
            const typed = qualified[2]?.toLowerCase() ?? ""; // nothing typed after `::` yet
            return new vscode.CompletionList(membersOf(this.index, qualified[1]).filter((member) => member.declaration.name.toLowerCase().startsWith(typed)).map((member) => this.memberItem(member)));
        }
        // After `This:`: the object members in reach.
        const member = /([A-Za-z_][A-Za-z0-9_]*):([A-Za-z_][A-Za-z0-9_]*)?$/.exec(before);
        if (member && /^(?:This|this)$/.test(member[1])) {
            const typed = member[2]?.toLowerCase() ?? "";
            const scopes = new Set(memberScopes(this.index, context).map((entry) => entry.scope));
            return new vscode.CompletionList(this.index.allMembers().filter((candidate) => scopes.has(candidate.scope) && candidate.declaration.kind !== "clause" && !candidate.declaration.isStatic && candidate.declaration.kind !== "constructor" && candidate.declaration.name.toLowerCase().startsWith(typed)).map((candidate) => this.memberItem(candidate)));
        }
        // A word of its own: the scopes so named, and the members in reach.
        const word = /(?<![A-Za-z0-9_\\:])[A-Za-z][A-Za-z0-9_]*$/.exec(before);
        if (!word) {
            return undefined;
        }
        const typed = word[0].toLowerCase();
        const scopes = this.index.allScopes().filter((entry) => entry.scope.kind !== "implement" && entry.scope.name.toLowerCase().startsWith(typed));
        const items: vscode.CompletionItem[] = scopes.map((entry) => this.scopeItem(entry));
        const reached = new Set(memberScopes(this.index, context).map((entry) => entry.scope));
        const offered = new Set(scopes.map((entry) => entry.scope.name.toLowerCase())); // a scope's name is not offered twice
        for (const candidate of this.index.allMembers()) {
            const d = candidate.declaration;
            if (d.kind !== "clause" && reached.has(candidate.scope) && d.name.toLowerCase().startsWith(typed) && !offered.has(d.name.toLowerCase())) {
                offered.add(d.name.toLowerCase());
                items.push(this.memberItem(candidate));
            }
        }
        return new vscode.CompletionList(items);
    }

    // --- how it is shown ----------------------------------------------------------------------------

    /** The place of a declaration: a path relative to the folder the user knows, and the line. */
    private where(file: string, line: number): string {
        const folder = vscode.workspace.getWorkspaceFolder(vscode.Uri.file(file))?.uri.fsPath;
        const installation = this.vip.installation()?.directory ?? "";
        const base = folder && contains(folder, file) ? folder : installation && contains(installation, file) ? installation : path.dirname(file);
        return `${path.relative(base, file)}:${line + 1}`;
    }

    /** A scope or a declaration for a hover: the code, what it is and where, and its comment. */
    private describe(entry: Entry): vscode.MarkdownString {
        if (entry.kind === "scope") {
            const scope = entry.scope;
            const head = [scope.kind, scope.name, scope.supports.length ? "supports " + scope.supports.join(", ") : ""].filter(Boolean).join(" ");
            const where = this.where(entry.file, scope.start.line);
            return new vscode.MarkdownString(["```prolog", head, "```", `${scope.kind}${scope.namespace ? " of `" + scope.namespace + "`" : ""} — ${where}`, scope.doc].filter(Boolean).join("\n\n"));
        }
        const d = entry.declaration;
        const owner = entry.scope.kind === "implement" ? "the implementation of `" + entry.scope.name + "`" : "`" + entry.scope.name + "`";
        const role = d.kind === "clause" ? `clause of ${owner}` : `${d.isStatic ? "class " : ""}${d.kind} of ${owner}`;
        return new vscode.MarkdownString(["```prolog", signatureOf(d), "```", `${role} — ${this.where(entry.file, d.start.line)}`, d.doc].filter(Boolean).join("\n\n"));
    }

    private memberItem(member: MemberEntry): vscode.CompletionItem {
        const d = member.declaration;
        const item = new vscode.CompletionItem(d.name, d.kind === "constructor" ? vscode.CompletionItemKind.Constructor : d.kind === "property" ? vscode.CompletionItemKind.Property : d.kind === "fact" ? vscode.CompletionItemKind.Field : d.kind === "domain" ? vscode.CompletionItemKind.Struct : d.kind === "constant" ? vscode.CompletionItemKind.Constant : d.returns !== "" || d.isStatic ? vscode.CompletionItemKind.Function : vscode.CompletionItemKind.Method);
        item.detail = signatureOf(d);
        item.documentation = this.describe(member);
        return item;
    }

    private scopeItem(entry: ScopeEntry): vscode.CompletionItem {
        const item = new vscode.CompletionItem(entry.scope.name, entry.scope.kind === "interface" ? vscode.CompletionItemKind.Interface : vscode.CompletionItemKind.Class);
        item.detail = `${entry.scope.kind}${entry.scope.namespace ? " of " + entry.scope.namespace : ""} — ${this.where(entry.file, entry.scope.start.line)}`;
        item.documentation = entry.scope.doc;
        return item;
    }
}

/** The providers of navigation, and what keeps the index current. */
export function registerNavigation(vip: VipWorkspace, language: vscode.DocumentSelector): vscode.Disposable[] {
    const navigation = new VipNavigation(vip);
    navigation.warm();
    return [
        ...navigation.watch(),
        vscode.languages.registerDefinitionProvider(language, navigation),
        vscode.languages.registerHoverProvider(language, navigation),
        vscode.languages.registerSignatureHelpProvider(language, navigation, "(", ","),
        vscode.languages.registerWorkspaceSymbolProvider(navigation),
        vscode.languages.registerCompletionItemProvider(language, navigation, ":", "\\"),
    ];
}
