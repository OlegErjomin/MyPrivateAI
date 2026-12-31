#!/usr/bin/env node
/**
 * Runs the extension's host tests. VS Code is started with the extension under development, a
 * profile of its own and the folder given; the test module runs in the extension host, and its
 * outcome is the exit code. Visual Prolog is looked up as the extension does, and named in the
 * profile's settings, so that the folder itself needs not contain it.
 *
 *   node scripts/test-host.js [folder] [test module]
 *   (default: ../GigaChat-App, out/host/navigation.e2e.js)
 */
"use strict";

const { spawn } = require("child_process");
const fs = require("fs");
const os = require("os");
const path = require("path");

const extension = path.resolve(__dirname, "..");
const folder = path.resolve(process.argv[2] ?? path.join(extension, "..", "GigaChat-App"));
const testModule = path.resolve(extension, process.argv[3] ?? path.join("out", "host", "navigation.e2e.js"));

/** `Code.exe`: the one named in `VSCODE_EXE`, the usual one, or the one `code` on the PATH starts. */
function codeExecutable() {
    const candidates = [process.env.VSCODE_EXE, path.join(process.env.LOCALAPPDATA ?? "", "Programs", "Microsoft VS Code", "Code.exe")].filter(Boolean);
    for (const candidate of candidates) {
        if (fs.existsSync(candidate)) {
            return candidate;
        }
    }
    for (const directory of (process.env.PATH ?? "").split(path.delimiter)) {
        const script = path.join(directory, "code.cmd");
        if (fs.existsSync(script)) {
            return path.join(directory, "..", "Code.exe");
        }
    }
    throw new Error("Code.exe was not found; set VSCODE_EXE");
}

/** The profile goes when VS Code has let go of it, which may take a moment after its exit. */
const remove = async (directory) => {
    for (let attempt = 0; ; attempt++) {
        try {
            fs.rmSync(directory, { recursive: true, force: true });
            return;
        } catch (error) {
            if (attempt >= 10) {
                console.error(error.message);
                return;
            }
            await new Promise((resolve) => setTimeout(resolve, 500));
        }
    }
};

/** What the extension logged about indexing, from the log files of the profile. */
function navigationLogLines(directory) {
    const found = [];
    const walk = (folder) => {
        for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
            const full = path.join(folder, entry.name);
            if (entry.isDirectory()) {
                walk(full);
            } else if (/Visual Prolog\.log$/i.test(entry.name)) {
                found.push(...fs.readFileSync(full, "utf8").split(/\r?\n/).filter((line) => /Navigation:|Visual Prolog:/.test(line)).map((line) => line.replace(/^\[?\d{4}-\d{2}-\d{2}[^\]]*\]?\s*/, "")));
            }
        }
    };
    try {
        walk(path.join(directory, "logs"));
    } catch {
        // No logs: nothing to show.
    }
    return found;
}

(async () => {
    if (!fs.existsSync(testModule)) {
        throw new Error(`${testModule} is not built; run npm run compile`);
    }
    const { findInstallation } = require(path.join(extension, "out", "toolchain.js"));
    const installation = findInstallation("", [folder, path.join(extension, "..")]);
    const profile = fs.mkdtempSync(path.join(os.tmpdir(), "vip-host-test-"));
    const settings = path.join(profile, "User", "settings.json");
    fs.mkdirSync(path.dirname(settings), { recursive: true });
    fs.writeFileSync(settings, JSON.stringify(installation ? { "visualProlog.vipDir": installation.directory } : {}, null, 4));
    console.log(`Visual Prolog: ${installation ? installation.directory : "not found; the PFC is not indexed"}`);

    const child = spawn(codeExecutable(), [
        `--extensionDevelopmentPath=${extension}`,
        `--extensionTestsPath=${testModule}`,
        `--user-data-dir=${profile}`,
        `--extensions-dir=${path.join(profile, "extensions")}`,
        "--disable-extensions",
        "--disable-workspace-trust",
        "--skip-welcome",
        "--skip-release-notes",
        "--new-window",
        folder,
    ], { stdio: "inherit" });
    const timeout = setTimeout(() => child.kill(), 10 * 60 * 1000);
    child.on("exit", (code) => {
        clearTimeout(timeout);
        for (const line of navigationLogLines(profile)) {
            console.log(line);
        }
        remove(profile).then(() => process.exit(code ?? 1));
    });
})().catch((error) => {
    console.error(error.message);
    process.exit(1);
});
