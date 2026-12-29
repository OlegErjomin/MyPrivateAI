import { spawnSync } from "child_process";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import * as assert from "node:assert/strict";
import { test } from "node:test";
import { findDebugAdapter } from "../debugAdapter";
import { launchInfo } from "../debugLaunch";
import { rulesDirectoryOf } from "../vipDapBridge";
import { findInstallation } from "../toolchain";
import { debugDirectoryOf, outputFile, parseVipProject } from "../vipProject";
import { DapSession } from "./dapSession";
import { repoFolder } from "./fixtures";

/**
 * A console program to debug. It writes lines with blank lines around a loop of three turns;
 * the breakpoint is the first line of `report`, where the turn is written.
 */
const sources: ReadonlyArray<readonly [string, string]> = [
    ["debuggee.vipprj", String.raw`<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<projectData-map auto-formatting="true" debug_directory="deb" description="debuggee" final_directory="exe" intermediate_directory="obj" pattern="Console application" rules="Console" version="6">
  <include_directory-list>
    <include_directory>.</include_directory>
    <include_directory>$(ProDir)</include_directory>
  </include_directory-list>
  <item-set key="filename">
    <item-map filename="$(ProDir)lib\vipInit.lib" />
    <item-map filename="$(ProDir)lib\vipKernel.lib" />
    <item-map filename="$(ProDir)lib\vipRun.lib" />
    <item-map filename="$(ProDir)lib\win32.lib" />
    <item-map filename="$(ProDir)pfc\application\Exe\exe.pack" />
    <item-map filename="$(ProDir)pfc\console\console.pack" />
    <item-map filename="$(ProDir)pfc\core.pack" />
    <item-map filename="main.pack" />
  </item-set>
  <setting-set key="target">
    <setting-map target="Win32">
      <var-list>
        <var-map name="Target.Machine" value="x86" />
      </var-list>
    </setting-map>
    <setting-map target="x64">
      <var-list>
        <var-map name="Target.Machine" value="x64" />
        <var-map name="Target.DirPrefix" value="64" />
      </var-list>
    </setting-map>
  </setting-set>
</projectData-map>
`],
    ["main.ph", String.raw`% publicly used packages
#include @"pfc\core.ph"

% exported classes
#include @"main.cl"
`],
    ["main.cl", String.raw`class main
    open core

predicates
    run : runnable.

end class main
`],
    ["main.pack", String.raw`% own pack
#include @"main.ph"

% privately used packages
#include @"pfc\core.ph"
#include @"pfc\console\console.ph"
#include @"pfc\application\Exe\exe.ph"

% implementations
#include @"main.pro"
`],
    ["main.pro", String.raw`implement main
    open core

clauses
    run() :-
        console::init(),
        console::write("Before the loop\n\n"),
        turns(3),
        console::write("After the loop\n\n"),
        console::write("Done\n"),
        succeed.

class predicates
    turns : (integer Left).
clauses
    turns(0) :- !.
    turns(Left) :-
        report(4 - Left),
        turns(Left - 1).

class predicates
    report : (integer Turn).
clauses
    report(Turn) :-
        console::write("Turn ", Turn, "\n"),
        console::write("\n").

end implement main

goal
    console::runUtf8(main::run).
`],
];

test("a session with the installation's vipDA.exe: breakpoint, threads, stack, variables, continue", {
    skip: (!process.env.VIP_DEBUG_TEST && "set VIP_DEBUG_TEST=1: it builds the program below with the installation's vipBuilder and debugs it with vipDA.exe; the program's console window shows") || !repoFolder() && "the repository the extension is part of is not there",
    timeout: 600000,
}, async (t) => {
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "vip-vscode-debug-"));
    t.diagnostic(`the program is built in ${scratch}; the folder is kept when a session fails`);
    for (const [name, text] of sources) {
        // As the IDE writes them: UTF-8 with a byte order mark, CRLF.
        fs.writeFileSync(path.join(scratch, name), "\ufeff" + text.replace(/\r?\n/g, "\r\n"), "utf8");
    }
    const projectFile = path.join(scratch, "debuggee.vipprj");
    const found = findInstallation("", [repoFolder() as string, scratch]);
    if (!found) {
        throw new Error("Visual Prolog was not found");
    }
    const installation = found;
    const project = parseVipProject(fs.readFileSync(projectFile, "utf8"));
    const source = path.join(scratch, "main.pro");
    const line = fs.readFileSync(source, "utf8").split(/\r?\n/).findIndex((text) => text.includes('"Turn ", Turn')) + 1;

    for (const platform of ["Win32", ...(installation.hasX64 ? ["x64"] : [])] as const) {
        const build = spawnSync(installation.builder, ["/build", projectFile, "/platform", platform], { cwd: scratch, encoding: "utf8", timeout: 480000 });
        assert.equal(build.status, 0, `${build.stdout ?? ""}${build.stderr ?? ""}`);
        const program = outputFile(project, projectFile, platform);
        const picked = findDebugAdapter(installation, "", platform);
        if (!picked) {
            throw new Error(`no Debug Adapter for ${platform} in '${installation.directory}'`);
        }
        const adapter = picked;
        // The adapter of the program's own bitness, when the installation has it.
        const own = path.join(installation.directory, platform === "Win32" ? "bin" : "bin64", "vipDA.exe");
        if (fs.existsSync(own)) {
            assert.equal(adapter.command, own);
        }
        const cwd = path.dirname(program);
        const session = new DapSession({ adapter: adapter.command, cwd, rulesDirectory: rulesDirectoryOf(installation.directory), launchInfo: launchInfo(program, cwd, [], projectFile, debugDirectoryOf(project, projectFile, platform), false) });
        try {
            // As VS Code: the launch request is not waited for, the initialized event drives on.
            assert.equal((await session.request("initialize", { adapterID: "visual-prolog", clientID: "vscode" })).success, true);
            const launched = session.request("launch", { noDebug: false });
            await session.event((m) => m.event === "initialized", "the initialized event");
            const set = await session.request("setBreakpoints", { source: { path: source }, breakpoints: [{ line }] });
            assert.equal(set.success, true);
            assert.deepEqual(set.body.breakpoints.map((b: { line: number; verified: boolean }) => [b.line, b.verified]), [[line, true]]);
            await session.request("configurationDone", {});
            assert.equal((await launched).success, true);

            // Three stops at the breakpoint, each with its thread, stack and variables.
            const turns: string[] = [];
            for (let turn = 0; turn < 3; turn++) {
                const stopped = await session.event((m) => m.event === "stopped" && m.body.reason === "breakpoint", "a stop at the breakpoint");
                const threadId = stopped.body.threadId;
                assert.ok(stopped.body.hitBreakpointIds.includes(set.body.breakpoints[0].id));
                const threads = await session.request("threads", {});
                // vipDA names a thread by threadId only; VS Code needs the id.
                const main = threads.body.threads.find((thread: { id?: number; threadId?: number }) => thread.id === threadId);
                assert.equal(main?.name, "Main thread");
                const stack = await session.request("stackTrace", { threadId, levels: 5 });
                const [top, caller] = stack.body.stackFrames;
                assert.equal(top.name, "main::report/1");
                assert.equal(top.line, line);
                assert.equal(path.normalize(top.source.path).toLowerCase(), source.toLowerCase());
                assert.equal(caller.name, "main::turns/1");
                const scopes = await session.request("scopes", { frameId: top.id });
                const locals = scopes.body.scopes.find((scope: { name: string }) => scope.name === "locals");
                const variables = await session.request("variables", { variablesReference: locals.variablesReference });
                turns.push(variables.body.variables.find((variable: { name: string }) => variable.name === "Turn")?.value);
                assert.equal((await session.request("continue", { threadId })).success, true);
            }
            assert.deepEqual(turns, ["1", "2", "3"]);
            assert.equal((await session.event((m) => m.event === "exited", "the exited event")).body.exitCode, 0);
            assert.equal((await session.request("disconnect", { terminateDebuggee: true })).success, true);
            assert.deepEqual(await session.close(), { code: 0, signal: null });
            assert.deepEqual(session.errors, []);
            const text = session.output.join("");
            t.diagnostic(`${platform}: ${adapter.command}; ${session.messages.length} messages; text outside frames: ${JSON.stringify(text.slice(0, 60))}… (${text.length} chars)`);
        } finally {
            await session.close();
        }
    }
    fs.rmSync(scratch, { recursive: true, force: true, maxRetries: 10, retryDelay: 100 });
});
