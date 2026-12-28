import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { parseIncludes } from "./packFiles";
import { computeFolds, NodeKind, parseStructure, StructureNode } from "./structure";
import { proDirOf } from "./toolchain";
import { expandVariables } from "./vipProject";
import { VipWorkspace } from "./viprolog";

/** The files with scopes and sections; a package file and a package header have none. */
const SOURCE_FILE = /\.(pro|cl|i)$/i;
/** What an include can name. */
const INCLUDED = /\.(ph|pack|pro|cl|i)$/i;

const SYMBOL_KIND: Readonly<Record<NodeKind, vscode.SymbolKind>> = {
    namespace: vscode.SymbolKind.Namespace,
    goal: vscode.SymbolKind.Function,
    class: vscode.SymbolKind.Class,
    interface: vscode.SymbolKind.Interface,
    implement: vscode.SymbolKind.Class,
    constants: vscode.SymbolKind.Module,
    domains: vscode.SymbolKind.Module,
    predicates: vscode.SymbolKind.Module,
    constructors: vscode.SymbolKind.Module,
    properties: vscode.SymbolKind.Module,
    facts: vscode.SymbolKind.Module,
    clauses: vscode.SymbolKind.Module,
    constant: vscode.SymbolKind.Constant,
    domain: vscode.SymbolKind.Struct,
    predicate: vscode.SymbolKind.Function,
    constructor: vscode.SymbolKind.Constructor,
    property: vscode.SymbolKind.Property,
    fact: vscode.SymbolKind.Variable,
    clause: vscode.SymbolKind.Function,
};

/** The Outline view and the breadcrumbs: scopes, their sections and what they declare. */
export class StructureSymbolProvider implements vscode.DocumentSymbolProvider {
    provideDocumentSymbols(document: vscode.TextDocument): vscode.DocumentSymbol[] {
        if (!SOURCE_FILE.test(document.uri.path)) {
            return [];
        }
        const lineLength = (line: number): number => (line < document.lineCount ? document.lineAt(line).text.length : 0);
        const toSymbol = (node: StructureNode): vscode.DocumentSymbol => {
            const symbol = new vscode.DocumentSymbol(
                node.name,
                node.detail,
                SYMBOL_KIND[node.kind],
                new vscode.Range(node.startLine, 0, node.endLine, lineLength(node.endLine)),
                new vscode.Range(node.nameLine, node.nameColumn, node.nameLine, node.nameColumn + node.name.length),
            );
            symbol.children = node.children.map(toSymbol);
            return symbol;
        };
        return parseStructure(document.getText()).map(toSymbol);
    }
}

/** Scopes, sections, declarations, clauses and the if, foreach, try and match statements. */
export class StructureFoldingProvider implements vscode.FoldingRangeProvider {
    provideFoldingRanges(document: vscode.TextDocument): vscode.FoldingRange[] {
        if (!SOURCE_FILE.test(document.uri.path)) {
            return [];
        }
        return computeFolds(document.getText()).map((fold) => new vscode.FoldingRange(fold.startLine, fold.endLine));
    }
}

/** Where an include is looked for: the include directories of the file's project, then the folder of the file itself. */
async function includeRoots(vip: VipWorkspace, file: vscode.Uri): Promise<string[]> {
    const roots: string[] = [];
    const project = await vip.projectFor(file, false);
    const installation = vip.installation(project);
    if (project) {
        try {
            const parsed = await vip.readProject(project);
            const variables = { ProDir: installation ? proDirOf(installation) : "" };
            roots.push(...parsed.includeDirectories.map((directory) => path.resolve(path.dirname(project.fsPath), expandVariables(directory, variables))));
        } catch {
            // A project file that cannot be read leaves the folder of the file.
        }
    } else if (installation) {
        roots.push(installation.directory);
    }
    roots.push(path.dirname(file.fsPath));
    return roots;
}

function existing(roots: readonly string[], file: string): string | undefined {
    return roots.map((root) => path.resolve(root, file)).find((candidate) => fs.existsSync(candidate));
}

/** `#include @"file"` and `#requires @"file"` become links to the file. */
export class IncludeLinkProvider implements vscode.DocumentLinkProvider {
    constructor(private readonly vip: VipWorkspace) {}

    async provideDocumentLinks(document: vscode.TextDocument): Promise<vscode.DocumentLink[]> {
        const text = document.getText();
        const includes = parseIncludes(text);
        if (includes.length === 0) {
            return [];
        }
        const roots = await includeRoots(this.vip, document.uri);
        return includes.map((include) => {
            const from = text.indexOf('@"', include.start) + 2;
            const range = new vscode.Range(document.positionAt(from), document.positionAt(Math.max(from, include.end - 1)));
            const found = existing(roots, include.file) ?? path.resolve(roots[0], include.file);
            return new vscode.DocumentLink(range, vscode.Uri.file(found));
        });
    }
}

/** Inside `#include @"…"`: the folders and the files an include can name. */
export class IncludeCompletionProvider implements vscode.CompletionItemProvider {
    constructor(private readonly vip: VipWorkspace) {}

    async provideCompletionItems(document: vscode.TextDocument, position: vscode.Position): Promise<vscode.CompletionList | undefined> {
        const typed = /^[ \t]*#[ \t]*(?:include|requires)[ \t]+@"([^"\r\n]*)$/.exec(document.lineAt(position.line).text.slice(0, position.character))?.[1];
        if (typed === undefined) {
            return undefined;
        }
        const cut = typed.lastIndexOf("\\") + 1;
        const folder = typed.slice(0, cut);
        const namePart = typed.slice(cut);
        const replace = new vscode.Range(position.line, position.character - namePart.length, position.line, position.character);
        const items = new Map<string, vscode.CompletionItem>();
        for (const root of await includeRoots(this.vip, document.uri)) {
            let entries: [string, vscode.FileType][];
            try {
                entries = await vscode.workspace.fs.readDirectory(vscode.Uri.file(path.resolve(root, folder)));
            } catch {
                continue;
            }
            for (const [name, type] of entries) {
                if (!name.toLowerCase().startsWith(namePart.toLowerCase()) || (!(type & vscode.FileType.Directory) && !INCLUDED.test(name))) {
                    continue;
                }
                const item = new vscode.CompletionItem(type & vscode.FileType.Directory ? name + "\\" : name, type & vscode.FileType.Directory ? vscode.CompletionItemKind.Folder : vscode.CompletionItemKind.File);
                item.range = replace;
                item.detail = root;
                items.set(item.label as string, item);
            }
        }
        return new vscode.CompletionList([...items.values()]);
    }
}
