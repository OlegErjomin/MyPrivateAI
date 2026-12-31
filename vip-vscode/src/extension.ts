import * as vscode from "vscode";
import { BuildTaskProvider, TASK_TYPE } from "./build";
import { registerCommands } from "./commands";
import { registerDebug } from "./debug";
import { registerNavigation } from "./navigation";
import { IncludeCompletionProvider, IncludeLinkProvider, StructureFoldingProvider, StructureSymbolProvider } from "./providers";
import { VipStatus } from "./status";
import { VipWorkspace } from "./viprolog";

export function activate(context: vscode.ExtensionContext): void {
    const vip = new VipWorkspace(context.workspaceState);
    const language = [{ language: "visual-prolog", scheme: "file" }, { language: "visual-prolog", scheme: "untitled" }];
    const projects = vscode.workspace.createFileSystemWatcher("**/*.vipprj");
    context.subscriptions.push(
        vip,
        new VipStatus(vip),
        vscode.tasks.registerTaskProvider(TASK_TYPE, new BuildTaskProvider(vip)),
        ...registerCommands(vip),
        ...registerDebug(vip),
        vscode.languages.registerDocumentSymbolProvider(language, new StructureSymbolProvider()),
        vscode.languages.registerFoldingRangeProvider(language, new StructureFoldingProvider()),
        vscode.languages.registerDocumentLinkProvider(language, new IncludeLinkProvider(vip)),
        vscode.languages.registerCompletionItemProvider(language, new IncludeCompletionProvider(vip), "\\", "/", "@"),
        ...registerNavigation(vip, language),
        projects,
        projects.onDidCreate(() => vip.forgetProjects()),
        projects.onDidDelete(() => vip.forgetProjects()),
    );
}
