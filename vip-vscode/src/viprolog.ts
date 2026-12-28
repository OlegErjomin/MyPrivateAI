import { spawn } from "child_process";
import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { BuildDiagnostics } from "./diagnostics";
import { contains, globRegExp, samePath } from "./paths";
import { parseVipProject, VipProject } from "./vipProject";
import { builderVersion, findInstallation, packageVersion, VipInstallation } from "./toolchain";

/**
 * What the commands, the tasks and the providers share: the project files of the workspace, the
 * one the user picked, and the installation that builds them.
 */

const PROJECT_GLOB = "**/*.vipprj";
const SELECTED_PROJECT = "visualProlog.project";

/** A path as VS Code spells it in globs: relative to the folder of the workspace that holds it. */
function workspaceRelative(uri: vscode.Uri): string {
    const folder = vscode.workspace.getWorkspaceFolder(uri);
    const relative = folder ? path.relative(folder.uri.fsPath, uri.fsPath) : uri.fsPath;
    return relative.split(path.sep).join("/");
}

/** Starts a program of the installation without waiting for it; the extension host must not block on it. */
function startDetached(program: string, args: string[]): Promise<boolean> {
    return new Promise((resolve) => {
        const child = spawn(program, args, { detached: true, stdio: "ignore" });
        child.once("error", () => resolve(false));
        child.once("spawn", () => {
            child.unref();
            resolve(true);
        });
    });
}

export class VipWorkspace {
    private projectFiles: vscode.Uri[] | undefined;
    private readonly installs = new Map<string, { found: VipInstallation | undefined; time: number }>();
    private versionText: string | undefined | null = null;
    readonly onDidChangeSelection = new vscode.EventEmitter<void>();
    /** The Output panel's "Visual Prolog" log: what was found and what was run. */
    readonly log = vscode.window.createOutputChannel("Visual Prolog", { log: true });
    /** The problems of the last build. */
    readonly diagnostics = new BuildDiagnostics();

    constructor(private readonly state: vscode.Memento) {}

    // --- projects ---------------------------------------------------------------------------

    /** The project files of the workspace, cached until one is added or removed. */
    async projects(): Promise<vscode.Uri[]> {
        if (this.projectFiles) {
            return this.projectFiles;
        }
        const excludes = vscode.workspace.getConfiguration("visualProlog", null).get<string[]>("exclude", []);
        // One glob for VS Code; braces in a pattern of the setting would nest, so then it filters alone.
        const exclude = excludes.some((glob) => glob.includes("{")) ? undefined : `{**/.git,**/.svn,**/.hg,${excludes.join(",")}}`;
        let found: vscode.Uri[] = [];
        try {
            found = await vscode.workspace.findFiles(PROJECT_GLOB, exclude, 500);
        } catch {
            found = [];
        }
        const matchers = excludes.map(globRegExp);
        this.projectFiles = found
            .filter((uri) => !matchers.some((re) => re.test(workspaceRelative(uri))))
            .sort((a, b) => a.fsPath.toLowerCase().localeCompare(b.fsPath.toLowerCase()));
        return this.projectFiles;
    }

    forgetProjects(): void {
        this.projectFiles = undefined;
    }

    get selected(): vscode.Uri | undefined {
        const selected = this.state.get<string | undefined>(SELECTED_PROJECT);
        return selected ? vscode.Uri.file(selected) : undefined;
    }

    /** Asks which project the commands should work with and remembers the answer. */
    async select(placeHolder = "The Visual Prolog project the commands work with"): Promise<vscode.Uri | undefined> {
        const projects = await this.projects();
        if (projects.length === 0) {
            void vscode.window.showWarningMessage("No Visual Prolog project (*.vipprj) was found in the workspace.");
            return undefined;
        }
        const current = this.selected?.fsPath;
        const pick = await vscode.window.showQuickPick(
            projects.map((project) => ({
                label: `$(file) ${path.basename(project.fsPath)}`,
                description: workspaceRelative(project),
                detail: path.dirname(project.fsPath),
                picked: !!current && samePath(project.fsPath, current),
                project,
            })),
            { title: "Visual Prolog: select project", matchOnDescription: true, placeHolder },
        );
        if (!pick) {
            return undefined;
        }
        await this.state.update(SELECTED_PROJECT, pick.project.fsPath);
        this.onDidChangeSelection.fire();
        return pick.project;
    }

    /**
     * The project to work with: the selected one, else the project file itself, else the nearest
     * one above the document, else the only one, else — when `prompt` allows — the user's choice.
     */
    async projectFor(document?: vscode.Uri, prompt = true): Promise<vscode.Uri | undefined> {
        const projects = await this.projects();
        const selected = this.selected;
        if (selected && projects.some((project) => samePath(project.fsPath, selected.fsPath))) {
            return selected;
        }
        const here = document ?? vscode.window.activeTextEditor?.document.uri;
        if (here) {
            if (/\.vipprj$/i.test(here.path)) {
                return here;
            }
            const owners = projects
                .filter((project) => contains(path.dirname(project.fsPath), here.fsPath))
                .sort((a, b) => b.fsPath.length - a.fsPath.length);
            if (owners.length > 0) {
                return owners[0];
            }
        }
        if (projects.length === 1) {
            return projects[0];
        }
        if (projects.length === 0) {
            if (prompt) {
                void vscode.window.showWarningMessage("No Visual Prolog project (*.vipprj) was found in the workspace.");
            }
            return undefined;
        }
        return prompt ? this.select("Several projects: choose the one the commands should work with") : undefined;
    }

    /** The parsed project; an open editor with unsaved changes wins over the file on disk. */
    async readProject(project: vscode.Uri): Promise<VipProject> {
        return parseVipProject((await vscode.workspace.openTextDocument(project)).getText());
    }

    // --- toolchain --------------------------------------------------------------------------

    /** The installation: the one named by the setting, else one found from `project` up, else from the workspace. */
    installation(project?: vscode.Uri): VipInstallation | undefined {
        const key = project ? path.dirname(project.fsPath).toLowerCase() : "";
        const cached = this.installs.get(key);
        // An installation stays; that there is none is looked into again after a while.
        if (cached && (cached.found || Date.now() - cached.time < 30000)) {
            return cached.found;
        }
        const configured = vscode.workspace.getConfiguration("visualProlog").get<string>("vipDir", "").trim();
        const folders: string[] = [];
        if (project) {
            folders.push(path.dirname(project.fsPath));
        }
        const selected = this.selected;
        if (selected) {
            folders.push(path.dirname(selected.fsPath));
        }
        folders.push(...(vscode.workspace.workspaceFolders ?? []).map((folder) => folder.uri.fsPath));
        const found = findInstallation(configured, folders);
        this.installs.set(key, { found, time: Date.now() });
        if (found) {
            this.log.info(`Visual Prolog: ${found.directory}`);
        } else {
            const unique = [...new Set(folders.map((folder) => path.resolve(folder)))];
            this.log.warn(configured ? `visualProlog.vipDir names '${configured}', which holds no vipBuilder.exe` : `Visual Prolog was not found; looked in ${unique.join(", ")} and on the PATH`);
        }
        return found;
    }

    forgetInstallation(): void {
        this.installs.clear();
        this.versionText = null;
    }

    /** `12.7.0` of the npm package, else what `vipBuilder /ver` answers. */
    async version(): Promise<string | undefined> {
        if (this.versionText !== null) {
            return this.versionText;
        }
        const installation = this.installation();
        this.versionText = (installation && (packageVersion(installation) ?? (await builderVersion(installation.builder)))) || undefined;
        return this.versionText;
    }

    /** The installation to build `project` with, or undefined after telling the user there is none. */
    async requireInstallation(project?: vscode.Uri): Promise<VipInstallation | undefined> {
        const found = this.installation(project);
        if (found) {
            return found;
        }
        const configured = vscode.workspace.getConfiguration("visualProlog").get<string>("vipDir", "").trim();
        const message = configured
            ? `Visual Prolog was not found in '${configured}' (visualProlog.vipDir): the folder holds no bin64\\vipBuilder.exe.`
            : "Visual Prolog was not found: no folder holds bin64\\vipBuilder.exe.";
        const answer = await vscode.window.showErrorMessage(message, "Locate…", "Open Settings");
        if (answer === "Locate…") {
            return this.locate();
        }
        if (answer === "Open Settings") {
            void vscode.commands.executeCommand("workbench.action.openSettings", "visualProlog.vipDir");
        }
        return undefined;
    }

    /** Asks for `vipBuilder.exe` and keeps its installation in the user's settings. */
    async locate(): Promise<VipInstallation | undefined> {
        const picked = await vscode.window.showOpenDialog({
            title: "Visual Prolog: select vipBuilder.exe of the installation",
            openLabel: "Select",
            canSelectMany: false,
            filters: { "Visual Prolog builder": ["exe"] },
        });
        if (!picked) {
            return undefined;
        }
        const found = findInstallation(picked[0].fsPath, []);
        if (!found) {
            void vscode.window.showErrorMessage(`'${picked[0].fsPath}' is not the vipBuilder.exe of a Visual Prolog installation.`);
            return undefined;
        }
        await vscode.workspace.getConfiguration("visualProlog").update("vipDir", found.directory, vscode.ConfigurationTarget.Global);
        this.forgetInstallation();
        return found;
    }

    /** Starts the IDE of the installation on a project file. */
    async openInIde(project: vscode.Uri): Promise<void> {
        const installation = await this.requireInstallation(project);
        if (!installation) {
            return;
        }
        if (!installation.ide) {
            void vscode.window.showWarningMessage(`The installation in '${installation.directory}' has no IDE (Vip.exe).`);
            return;
        }
        if (!(await startDetached(installation.ide, [project.fsPath]))) {
            void vscode.window.showWarningMessage(`The IDE could not be started: ${installation.ide}`);
        }
    }

    /** Opens the help file with the Windows help, or the wiki when the installation has none. */
    async openHelp(): Promise<void> {
        const installation = await this.requireInstallation();
        const help = installation?.help;
        if (help && fs.existsSync(help) && (await startDetached("hh.exe", [help]))) {
            return;
        }
        void vscode.env.openExternal(vscode.Uri.parse("https://wiki.visual-prolog.com/index.php?title=Language_Reference"));
    }

    dispose(): void {
        this.onDidChangeSelection.dispose();
        this.log.dispose();
        this.diagnostics.dispose();
    }
}
