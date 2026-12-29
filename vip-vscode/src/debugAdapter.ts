import * as fs from "fs";
import * as path from "path";
import { splitCommandLine } from "./edit";

/**
 * The Debug Adapter of Visual Prolog. Since version 11 debugging is done by a separate program
 * that connects to the debugged process and speaks the Debug Adapter Protocol; the IDE and VS Code
 * alike start it and talk to it. It ships in the `bin64` (and `bin`) folder of the installation,
 * as `vipDA.exe` (the name the 12.x installations use).
 *
 * The adapter's file name may differ between versions, so it is recognized by its name: an `.exe`
 * whose name tells of debugging — `vipDA.exe`, `vipDebugAdapter.exe`, `DebugAdapter.exe`, … — is
 * taken; when several fit, the one that names both the debugger and the adapter wins.
 * `visualProlog.debug.adapter` names it outright, as a path or as a command line to which
 * arguments are allowed.
 */

export interface DebugAdapter {
    readonly command: string;
    /** Arguments that are part of the setting, before the launch configuration's own. */
    readonly args: readonly string[];
}

/** File names (lower case) known to be the adapter, best first. */
const KNOWN = ["vipda.exe", "vipdebugadapter.exe", "vipdbgadapter.exe", "debugadapter.exe", "vipdebugger.exe", "vipdebug.exe", "vipdap.exe", "vipdbg.exe"];

/** How much a file name looks like the adapter; 0 — not at all. */
function candidateScore(name: string): number {
    const lower = name.toLowerCase();
    if (!lower.endsWith(".exe")) {
        return 0;
    }
    const known = KNOWN.indexOf(lower);
    if (known >= 0) {
        return 100 - known;
    }
    const stem = lower.slice(0, -".exe".length);
    const debugging = /debug|dbg/.test(stem);
    const adapter = /adapter/.test(stem);
    if (debugging && adapter) {
        return 80;
    }
    if (adapter) {
        return 50;
    }
    if (debugging) {
        return 40;
    }
    return 0;
}

/** The file in `directory` that looks most like the adapter, if any. */
function adapterIn(directory: string): string | undefined {
    let names: string[];
    try {
        names = fs.readdirSync(directory);
    } catch {
        return undefined;
    }
    let best: { name: string; score: number } | undefined;
    for (const name of names) {
        const score = candidateScore(name);
        if (score > 0 && (!best || score > best.score)) {
            best = { name, score };
        }
    }
    return best && path.join(directory, best.name);
}

const isFile = (file: string): boolean => {
    try {
        return fs.statSync(file).isFile();
    } catch {
        return false;
    }
};

const isDirectory = (directory: string): boolean => {
    try {
        return fs.statSync(directory).isDirectory();
    } catch {
        return false;
    }
};

/** The adapter a setting names: a file, a folder to look in, or a command line `exe arguments…`. */
export function configuredAdapter(setting: string): DebugAdapter | undefined {
    const given = setting.trim().replace(/^"+|"+$/g, "");
    if (!given) {
        return undefined;
    }
    if (isFile(given)) {
        return { command: path.resolve(given), args: [] };
    }
    const parts = splitCommandLine(setting.trim());
    const [first, ...rest] = parts;
    if (first && rest.length > 0 && isFile(first)) {
        return { command: path.resolve(first), args: rest };
    }
    for (const candidate of [given, first]) {
        if (candidate && isDirectory(candidate)) {
            const found = adapterIn(candidate);
            if (found) {
                return { command: found, args: rest };
            }
        }
    }
    return undefined;
}

/**
 * The folders of the installation that hold an adapter, most suitable first. `bin` is the 32-bit
 * adapter and `bin64` the 64-bit one; an adapter only debugs a program of its own bitness — the
 * 64-bit `vipDA.exe` on a Win32 program stops with a WOW64 exception and never hits a breakpoint.
 */
export function adapterFolders(platform: string): readonly string[] {
    return platform === "Win32" ? ["bin", "bin64"] : ["bin64", "bin"];
}

/** The Debug Adapter of an installation: the configured one, else the one matching `platform`. */
export function findDebugAdapter(installation: { readonly directory: string }, configured = "", platform = ""): DebugAdapter | undefined {
    if (configured.trim()) {
        return configuredAdapter(configured);
    }
    for (const bin of adapterFolders(platform)) {
        const found = adapterIn(path.join(installation.directory, bin));
        if (found) {
            return { command: found, args: [] };
        }
    }
    return undefined;
}
