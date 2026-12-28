import { execFile, execFileSync } from "child_process";
import * as fs from "fs";
import * as path from "path";

/**
 * Where Visual Prolog is. The compiler, the builder and the IDE live in a directory the tools
 * call ProDir:
 *
 *     <ProDir>\bin64\vipBuilder.exe    <ProDir>\bin64\Vip.exe     <ProDir>\pfc\
 *     <ProDir>\bin\vipBuilder.exe      <ProDir>\bin\Vip.exe       <ProDir>\appData\doc\vip.chm
 *
 * `bin64` builds both platforms, `bin` only Win32. An installation may be a plain folder or an
 * npm package, `node_modules\@pdc_vip\visual-prolog`, which puts it somewhere inside a project.
 */

export interface VipInstallation {
    /** ProDir, without a trailing separator. */
    readonly directory: string;
    readonly builder: string;
    /** The IDE, `Vip.exe`. */
    readonly ide: string | undefined;
    /** The help file, `vip.chm`. */
    readonly help: string | undefined;
    /** The installation has 64-bit tools, so it can build x64. */
    readonly hasX64: boolean;
}

/** ProDir as `$(ProDir)` stands for it in a project file: with a trailing separator. */
export const proDirOf = (installation: VipInstallation): string => installation.directory + path.sep;

const exists = (file: string): boolean => fs.existsSync(file);

/** The installation whose directory is `directory`, if it is one. */
export function installationAt(directory: string): VipInstallation | undefined {
    const tools: string[] = [];
    for (const bin of ["bin64", "bin"]) {
        const dir = path.join(directory, bin);
        if (fs.existsSync(path.join(dir, "vipBuilder.exe"))) {
            tools.push(dir);
        }
    }
    const [first] = tools;
    if (!first) {
        return undefined;
    }
    const optional = (file: string): string | undefined => (exists(file) ? file : undefined);
    return {
        directory,
        builder: path.join(first, "vipBuilder.exe"),
        ide: optional(path.join(first, "Vip.exe")),
        help: optional(path.join(directory, "appData", "doc", "vip.chm")),
        hasX64: tools.some((dir) => path.basename(dir) === "bin64"),
    };
}

/** `directory` and each of its parents, nearest first. */
function ancestors(directory: string): string[] {
    const list = [path.resolve(directory)];
    for (let current = list[0]; ; ) {
        const parent = path.dirname(current);
        if (parent === current) {
            return list;
        }
        list.push(parent);
        current = parent;
    }
}

const NPM_PACKAGE = ["node_modules", "@pdc_vip", "visual-prolog"];
const npmPackageIn = (directory: string): string => path.join(directory, ...NPM_PACKAGE);

/** The npm-distributed installation in `directory` or in one of its parents. */
function npmInstallation(directory: string): VipInstallation | undefined {
    for (const parent of ancestors(directory)) {
        const found = installationAt(npmPackageIn(parent));
        if (found) {
            return found;
        }
    }
    return undefined;
}

/**
 * The npm-distributed installation somewhere below `folder`, three levels deep at most: a
 * workspace can hold it in one of its branches, `Backend\node_modules` next to the projects.
 */
function nestedInstallation(folder: string, maxDepth: number): VipInstallation | undefined {
    const queue: [string, number][] = [[folder, 0]];
    for (let visited = 0; queue.length > 0 && visited < 400; visited++) {
        const [directory, depth] = queue.shift() as [string, number];
        const found = installationAt(npmPackageIn(directory));
        if (found) {
            return found;
        }
        if (depth === maxDepth) {
            continue;
        }
        let entries: fs.Dirent[];
        try {
            entries = fs.readdirSync(directory, { withFileTypes: true });
        } catch {
            continue;
        }
        for (const entry of entries) {
            if (entry.isDirectory() && !entry.name.startsWith(".") && entry.name !== "node_modules") {
                queue.push([path.join(directory, entry.name), depth + 1]);
            }
        }
    }
    return undefined;
}

/** `vipBuilder` found through the `PATH`: the tool itself or the shim of a global npm package. */
function installationOnPath(): VipInstallation | undefined {
    for (const dir of (process.env.PATH ?? "").split(path.delimiter)) {
        if (!dir) {
            continue;
        }
        const exe = path.join(dir, "vipBuilder.exe");
        if (exists(exe)) {
            const found = installationAt(path.dirname(path.dirname(exe)));
            if (found) {
                return found;
            }
        }
        if (exists(path.join(dir, "vipBuilder.cmd")) || exists(path.join(dir, "vipBuilder"))) {
            const found = installationAt(npmPackageIn(dir));
            if (found) {
                return found;
            }
        }
    }
    return undefined;
}

/** The default value of a registry key; Windows only. */
function registryDefault(key: string): string | undefined {
    if (process.platform !== "win32") {
        return undefined;
    }
    try {
        const output = execFileSync("reg", ["query", key, "/ve"], { encoding: "utf8", windowsHide: true, stdio: ["ignore", "pipe", "ignore"] });
        return /\(Default\)\s+REG_\w+\s+(.*)/i.exec(output)?.[1]?.trim() || undefined;
    } catch {
        return undefined;
    }
}

let associated: VipInstallation | undefined | null = null;

/** The installation whose IDE opens `.vipprj` files, as the file association says. */
function associatedInstallation(): VipInstallation | undefined {
    if (associated !== null) {
        return associated;
    }
    const progId = registryDefault("HKCR\\.vipprj");
    const command = progId && registryDefault(`HKCR\\${progId}\\shell\\open\\command`);
    const exe = command && /^"(.*?\.exe)"|^(.*?\.exe)/i.exec(command);
    associated = (exe && installationAt(path.dirname(path.dirname(exe[1] ?? exe[2])))) || undefined;
    return associated;
}

/** An installation in one of the places the setup program puts it: `C:\VIP-…`, `Program Files\Visual Prolog …`. */
function defaultInstallation(): VipInstallation | undefined {
    const roots = [process.env["ProgramFiles(x86)"], process.env.ProgramFiles, "C:\\"].filter((root): root is string => !!root);
    for (const root of roots) {
        let names: string[];
        try {
            names = fs.readdirSync(root);
        } catch {
            continue;
        }
        for (const name of names) {
            const pattern = root.endsWith("\\") ? /^vip-/i : /^visual prolog/i;
            if (!pattern.test(name)) {
                continue;
            }
            const directory = path.join(root, name);
            const found = installationAt(directory) ?? installationAt(npmPackageIn(directory));
            if (found) {
                return found;
            }
        }
    }
    return undefined;
}

/**
 * The installation to use for the folders: the one named by the setting — and nothing else when
 * that one is wrong, the user should know — else one that `node_modules` holds in a folder or
 * one of its parents, then one anywhere below a folder, else the one on the `PATH`, then the one
 * Windows associates with project files, then one in its default place.
 */
export function findInstallation(configured: string, folders: readonly string[]): VipInstallation | undefined {
    const given = configured.trim().replace(/^"+|"+$/g, "");
    if (given) {
        const directory = path.basename(given).toLowerCase() === "vipbuilder.exe" ? path.dirname(path.dirname(given)) : given;
        return installationAt(path.resolve(directory));
    }
    for (const folder of folders) {
        const found = installationAt(folder) ?? npmInstallation(folder);
        if (found) {
            return found;
        }
    }
    for (const folder of folders) {
        const found = nestedInstallation(folder, 3);
        if (found) {
            return found;
        }
    }
    return installationOnPath() ?? associatedInstallation() ?? defaultInstallation();
}

/** The version the npm package declares, when the installation is one. */
export function packageVersion(installation: VipInstallation): string | undefined {
    const manifest = path.join(installation.directory, "package.json");
    if (!exists(manifest)) {
        return undefined;
    }
    try {
        const version = JSON.parse(fs.readFileSync(manifest, "utf8")).version;
        return typeof version === "string" ? version : undefined;
    } catch {
        return undefined;
    }
}

/** `Visual Prolog Builder 12 Step 7 Build 1200 Step 7; Build time: …` on its first line becomes `12.7`. */
export function formatBuilderVersion(output: string): string | undefined {
    const first = output.trim().split(/\r?\n/)[0];
    const m = /^Visual Prolog Builder\s+(\d+)\s+Step\s+(\d+)\b/i.exec(first);
    return m ? `${m[1]}.${m[2]}` : first || undefined;
}

/** The version `vipBuilder /ver` prints. */
export function builderVersion(builder: string): Promise<string | undefined> {
    return new Promise((resolve) => {
        try {
            execFile(builder, ["/ver"], { encoding: "utf8", windowsHide: true, timeout: 15000 }, (error, stdout) => {
                resolve(error && !stdout ? undefined : formatBuilderVersion(stdout));
            });
        } catch {
            resolve(undefined); // Node throws at once when the file is no program
        }
    });
}

/**
 * A path with the case the file system spells it with. The builder prints paths in lower case;
 * VS Code keys diagnostics by the URI, and one with a lower-cased path would not reach the open
 * document.
 */
export function trueCasePath(file: string): string {
    const normalized = path.normalize(file);
    try {
        const real = fs.realpathSync.native(normalized);
        if (real.toLowerCase() === normalized.toLowerCase()) {
            return real; // the same path — not a link to another place —, properly spelled
        }
    } catch {
        // Not there: the directories that are still give the spelling.
    }
    const root = path.parse(normalized).root;
    let result = root;
    for (const segment of normalized.slice(root.length).split(path.sep)) {
        if (segment) {
            result = path.join(result, trueCaseName(result, segment));
        }
    }
    return result;
}

function trueCaseName(directory: string, name: string): string {
    try {
        return fs.readdirSync(directory).find((entry) => entry.toLowerCase() === name.toLowerCase()) ?? name;
    } catch {
        return name;
    }
}
