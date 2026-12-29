import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { runBuild } from "./build";
import { adapterFolders, findDebugAdapter, DebugAdapter } from "./debugAdapter";
import { launchInfo, LaunchInfo } from "./debugLaunch";
import { splitCommandLine } from "./edit";
import { contains } from "./paths";
import { runPlatform } from "./platform";
import { DapMessage, rulesDirectoryOf, VipDapBridge } from "./vipDapBridge";
import { VipWorkspace } from "./viprolog";
import { debugDirectoryOf, outputFile, VipProject } from "./vipProject";

/**
 * Debugging. Visual Prolog debugs through a Debug Adapter: a separate program that connects to the
 * debugged process and speaks the Debug Adapter Protocol. VS Code talks that protocol too, so a
 * debug session is the adapter of the installation, given the launch configuration: the project,
 * the program and its directory, the program's arguments, the platform, and the debug directory
 * that holds the symbols.
 *
 * The adapter — `vipDA.exe` — is close to the protocol but not quite: its framing is Visual
 * Prolog's `ContentLength:` framing, its `launch` request carries a camelCase `launchInfo` object,
 * its `initialize` request wants the installation's `appData\_Rules` folder as `clientID`, and it
 * cannot read Node's overlapped pipes. `vipDapBridge.ts` translates all of that; this file starts
 * the bridge as an inline debug adapter and builds `launchInfo` (`debugLaunch.ts`).
 *
 * A configuration in `launch.json` looks like this; `project`, `platform`, `args`, `cwd`,
 * `program` and `build` may all be left out:
 *
 *     {
 *         "type": "visual-prolog",
 *         "request": "launch",
 *         "name": "Debug gigaAgent",
 *         "project": "${workspaceFolder}/gigaAgent/gigaAgent.vipprj"
 *     }
 */

export const DEBUG_TYPE = "visual-prolog";

const error = (e: unknown): string => (e instanceof Error ? e.message : String(e));

/** The setting `visualProlog.debug.adapter`, unless the configuration names the adapter itself. */
function adapterSetting(config: vscode.DebugConfiguration): string {
    if (typeof config.adapter === "string" && config.adapter.trim()) {
        return config.adapter;
    }
    return vscode.workspace.getConfiguration("visualProlog", null).get<string>("debug.adapter", "");
}

/**
 * A path of a launch configuration made absolute. `${workspaceFolder}` is normally substituted by
 * VS Code before the configuration is resolved; it is done here too, for the values this extension
 * reads while VS Code still lets it fill the configuration in.
 */
function resolvePath(folder: vscode.WorkspaceFolder | undefined, value: string): string {
    const expanded = value
        .replace(/\$\{(?:workspaceFolder|workspaceRoot)\}/g, folder?.uri.fsPath ?? "$&")
        .replace(/\$\{workspaceFolder:([^}]+)\}/g, (whole: string, name: string): string => vscode.workspace.workspaceFolders?.find((candidate) => candidate.name === name)?.uri.fsPath ?? whole);
    return path.isAbsolute(expanded) || /^[A-Za-z]:[\\/]/.test(expanded) ? path.normalize(expanded) : path.resolve(folder?.uri.fsPath ?? ".", expanded);
}

export class VipDebugConfigurationProvider implements vscode.DebugConfigurationProvider {
    constructor(private readonly vip: VipWorkspace) {}

    /** The configuration **Add Configuration…** offers: the selected (or the active) project. */
    async provideDebugConfigurations(folder: vscode.WorkspaceFolder | undefined): Promise<vscode.DebugConfiguration[]> {
        const project = this.vip.selected ?? (await this.vip.projectFor(undefined, false));
        const inside = folder && project && contains(folder.uri.fsPath, project.fsPath);
        const relative = inside && folder && project ? path.relative(folder.uri.fsPath, project.fsPath).split(path.sep).join("/") : "app.vipprj";
        return [
            {
                type: DEBUG_TYPE,
                request: "launch",
                name: `Debug ${path.basename(relative, path.extname(relative))}`,
                project: `\${workspaceFolder}/${relative}`,
            },
        ];
    }

    /**
     * F5 with no `launch.json` — VS Code asks with an empty configuration: debug the project of the
     * active file. Otherwise only the gaps of the configuration are filled in.
     */
    async resolveDebugConfiguration(folder: vscode.WorkspaceFolder | undefined, config: vscode.DebugConfiguration): Promise<vscode.DebugConfiguration | undefined> {
        if (config.type !== DEBUG_TYPE) {
            return config;
        }
        if (!config.name) {
            config.name = "Debug Visual Prolog program";
        }
        if (!config.request) {
            config.request = "launch";
        }
        if (typeof config.project !== "string" || !config.project.trim()) {
            const project = await this.vip.projectFor(vscode.window.activeTextEditor?.document.uri, true);
            if (!project) {
                return undefined;
            }
            config.project = project.fsPath;
        }
        return config;
    }

    /** Everything the session needs — project, platform, build, program, adapter — is settled here. */
    async resolveDebugConfigurationWithSubstitutedVariables(folder: vscode.WorkspaceFolder | undefined, config: vscode.DebugConfiguration): Promise<vscode.DebugConfiguration | undefined> {
        if (config.type !== DEBUG_TYPE) {
            return config;
        }
        const projectPath = resolvePath(folder, String(config.project ?? ""));
        const project = vscode.Uri.file(projectPath);
        let parsed: VipProject;
        try {
            parsed = await this.vip.readProject(project);
        } catch (e) {
            void vscode.window.showErrorMessage(`'${path.basename(projectPath)}' is not a Visual Prolog project: ${error(e)}`);
            return undefined;
        }
        const installation = await this.vip.requireInstallation(project);
        if (!installation) {
            return undefined;
        }
        const settings = vscode.workspace.getConfiguration("visualProlog", project);
        const platform = runPlatform(
            parsed,
            project.fsPath,
            typeof config.platform === "string" ? config.platform : "auto",
            settings.get<string>("build.platform", "all"),
        );
        if (!findDebugAdapter(installation, adapterSetting(config), platform)) {
            const answer = await vscode.window.showErrorMessage(
                `No Visual Prolog Debug Adapter was found in '${installation.directory}' (${adapterFolders(platform).join(", ")}). Name it in the setting visualProlog.debug.adapter.`,
                "Open Settings",
            );
            if (answer === "Open Settings") {
                void vscode.commands.executeCommand("workbench.action.openSettings", "visualProlog.debug.adapter");
            }
            return undefined;
        }
        if (config.build !== false) {
            const code = await runBuild(this.vip, { project, target: "build", platform, args: settings.get<string[]>("debug.builderArguments", []) });
            if (code !== 0) {
                return undefined;
            }
        }

        const debugDirectory = typeof config.debugDirectory === "string" && config.debugDirectory.trim() ? resolvePath(folder, config.debugDirectory) : debugDirectoryOf(parsed, project.fsPath, platform);
        const explicitProgram = typeof config.program === "string" && config.program.trim() ? resolvePath(folder, config.program) : undefined;
        let program = explicitProgram ?? outputFile(parsed, project.fsPath, platform);
        if (!explicitProgram && !fs.existsSync(program)) {
            // A build that put the program in the debug directory.
            const alternative = path.join(debugDirectory, path.basename(program));
            if (fs.existsSync(alternative)) {
                program = alternative;
            }
        }
        if (!fs.existsSync(program)) {
            void vscode.window.showWarningMessage(`The program '${program}' does not exist: it was not built. Build the project or let the debug session build it.`);
            return undefined;
        }

        const args = Array.isArray(config.args)
            ? config.args
            : splitCommandLine(typeof config.args === "string" ? config.args : settings.get<string>("debug.arguments", ""));
        // The program's own directory, as the Visual Prolog IDE starts the debugged program; it is
        // where the program finds its `config.json` and what the console prompt shows.
        const cwd = typeof config.cwd === "string" && config.cwd.trim() ? resolvePath(folder, config.cwd) : path.dirname(program);
        config.project = project.fsPath;
        config.platform = platform;
        config.program = program;
        config.cwd = cwd;
        config.debugDirectory = debugDirectory;
        config.args = args;
        // `vipDA.exe` reads the launch request as `{ launchInfo: { executablePath, … } }` with the
        // camelCase fields of its own struct; `VipDapBridge` puts them into the launch request.
        config.launchInfo = launchInfo(program, cwd, args, project.fsPath, debugDirectory, parsed.attributes.rules === "DLL");
        this.vip.log.info(`debug launch: ${program} (${platform}), ${cwd}, ${debugDirectory}`);
        return config;
    }
}

/** Runs the adapter of the installation behind the framing and launch-request bridge. */
export class VipDebugAdapter implements vscode.DebugAdapter {
    private readonly emitter = new vscode.EventEmitter<vscode.DebugProtocolMessage>();
    readonly onDidSendMessage = this.emitter.event;
    private readonly bridge: VipDapBridge;

    constructor(vip: VipWorkspace, options: { adapter: DebugAdapter; adapterArgs: readonly string[]; cwd: string; rulesDirectory: string; launchInfo: LaunchInfo }) {
        this.bridge = new VipDapBridge({
            pipeScript: path.join(__dirname, "..", "resources", "vipDapPipe.ps1"),
            adapter: options.adapter.command,
            adapterArgs: [...options.adapter.args, ...options.adapterArgs],
            cwd: options.cwd,
            rulesDirectory: options.rulesDirectory,
            launchInfo: options.launchInfo,
            onMessage: (message) => this.emitter.fire(message as unknown as vscode.DebugProtocolMessage),
            onError: (message) => vip.log.warn(message),
            onExit: (code, signal) => vip.log.info(`debug adapter exited: code ${code ?? "-"}, signal ${signal ?? "-"}`),
            log: (message) => vip.log.trace(message),
        });
    }

    handleMessage(message: vscode.DebugProtocolMessage): void {
        this.bridge.send(message as unknown as DapMessage);
    }

    dispose(): void {
        this.bridge.dispose();
        this.emitter.dispose();
    }
}

/** Starts the adapter of the installation VS Code talks to for the session. */
export class VipDebugAdapterFactory implements vscode.DebugAdapterDescriptorFactory {
    constructor(private readonly vip: VipWorkspace) {}

    createDebugAdapterDescriptor(session: vscode.DebugSession): vscode.ProviderResult<vscode.DebugAdapterDescriptor> {
        const config = session.configuration;
        const projectPath = typeof config.project === "string" ? config.project : "";
        const installation = this.vip.installation(vscode.Uri.file(projectPath));
        const adapter = installation && findDebugAdapter(installation, adapterSetting(config), typeof config.platform === "string" ? config.platform : "");
        if (!adapter) {
            void vscode.window.showErrorMessage("No Visual Prolog Debug Adapter was found. Set visualProlog.debug.adapter to the Debug Adapter of the installation.");
            return undefined;
        }
        const info = config.launchInfo as LaunchInfo | undefined;
        if (!info || typeof info !== "object") {
            void vscode.window.showErrorMessage("The Visual Prolog launch configuration has no launchInfo: resolve the configuration through the Visual Prolog debugger.");
            return undefined;
        }
        const configuredArgs = Array.isArray(config.adapterArguments) ? config.adapterArguments.filter((arg: unknown): arg is string => typeof arg === "string") : [];
        // Without `/nopresent` the adapter shows the debugged program's console in its own terminal
        // window; with it the program's output goes to a console nobody sees.
        const own = configuredArgs;
        const cwd = typeof config.cwd === "string" && config.cwd && fs.existsSync(config.cwd) ? config.cwd : path.dirname(info.executablePath);
        this.vip.log.info(`debug adapter: ${adapter.command}${adapter.args.length || own.length ? " " + [...adapter.args, ...own].join(" ") : ""}`);
        const rulesDirectory = rulesDirectoryOf(installation!.directory);
        if (!fs.existsSync(rulesDirectory)) {
            this.vip.log.warn(`the Visual Prolog rules folder '${rulesDirectory}' does not exist; vipDA.exe may refuse to launch`);
        }
        return new vscode.DebugAdapterInlineImplementation(
            new VipDebugAdapter(this.vip, { adapter, adapterArgs: own, cwd, rulesDirectory, launchInfo: info }),
        );
    }
}

/** Logs what passes between VS Code and the adapter to the Output panel's "Visual Prolog" log. */
export class VipDebugAdapterTrackerFactory implements vscode.DebugAdapterTrackerFactory {
    constructor(private readonly vip: VipWorkspace) {}

    createDebugAdapterTracker(session: vscode.DebugSession): vscode.ProviderResult<vscode.DebugAdapterTracker> {
        const log = this.vip.log;
        const text = (message: unknown): string => {
            try {
                const json = typeof message === "string" ? message : JSON.stringify(message);
                return json === undefined ? String(message) : json;
            } catch {
                return String(message);
            }
        };
        const tracked = new Set(["initialize", "launch", "setBreakpoints", "configurationDone", "continue", "next", "stepIn", "stepOut", "pause", "disconnect", "threads", "stackTrace"]);
        const trackedEvents = new Set(["initialized", "stopped", "continued", "exited", "terminated", "breakpoint"]);
        return {
            onWillReceiveMessage: (message) => {
                const m = message as { type?: string; command?: string; arguments?: unknown };
                if (m.type === "request" && m.command && tracked.has(m.command)) {
                    const args = m.command === "initialize" || m.command === "launch" || m.command === "setBreakpoints" ? ` ${text(m.arguments).slice(0, 400)}` : "";
                    log.info(`dap → ${m.command}${args}`);
                } else {
                    log.trace(`dap → ${text(message)}`);
                }
            },
            onDidSendMessage: (message) => {
                const m = message as { type?: string; event?: string; command?: string; body?: unknown };
                if (m.type === "event" && m.event && trackedEvents.has(m.event)) {
                    log.info(`dap ← event ${m.event} ${text(m.body).slice(0, 400)}`);
                } else if (m.type === "response" && m.command && tracked.has(m.command)) {
                    log.info(`dap ← response ${m.command} ${text(m.body).slice(0, 200)}`);
                } else {
                    log.trace(`dap ← ${text(message)}`);
                }
            },
            onError: (error) => log.warn(`debug adapter error: ${error.message}`),
            onExit: (code, signal) => log.warn(`debug adapter exited: code ${code ?? "-"}, signal ${signal ?? "-"}`),
        };
    }
}

/** Registers the debug configuration provider, the adapter factory and the protocol log of `visual-prolog`. */
export function registerDebug(vip: VipWorkspace): vscode.Disposable[] {
    return [
        vscode.debug.registerDebugConfigurationProvider(DEBUG_TYPE, new VipDebugConfigurationProvider(vip)),
        vscode.debug.registerDebugAdapterDescriptorFactory(DEBUG_TYPE, new VipDebugAdapterFactory(vip)),
        vscode.debug.registerDebugAdapterTrackerFactory(DEBUG_TYPE, new VipDebugAdapterTrackerFactory(vip)),
    ];
}

/** What the **Debug** command runs: a launch configuration of the project, resolved and started by VS Code. */
export function startDebug(vip: VipWorkspace, project: vscode.Uri): Promise<boolean> {
    const folder = vscode.workspace.getWorkspaceFolder(project) ?? vscode.workspace.workspaceFolders?.[0];
    const config: vscode.DebugConfiguration = {
        type: DEBUG_TYPE,
        request: "launch",
        name: `Debug ${path.basename(project.fsPath, path.extname(project.fsPath))}`,
        project: project.fsPath,
    };
    return new Promise<boolean>((resolve) => {
        vscode.debug.startDebugging(folder, config).then(
            (started) => {
                if (!started) {
                    vip.log.warn(`the debug session of ${project.fsPath} could not start`);
                }
                resolve(started);
            },
            (e) => {
                vip.log.warn(`the debug session of ${project.fsPath} could not start: ${error(e)}`);
                resolve(false);
            },
        );
    });
}
