"use strict";

/**
 * Where Visual Prolog is. The IDE's project templates are part of an installation, as the builder
 * is:
 *
 *     <ProDir>\appData\ProjectTemplates\        <ProDir>\bin64\vipBuilder.exe
 *
 * An installation may be a plain folder or the npm package `@pdc_vip\visual-prolog`, which puts it
 * in a `node_modules` somewhere inside a project. The lookup is the one of the Visual Prolog
 * extension for VS Code (`vip-vscode\src\toolchain.ts`), so that both find the same ProDir.
 */

const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

const NPM_PACKAGE = path.join("node_modules", "@pdc_vip", "visual-prolog");

/**
 * The installation whose directory is `directory`, when its `bin` or `bin64` holds the builder.
 * `bin64` is preferred: it builds both platforms.
 */
function installationAt(directory) {
    const bins = ["bin64", "bin"].filter((bin) => fs.existsSync(path.join(directory, bin, "vipBuilder.exe")));
    if (bins.length === 0) {
        return undefined;
    }
    return {
        /** ProDir, without a trailing separator. */
        directory,
        builder: path.join(directory, bins[0], "vipBuilder.exe"),
        templates: path.join(directory, "appData", "ProjectTemplates"),
    };
}

/** `directory` and each of its parents, nearest first. */
function ancestors(directory) {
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

/** The npm-distributed installation in `directory` or in one of its parents. */
function npmInstallation(directory) {
    for (const parent of ancestors(directory)) {
        const found = installationAt(path.join(parent, NPM_PACKAGE));
        if (found) {
            return found;
        }
    }
    return undefined;
}

/**
 * The npm-distributed installation somewhere below `folder`, `maxDepth` levels deep at most: a
 * workspace can hold it in one of its branches, `Backend\node_modules` next to the projects.
 */
function nestedInstallation(folder, maxDepth) {
    const queue = [[folder, 0]];
    for (let visited = 0; queue.length > 0 && visited < 400; visited++) {
        const [directory, depth] = queue.shift();
        const found = installationAt(path.join(directory, NPM_PACKAGE));
        if (found) {
            return found;
        }
        if (depth === maxDepth) {
            continue;
        }
        let entries;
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

/** `vipBuilder` found through the `PATH`: the tool itself, or the shim of a global npm package. */
function installationOnPath() {
    for (const dir of (process.env.PATH ?? "").split(path.delimiter)) {
        if (!dir) {
            continue;
        }
        const exe = path.join(dir, "vipBuilder.exe");
        if (fs.existsSync(exe)) {
            const found = installationAt(path.dirname(path.dirname(exe)));
            if (found) {
                return found;
            }
        }
        if (fs.existsSync(path.join(dir, "vipBuilder.cmd")) || fs.existsSync(path.join(dir, "vipBuilder"))) {
            const found = installationAt(path.join(dir, NPM_PACKAGE));
            if (found) {
                return found;
            }
        }
    }
    return undefined;
}

/** The default value of a registry key; Windows only. */
function registryDefault(key) {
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

/** The installation whose IDE opens `.vipprj` files, as the file association says. */
function associatedInstallation() {
    const progId = registryDefault("HKCR\\.vipprj");
    const command = progId && registryDefault(`HKCR\\${progId}\\shell\\open\\command`);
    const exe = command && /^"(.*?\.exe)"|^(.*?\.exe)/i.exec(command);
    return (exe && installationAt(path.dirname(path.dirname(exe[1] ?? exe[2])))) || undefined;
}

/** An installation where the setup program puts it: `C:\VIP-…`, `Program Files\Visual Prolog …`. */
function defaultInstallation() {
    const roots = [process.env["ProgramFiles(x86)"], process.env.ProgramFiles, "C:\\"].filter((root) => !!root);
    for (const root of roots) {
        let names;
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
            const found = installationAt(directory) ?? installationAt(path.join(directory, NPM_PACKAGE));
            if (found) {
                return found;
            }
        }
    }
    return undefined;
}

/**
 * The installation to use: the one named by `configured` — a ProDir or the builder itself, and
 * nothing else when that one is wrong, the user should know — else one that `node_modules` holds
 * in a folder or one of its parents, then one anywhere below a folder, else the one on the `PATH`,
 * then the one Windows associates with project files, then one in its default place.
 */
function findInstallation(configured, folders) {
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

module.exports = { findInstallation, installationAt };
