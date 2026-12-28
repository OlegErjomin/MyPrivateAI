import * as path from "path";
import * as vscode from "vscode";
import { VipWorkspace } from "./viprolog";

/**
 * What the extension shows beside the editor: the project the commands work with in the status
 * bar, and the installation — or its absence — in the language status of Visual Prolog files.
 */
export class VipStatus implements vscode.Disposable {
    private readonly project = vscode.window.createStatusBarItem("visualProlog.project", vscode.StatusBarAlignment.Left, 50);
    private readonly toolchain = vscode.languages.createLanguageStatusItem("visual-prolog.toolchain", [{ language: "visual-prolog", scheme: "file" }, { language: "visual-prolog", scheme: "untitled" }]);
    private readonly subscriptions: vscode.Disposable[] = [];

    constructor(private readonly vip: VipWorkspace) {
        this.project.command = "visualProlog.selectProject";
        this.subscriptions.push(
            this.project,
            this.toolchain,
            vscode.window.onDidChangeActiveTextEditor(() => void this.refresh()),
            this.vip.onDidChangeSelection.event(() => void this.refresh()),
            vscode.workspace.onDidChangeConfiguration((change) => {
                if (change.affectsConfiguration("visualProlog")) {
                    vip.forgetInstallation();
                    vip.forgetProjects();
                    void this.refresh();
                }
            }),
        );
        void this.refresh();
    }

    async refresh(): Promise<void> {
        const document = vscode.window.activeTextEditor?.document;
        const relevant = !!document && (document.languageId === "visual-prolog" || /\.vipprj$/i.test(document.uri.path));
        const project = this.vip.selected ?? (document && relevant ? await this.vip.projectFor(document.uri, false) : undefined);
        if (project) {
            this.project.text = `$(package) ${path.basename(project.fsPath)}`;
            this.project.tooltip = new vscode.MarkdownString(`Visual Prolog project: \`${project.fsPath}\`\n\n$(gear) Click to choose another project.`);
            this.project.show();
        } else {
            this.project.hide();
        }

        const installation = this.vip.installation();
        if (installation) {
            const version = await this.vip.version();
            this.toolchain.text = version ? `Visual Prolog ${version}` : "Visual Prolog";
            this.toolchain.detail = installation.directory;
            this.toolchain.severity = vscode.LanguageStatusSeverity.Information;
            this.toolchain.command = undefined;
        } else {
            this.toolchain.text = "Visual Prolog: not found";
            this.toolchain.detail = "No folder holds bin64\\vipBuilder.exe";
            this.toolchain.severity = vscode.LanguageStatusSeverity.Warning;
            this.toolchain.command = { title: "Locate Visual Prolog…", command: "visualProlog.locateVipDir" };
        }
    }

    dispose(): void {
        this.subscriptions.forEach((subscription) => subscription.dispose());
    }
}
