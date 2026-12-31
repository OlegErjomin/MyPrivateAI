import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { parseDeclarations } from "../declarations";
import { librarySourceFiles } from "../symbolIndex";
import { findInstallation } from "../toolchain";

/**
 * Runs in the extension host of the VS Code that `scripts/test-host.js` starts on the
 * repository's `GigaChat-App` folder: navigation as the editor sees it. The commands below call
 * the providers as the editor does, so what is checked is the whole way — the index built in the
 * background, the providers registered, what they answer on the agent's sources and the PFC.
 */

const EXTENSION = "olegerjomin.visual-prolog";

/** A place in a file: the document, and the cursor `offset` characters into the first line that holds `text`. */
async function place(file: string, text: string, offset: number): Promise<{ document: vscode.TextDocument; position: vscode.Position }> {
    const document = await vscode.workspace.openTextDocument(file);
    for (let line = 0; line < document.lineCount; line++) {
        const found = document.lineAt(line).text.indexOf(text);
        if (found >= 0) {
            return { document, position: new vscode.Position(line, found + offset) };
        }
    }
    throw new Error(`${path.basename(file)} has no line with "${text}"`);
}

/** The places as `file: the line`, the way the user sees them. */
async function places(locations: vscode.Location[]): Promise<string[]> {
    return Promise.all(locations.map(async (location): Promise<string> => {
        const document = await vscode.workspace.openTextDocument(location.uri);
        return `${path.basename(document.uri.fsPath)}: ${document.lineAt(location.range.start.line).text.trim()}`;
    }));
}

const hoverText = (hover: vscode.Hover): string => hover.contents.map((content) => (typeof content === "string" ? content : content.value)).join("\n");

const items = (list: vscode.CompletionList | vscode.CompletionItem[]): vscode.CompletionItem[] => Array.isArray(list) ? list : list.items;

/** What the navigation provider writes beside an item: the declaration as it is written; VS Code's own word suggestions write nothing. */
const details = (list: vscode.CompletionList | vscode.CompletionItem[], label: string): string[] => items(list).filter((item) => String(item.label) === label && item.detail).map((item) => String(item.detail));

const definitions = (at: { document: vscode.TextDocument; position: vscode.Position }): Thenable<vscode.Location[]> =>
    vscode.commands.executeCommand<vscode.Location[]>("vscode.executeDefinitionProvider", at.document.uri, at.position);

const hovers = (at: { document: vscode.TextDocument; position: vscode.Position }): Thenable<vscode.Hover[]> =>
    vscode.commands.executeCommand<vscode.Hover[]>("vscode.executeHoverProvider", at.document.uri, at.position);

export async function run(): Promise<void> {
    const extension = vscode.extensions.getExtension(EXTENSION);
    assert.ok(extension, `${EXTENSION} is not loaded`);
    await extension.activate();
    const root = vscode.workspace.workspaceFolders?.[0].uri.fsPath ?? "";
    const agent = path.join(root, "gigaAgent");
    const mainPro = path.join(agent, "main.pro");
    const mainCl = path.join(agent, "main.cl");

    // `main::run` in the goal of main.pro: the declaration in main.cl. The first request waits
    // for the PFC and the project to be indexed.
    const started = Date.now();
    const goal = await place(mainPro, "main::run", "main::".length);
    const declared = await definitions(goal);
    const cold = Date.now() - started;
    assert.deepEqual(await places(declared), ["main.cl: run : runnable."]);
    const warmStarted = Date.now();
    await definitions(goal);
    const warm = Date.now() - warmStarted;

    // On the declaration, on to its clauses.
    const clauses = await definitions(await place(mainCl, "run : runnable", 1));
    const clausePlaces = await places(clauses);
    assert.ok(clausePlaces.includes("main.pro: run() :-"), clausePlaces.join("\n"));
    assert.ok(!clausePlaces.includes("main.cl: run : runnable."), clausePlaces.join("\n"));

    // The PFC: `console::write` is declared in the installation's console.cl.
    const write = await places(await definitions(await place(mainPro, "console::write(", "console::".length)));
    assert.ok(write.includes("console.cl: write : (...)."), write.join("\n"));

    // Another package of the project: `agentSetup::logFileOf`.
    const logFileOf = await places(await definitions(await place(mainPro, "agentSetup::logFileOf", "agentSetup::".length)));
    assert.deepEqual(logFileOf, ["agentSetup.cl: logFileOf : (jsonValue Config, string Default) -> string LogFile."]);

    // A member of the object `CP`: its type is not inferred, so nothing is claimed.
    assert.deepEqual(await definitions(await place(mainPro, "CP:addOption_help", "CP:".length)), []);

    assert.deepEqual(await hovers(await place(mainPro, "CP:addOption_help", "CP:".length)), []);

    // Hover shows the declaration as it is written, where it is, and its clause.
    const hover = (await hovers(await place(mainPro, "getConfig(),", 0))).map(hoverText).join("\n");
    assert.match(hover, /getConfig : \(\) -> jsonValue\./);
    assert.match(hover, /gigaAgent\\main\.pro:\d+/);
    assert.match(hover, /getConfig\(\) = ConfigObj/);

    // Signature help: the second argument of `console::writef`.
    const inCall = await place(mainPro, "console::writef(\"%\\n\", Text)", "console::writef(\"%\\n\", ".length);
    const help = await vscode.commands.executeCommand<vscode.SignatureHelp | undefined>("vscode.executeSignatureHelpProvider", inCall.document.uri, inCall.position, ",");
    assert.ok(help, "no signature help");
    assert.equal(help.activeParameter, 1);
    assert.ok(help.signatures.some((signature) => signature.label.startsWith("console::writef(") && signature.parameters.length === 2), help.signatures.map((signature) => signature.label).join("\n"));

    // Workspace symbols: an interface of the PFC, a predicate of the project; an empty query lists scopes only.
    const sockets = await vscode.commands.executeCommand<vscode.SymbolInformation[]>("vscode.executeWorkspaceSymbolProvider", "asyncSocket");
    assert.ok(sockets.some((symbol) => symbol.name === "asyncSocket" && symbol.location.uri.fsPath.endsWith("asyncSocket.i")), sockets.map((symbol) => symbol.name).join(", "));
    const own = await vscode.commands.executeCommand<vscode.SymbolInformation[]>("vscode.executeWorkspaceSymbolProvider", "logFileOf");
    assert.ok(own.some((symbol) => symbol.location.uri.fsPath.endsWith("agentSetup.cl")), own.map((symbol) => symbol.name).join(", "));
    const all = await vscode.commands.executeCommand<vscode.SymbolInformation[]>("vscode.executeWorkspaceSymbolProvider", "");
    assert.equal(all.length, 300);
    assert.ok(all.every((symbol) => symbol.kind === vscode.SymbolKind.Class || symbol.kind === vscode.SymbolKind.Interface));

    // Completion in an untitled buffer: the members of `console`, and of `This` inside an implementation.
    const scratch = await vscode.workspace.openTextDocument({ language: "visual-prolog", content: ["implement scratch", "clauses", "    run() :-", "        console::w", "end implement scratch", "", "implement main", "clauses", "    go() :-", "        This:"].join("\n") });
    const afterScope = await vscode.commands.executeCommand<vscode.CompletionList>("vscode.executeCompletionItemProvider", scratch.uri, new vscode.Position(3, 19));
    assert.deepEqual(details(afterScope, "write"), ["write : (...)."]);
    assert.deepEqual(details(afterScope, "writef"), ["writef : (string FormatString [formatString], ...)."]);
    const afterThis = await vscode.commands.executeCommand<vscode.CompletionList>("vscode.executeCompletionItemProvider", scratch.uri, new vscode.Position(9, 14));
    assert.deepEqual(details(afterThis, "run"), ["run : runnable."]);

    // What the same parsing costs in the extension host, read and parsed in one go as the unit
    // tests do it — to tell the index's own work from the waiting between its batches.
    const installation = findInstallation(vscode.workspace.getConfiguration("visualProlog").get<string>("vipDir", ""), [root]);
    if (installation) {
        const parseStarted = Date.now();
        const files = librarySourceFiles(installation.directory);
        for (const file of files) {
            parseDeclarations(fs.readFileSync(file, "utf8"));
        }
        console.log(`navigation host test: ${files.length} PFC files parsed in the host in ${Date.now() - parseStarted} ms`);
    }

    console.log(`navigation host test: the first answer after ${cold} ms, a warm answer in ${warm} ms`);
}
