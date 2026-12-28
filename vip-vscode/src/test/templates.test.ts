import { spawnSync } from "child_process";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import * as assert from "node:assert/strict";
import { test } from "node:test";
import { applyInsertion } from "../edit";
import { addInclude, newPackText, newPackageHeaderText } from "../packFiles";
import { CLASS_KINDS, classText, implementationText, interfaceText, isClassName, planClass, projectPath } from "../templates";
import { noRepo, repoFolder } from "./fixtures";
import { findInstallation } from "../toolchain";
import { outputFile, parseVipProject, planItem } from "../vipProject";

test("a class name is a lowercase identifier that is not a keyword", () => {
    assert.ok(isClassName("myClass"));
    assert.ok(isClassName("a1_b"));
    for (const name of ["Class", "class", "predicates", "end", "a-b", "_a", "1a", "", "a b", "monitor", "goal"]) {
        assert.equal(isClassName(name), false, name);
    }
    // The kinds on offer all plan.
    for (const { classKind } of CLASS_KINDS) {
        assert.ok(planClass("demo", classKind, "pkg").files.length >= 1);
    }
    assert.equal(projectPath("", "a", "", "b"), "a\\b");
});

test("a class with interface: three files, the constructor in the class, its clause in the implementation", () => {
    const plan = planClass("demo", "interface", "pkg\\demo");
    assert.deepEqual(plan.files.map((file) => file.file), ["pkg\\demo\\demo.i", "pkg\\demo\\demo.cl", "pkg\\demo\\demo.pro"]);
    assert.deepEqual(plan.headerIncludes, [
        { kind: "interface", file: "pkg\\demo\\demo.i" },
        { kind: "class", file: "pkg\\demo\\demo.cl" },
    ]);
    assert.deepEqual(plan.packIncludes, ["pkg\\demo\\demo.pro"]);
    assert.equal(interfaceText("demo"), "interface demo\r\n    open core\r\n\r\nend interface demo\r\n");
    assert.equal(classText("demo", "demo", true), "class demo : demo\r\n    open core\r\n\r\nconstructors\r\n    new : ().\r\n\r\nend class demo\r\n");
    assert.equal(implementationText("demo", true), "implement demo\r\n    open core\r\n\r\nclauses\r\n    new() :-\r\n        succeed.\r\n\r\nend implement demo\r\n");
});

test("the other kinds: no constructor where the class makes no objects, no implementation for an interface alone", () => {
    const staticPlan = planClass("demo", "interface-static", "");
    assert.deepEqual(staticPlan.files.map((file) => file.file), ["demo.i", "demo.cl", "demo.pro"]);
    assert.ok(!staticPlan.files[1].content.includes("constructors"));
    assert.ok(!staticPlan.files[2].content.includes("new()"));
    assert.match(staticPlan.files[2].content, /^clauses\r\nend implement demo/m);

    const plain = planClass("tools", "plain", "lib");
    assert.deepEqual(plain.files.map((file) => file.file), ["lib\\tools.cl", "lib\\tools.pro"]);
    assert.match(plain.files[0].content, /^class tools\r\n/);
    assert.ok(!plain.files[0].content.includes("constructors"));
    assert.deepEqual(plain.headerIncludes.map((include) => include.kind), ["class"]);

    const alone = planClass("shape", "interface-only", "");
    assert.deepEqual(alone.files.map((file) => file.file), ["shape.i"]);
    assert.deepEqual(alone.headerIncludes.map((include) => include.file), ["shape.i"]);
    assert.deepEqual(alone.packIncludes, []);
});

/** Copies a project: its sources, not what a build produced. */
function copySources(from: string, to: string): void {
    fs.mkdirSync(to, { recursive: true });
    for (const entry of fs.readdirSync(from, { withFileTypes: true })) {
        if (/^(exe64?|obj64?|deb64?|\.vs|backup)$/i.test(entry.name)) {
            continue;
        }
        const source = path.join(from, entry.name);
        const target = path.join(to, entry.name);
        if (entry.isDirectory()) {
            copySources(source, target);
        } else {
            fs.copyFileSync(source, target);
        }
    }
}

test("classes the wizard makes build with the real vipBuilder", { skip: (!process.env.VIP_BUILD_TEST && "set VIP_BUILD_TEST=1: it builds a copy of mcpServer, half a minute") || noRepo, timeout: 600000 }, () => {
    const repo = repoFolder() as string;
    const source = path.join(repo, "GigaChat-App", "mcpServer");
    const installation = findInstallation("", [repo, source]);
    assert.ok(installation, "Visual Prolog was not found");
    const scratch = fs.mkdtempSync(path.join(os.tmpdir(), "vip-vscode-build-"));
    try {
        copySources(source, scratch);
        const projectFile = path.join(scratch, "mcpServer.vipprj");
        const write = (relative: string, content: string): void => {
            fs.mkdirSync(path.dirname(path.join(scratch, relative)), { recursive: true });
            fs.writeFileSync(path.join(scratch, relative), content);
        };

        // A class in a package of its own, listed in the project.
        const own = planClass("demoWidget", "interface", "demoWidget");
        own.files.forEach((file) => write(file.file, file.content));
        const ofKind = (kind: string): string[] => own.headerIncludes.filter((include) => include.kind === kind).map((include) => include.file);
        write("demoWidget\\demoWidget.ph", newPackageHeaderText("demoWidget\\demoWidget.pack", ofKind("class"), ofKind("interface"), ["pfc\\core.ph"]));
        write("demoWidget\\demoWidget.pack", newPackText("demoWidget\\demoWidget.ph", own.packIncludes, ["pfc\\core.ph"]));
        const project = parseVipProject(fs.readFileSync(projectFile, "utf8"));
        write("mcpServer.vipprj", applyInsertion(project.text, planItem(project, "demoWidget\\demoWidget.pack")));

        // The other kinds inside the package that exists.
        let header = fs.readFileSync(path.join(scratch, "main.ph"), "utf8");
        let pack = fs.readFileSync(path.join(scratch, "main.pack"), "utf8");
        for (const [name, classKind] of [["demoStatic", "interface-static"], ["demoTools", "plain"], ["demoShape", "interface-only"]] as const) {
            const plan = planClass(name, classKind, "");
            plan.files.forEach((file) => write(file.file, file.content));
            plan.headerIncludes.forEach((include) => {
                header = addInclude(header, include.kind, include.file);
            });
            plan.packIncludes.forEach((file) => {
                pack = addInclude(pack, "implementation", file);
            });
        }
        write("main.ph", header);
        write("main.pack", pack);

        const platform = installation.hasX64 ? "x64" : "Win32";
        const build = spawnSync(installation.builder, ["/build", projectFile, "/platform", platform], { cwd: scratch, encoding: "utf8", timeout: 480000 });
        const output = `${build.stdout ?? ""}${build.stderr ?? ""}`;
        assert.equal(build.status, 0, output);
        assert.match(output, /Project has been built\./);
        assert.ok(fs.existsSync(outputFile(parseVipProject(fs.readFileSync(projectFile, "utf8")), projectFile, platform)));
    } finally {
        fs.rmSync(scratch, { recursive: true, force: true });
    }
});
