import { spawn } from "child_process";
import * as os from "os";
import * as path from "path";
import * as vscode from "vscode";
import { BuildLog, LineBuffer } from "./buildOutput";
import { VipWorkspace } from "./viprolog";

/**
 * Building with `vipBuilder`. A build is a task of type `visual-prolog` whose terminal runs the
 * builder and reads what it says; the **Build** and **Rebuild** commands start the same task and
 * wait for it. A task in `tasks.json` looks like this:
 *
 *     { "label": "build agent", "type": "visual-prolog", "project": "GigaChat-App/gigaAgent/gigaAgent.vipprj" }
 */

export const TASK_TYPE = "visual-prolog";
const SOURCE = "Visual Prolog";

export interface BuildOptions {
    readonly project: vscode.Uri;
    readonly target: "build" | "rebuild";
    /** `all`, `Win32` or `x64`. */
    readonly platform: string;
    /** Arguments after the builder's own: the ones of the task definition. */
    readonly args: readonly string[];
}

/** The arguments the setting `visualProlog.build.builderArguments` adds. */
function settingArguments(): string[] {
    return vscode.workspace.getConfiguration("visualProlog", null).get<string[]>("build.builderArguments", []);
}

/** The command line of the builder for a build. */
export function builderArguments(options: BuildOptions): string[] {
    const args = [options.target === "rebuild" ? "/rebuild" : "/build", options.project.fsPath];
    if (options.platform !== "all") {
        args.push("/platform", options.platform);
    }
    return [...args, ...settingArguments(), ...options.args];
}

interface BuilderRun {
    done: Promise<number>;
    kill: () => void;
}

/**
 * Runs the builder on a project. `write` receives the output as a terminal shows it; `done`
 * settles with the exit code once the problems are in the Problems panel.
 */
function runBuilder(vip: VipWorkspace, options: BuildOptions, write: (text: string) => void): BuilderRun {
    const log = new BuildLog();
    let finish!: (code: number) => void;
    const done = new Promise<number>((resolve) => {
        finish = resolve;
    });
    const installation = vip.installation(options.project);
    if (!installation) {
        write("Visual Prolog was not found: set visualProlog.vipDir, or run 'Visual Prolog: Locate Visual Prolog Installation'.\r\n");
        finish(1);
        return { done, kill: () => undefined };
    }
    const args = builderArguments(options);
    vip.diagnostics.clear();
    vip.log.info(`${options.target} ${options.project.fsPath} for ${options.platform}`);
    write(`${installation.builder} ${args.join(" ")}\r\n\r\n`);
    const child = spawn(installation.builder, args, { cwd: path.dirname(options.project.fsPath), windowsHide: true });
    const stdout = new LineBuffer();
    const stderr = new LineBuffer();
    const handle = (line: string): void => {
        write(line + "\r\n");
        log.push(line);
    };
    let spawnError: string | undefined;
    child.stdout.setEncoding("utf8");
    child.stderr.setEncoding("utf8");
    child.stdout.on("data", (chunk: string) => stdout.push(chunk).forEach(handle));
    child.stderr.on("data", (chunk: string) => stderr.push(chunk).forEach(handle));
    child.on("error", (error) => {
        spawnError = error.message;
    });
    child.on("close", (code) => {
        [...stdout.flush(), ...stderr.flush()].forEach(handle);
        const exitCode = spawnError ? 1 : code ?? 1;
        const failure = spawnError && `Cannot start ${installation.builder}: ${spawnError}`;
        if (failure) {
            write(`\r\n${failure}\r\n`);
        }
        const reported = vip.diagnostics.report(options.project, log, exitCode, failure);
        vip.log.info(`exit code ${exitCode}: ${reported.errors} errors, ${reported.warnings} warnings`);
        finish(exitCode);
    });
    return { done, kill: () => child.kill() };
}

/** The terminal of a build task: it starts the builder when it opens and ends when the builder does. */
class BuilderTerminal implements vscode.Pseudoterminal {
    private readonly written = new vscode.EventEmitter<string>();
    private readonly closed = new vscode.EventEmitter<number | void>();
    private run: BuilderRun | undefined;
    readonly onDidWrite = this.written.event;
    readonly onDidClose = this.closed.event;

    constructor(private readonly vip: VipWorkspace, private readonly options: BuildOptions, private readonly finished: (code: number) => void) {}

    open(): void {
        this.run = runBuilder(this.vip, this.options, (text) => this.written.fire(text));
        void this.run.done.then((code) => {
            this.closed.fire(code);
            this.finished(code);
        });
    }

    close(): void {
        this.run?.kill();
    }

    handleInput(data: string): void {
        if (data === "\x03") {
            this.run?.kill(); // Ctrl+C
        }
    }
}

/** A task that builds a project; `done` settles with the builder's exit code. */
export function createBuildTask(vip: VipWorkspace, options: BuildOptions): { task: vscode.Task; done: Promise<number> } {
    const definition = {
        type: TASK_TYPE,
        project: vscode.workspace.getWorkspaceFolder(options.project) ? vscode.workspace.asRelativePath(options.project) : options.project.fsPath,
        target: options.target,
        platform: options.platform,
        args: [...options.args],
    };
    let finish!: (code: number) => void;
    const done = new Promise<number>((resolve) => {
        finish = resolve;
    });
    const execution = new vscode.CustomExecution(async () => new BuilderTerminal(vip, options, finish));
    const task = new vscode.Task(definition, vscode.workspace.getWorkspaceFolder(options.project) ?? vscode.TaskScope.Workspace, taskName(options), SOURCE, execution, []);
    task.group = vscode.TaskGroup.Build;
    task.presentationOptions = { reveal: vscode.TaskRevealKind.Always, panel: vscode.TaskPanelKind.Dedicated, clear: false, showReuseMessage: true };
    return { task, done };
}

function taskName(options: BuildOptions): string {
    return `${options.target === "rebuild" ? "Rebuild" : "Build"} ${path.basename(options.project.path, ".vipprj")} (${options.platform})`;
}

/** `${workspaceFolder}`, `${workspaceFolder:name}`, `${userHome}` and `${env:NAME}` in a task definition's path. */
function expandTaskVariables(value: string, scope: unknown): string {
    return value.replace(/\$\{(workspaceFolder(?::[^}]+)?|userHome|env:[^}]+)\}/g, (whole: string, name: string): string => {
        const isFolder = (candidate: unknown): candidate is vscode.WorkspaceFolder => !!candidate && typeof candidate === "object" && "uri" in candidate && "name" in candidate;
        if (name === "workspaceFolder" && isFolder(scope)) {
            return scope.uri.fsPath;
        }
        if (name.startsWith("workspaceFolder:")) {
            const folder = vscode.workspace.workspaceFolders?.find((candidate) => candidate.name === name.slice("workspaceFolder:".length));
            return folder ? folder.uri.fsPath : whole;
        }
        if (name === "userHome") {
            return os.homedir();
        }
        if (name.startsWith("env:")) {
            return process.env[name.slice(4)] ?? whole;
        }
        return whole;
    });
}

/** The project file a task definition names: absolute, or relative to the task's folder. */
async function projectOf(task: vscode.Task, value: unknown): Promise<vscode.Uri | undefined> {
    if (typeof value !== "string" || !value.trim()) {
        return undefined;
    }
    const spec = expandTaskVariables(value.trim(), task.scope).split("/").join(path.sep);
    if (path.isAbsolute(spec)) {
        return vscode.Uri.file(spec);
    }
    const exists = async (uri: vscode.Uri): Promise<boolean> => {
        try {
            await vscode.workspace.fs.stat(uri);
            return true;
        } catch {
            return false;
        }
    };
    const isFolder = (candidate: unknown): candidate is vscode.WorkspaceFolder => !!candidate && typeof candidate === "object" && "uri" in candidate && "index" in candidate;
    const folders = isFolder(task.scope) ? [task.scope] : (vscode.workspace.workspaceFolders ?? []);
    for (const folder of folders) {
        const uri = vscode.Uri.joinPath(folder.uri, ...spec.split(path.sep));
        if (await exists(uri)) {
            return uri;
        }
    }
    return folders.length > 0 ? vscode.Uri.joinPath(folders[0].uri, ...spec.split(path.sep)) : undefined;
}

export class BuildTaskProvider implements vscode.TaskProvider {
    constructor(private readonly vip: VipWorkspace) {}

    /** A build and a rebuild for every project of the workspace, with the platform of the setting. */
    async provideTasks(): Promise<vscode.Task[]> {
        const platform = vscode.workspace.getConfiguration("visualProlog").get<string>("build.platform", "all");
        const tasks: vscode.Task[] = [];
        for (const project of (await this.vip.projects()).slice(0, 20)) {
            for (const target of ["build", "rebuild"] as const) {
                tasks.push(createBuildTask(this.vip, { project, target, platform, args: [] }).task);
            }
        }
        return tasks;
    }

    async resolveTask(task: vscode.Task): Promise<vscode.Task | undefined> {
        const definition = task.definition;
        if (definition.type !== TASK_TYPE) {
            return undefined;
        }
        const project = await projectOf(task, definition.project);
        if (!project) {
            void vscode.window.showErrorMessage(`The Visual Prolog task '${task.name}' names no project file.`);
            return undefined;
        }
        const options: BuildOptions = {
            project,
            target: definition.target === "rebuild" ? "rebuild" : "build",
            platform: typeof definition.platform === "string" ? definition.platform : vscode.workspace.getConfiguration("visualProlog").get<string>("build.platform", "all"),
            args: Array.isArray(definition.args) ? definition.args.filter((arg: unknown): arg is string => typeof arg === "string") : [],
        };
        return createBuildTask(this.vip, options).task;
    }
}

/** Starts a build as a task and settles with the builder's exit code, or with undefined when it could not start. */
export async function runBuild(vip: VipWorkspace, options: BuildOptions): Promise<number | undefined> {
    if (!(await vip.requireInstallation(options.project))) {
        return undefined;
    }
    const { task, done } = createBuildTask(vip, options);
    try {
        await vscode.tasks.executeTask(task);
    } catch (error) {
        void vscode.window.showErrorMessage(`The build could not start: ${error instanceof Error ? error.message : String(error)}`);
        return undefined;
    }
    return done;
}
