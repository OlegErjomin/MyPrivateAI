import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { runBuild } from "./build";
import { goToCounterpart } from "./counterpart";
import { splitCommandLine } from "./edit";
import { newClass } from "./newClass";
import { VipWorkspace } from "./viprolog";
import { buildablePlatforms, outputFile, VipProject } from "./vipProject";

/** The commands of the extension; `visualProlog.` is fixed in package.json. */
const PREFIX = "visualProlog";

const error = (e: unknown): string => (e instanceof Error ? e.message : String(e));

/** The platform **Run** starts: the setting, else the one of the build setting, else the one whose program is there. */
function runPlatform(project: VipProject, projectFile: string, setting: string, buildSetting: string): string {
    const buildable = buildablePlatforms(project);
    if (setting !== "auto") {
        return setting;
    }
    if (buildSetting !== "all" && buildable.includes(buildSetting)) {
        return buildSetting;
    }
    return buildable.find((platform) => fs.existsSync(outputFile(project, projectFile, platform))) ?? buildable[0] ?? "Win32";
}

export function registerCommands(vip: VipWorkspace): vscode.Disposable[] {
    const config = (): vscode.WorkspaceConfiguration => vscode.workspace.getConfiguration("visualProlog");
    const terminals = new Map<string, vscode.Terminal>();
    /** The project a command works with: the `.vipprj` it was invoked on, else the current one. */
    const projectOf = async (argument?: unknown): Promise<vscode.Uri | undefined> => {
        if (argument instanceof vscode.Uri && /\.vipprj$/i.test(argument.path)) {
            return argument;
        }
        return vip.projectFor(argument instanceof vscode.Uri ? argument : undefined);
    };

    /** Builds; settles with the builder's exit code. */
    const build = async (target: "build" | "rebuild", argument?: unknown, platform = config().get<string>("build.platform", "all")): Promise<number | undefined> => {
        const project = await projectOf(argument);
        if (!project) {
            return undefined;
        }
        const code = await runBuild(vip, { project, target, platform, args: [] });
        if (code === undefined || !vip.diagnostics.last) {
            return code;
        }
        const { errors, warnings } = vip.diagnostics.last;
        void vscode.window.setStatusBarMessage(`Visual Prolog: ${code === 0 ? "built" : "build failed"} — ${errors} ${errors === 1 ? "error" : "errors"}, ${warnings} ${warnings === 1 ? "warning" : "warnings"}`, 8000);
        return code;
    };

    const commands: Record<string, (...args: unknown[]) => unknown> = {
        build: (argument?: unknown) => build("build", argument),
        rebuild: (argument?: unknown) => build("rebuild", argument),

        buildPlatform: async (argument?: unknown): Promise<number | undefined> => {
            const project = await projectOf(argument);
            if (!project) {
                return undefined;
            }
            let platforms = ["Win32", "x64"];
            try {
                platforms = buildablePlatforms(await vip.readProject(project));
            } catch {
                // A project file that cannot be read offers both platforms.
            }
            const pick = await vscode.window.showQuickPick(
                [{ label: "all", description: "Win32 first, then x64" }, ...platforms.map((platform) => ({ label: platform, description: "the platform of the project" }))],
                { title: "Visual Prolog: build for platform", placeHolder: "Which platform to build" },
            );
            return pick ? build("build", project, pick.label) : undefined;
        },

        /** Builds the platform it runs, then starts the program in a terminal; settles with the exit code of the build. */
        run: async (argument?: unknown): Promise<number | undefined> => {
            const project = await projectOf(argument);
            if (!project) {
                return undefined;
            }
            let parsed: VipProject;
            try {
                parsed = await vip.readProject(project);
            } catch (e) {
                void vscode.window.showErrorMessage(`'${path.basename(project.fsPath)}' is not a Visual Prolog project: ${error(e)}`);
                return undefined;
            }
            const platform = runPlatform(parsed, project.fsPath, config().get<string>("run.platform", "auto"), config().get<string>("build.platform", "all"));
            const code = await runBuild(vip, { project, target: "build", platform, args: [] });
            if (code !== 0) {
                return code;
            }
            const program = outputFile(parsed, project.fsPath, platform);
            if (!fs.existsSync(program)) {
                void vscode.window.showWarningMessage(`The build produced no '${program}'.`);
                return code;
            }
            const key = `${project.fsPath.toLowerCase()}|${platform}`;
            terminals.get(key)?.dispose();
            const terminal = vscode.window.createTerminal({
                name: `${path.basename(project.path, ".vipprj")} (${platform})`,
                cwd: path.dirname(project.fsPath),
                shellPath: program,
                shellArgs: splitCommandLine(config().get<string>("run.arguments", "")),
            });
            terminals.set(key, terminal);
            terminal.show();
            return code;
        },

        selectProject: () => vip.select(),
        locateVipDir: () => vip.locate(),
        newClass: (argument?: unknown) => newClass(vip, argument),
        goToCounterpart: () => goToCounterpart(),
        openHelp: () => vip.openHelp(),
    };
    /** The commands whose project file is the argument, the current one otherwise. */
    const withProject = (action: (project: vscode.Uri) => Promise<unknown>) => async (argument?: unknown): Promise<void> => {
        const project = await projectOf(argument);
        if (project) {
            await action(project);
        }
    };
    commands.openInIde = withProject((project) => vip.openInIde(project));

    return Object.entries(commands).map(([name, command]) => vscode.commands.registerCommand(`${PREFIX}.${name}`, command));
}
