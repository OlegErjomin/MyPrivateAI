"use strict";

const assert = require("node:assert/strict");
const { spawnSync } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { test } = require("node:test");
const { askTemplate, parseArgs, projectOf } = require("../bin/create-vip.js");
const { extras, gitignore, nextSteps, readme } = require("../lib/extras");
const { findInstallation } = require("../lib/installation");
const { codeName, expand, parseRegistry, projectAround, resolvePattern, scaffold, valuesOf, withCopyright } = require("../lib/templates");

const ROOT = path.resolve(__dirname, "..", "..");
const BIN = path.join(__dirname, "..", "bin", "create-vip.js");

/** Lines of `_order.dba` as the installation has them, one with a Prolog string's escaped backslash. */
const REGISTRY = [
    String.raw`pattern("GUI application","GUI\\MDI","GUI application multiple document interface (MDI)").`,
    String.raw`pattern("Console application","Console application","Console application").`,
    String.raw`pattern("DLL","DLL","DLL").`,
    String.raw`pattern("Windows Service","windowsService","Windows Service").`,
    String.raw`pattern("Test Suite","TestSuite","Test Suite").`,
].join("\r\n");

/** A folder of one's own, removed when the test is over; the builder may hold on to it a moment. */
function scratch(t) {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), "create-vip-"));
    t.after(async () => {
        for (let attempt = 0; ; attempt++) {
            try {
                fs.rmSync(root, { recursive: true, force: true });
                return;
            } catch (error) {
                if (attempt >= 10) {
                    throw error;
                }
                await new Promise((resolve) => setTimeout(resolve, 500));
            }
        }
    });
    return root;
}

/** A template folder like the IDE's: a project file, a class in a folder named by `~c`, an icon, and a variable nobody knows. */
function writeTemplate(folder) {
    fs.mkdirSync(path.join(folder, "$$(project.name~c)"), { recursive: true });
    fs.writeFileSync(path.join(folder, "$$(Project.name).vipprj"), '\uFEFF<?xml version="1.0"?>\n<project name="$$(Project.name)" description="$$(Project.description)" pattern="$$(Project.pattern)" />\n');
    fs.writeFileSync(path.join(folder, "$$(project.name~c)", "$$(project.name~c).cl"), "\uFEFFclass $$(project.name~c)\r\n    % $$(Project.nowhere)\r\nend class $$(project.name~c)\r\n");
    fs.writeFileSync(path.join(folder, "$$(project.name).ico"), Buffer.from([0, 1, 0, 2, 0]));
}

test("the registry: a pattern's name, folder and description; a Prolog string's escapes", () => {
    const registry = parseRegistry(REGISTRY);
    assert.deepEqual(registry.map((pattern) => [pattern.name, pattern.folder]), [
        ["GUI application", "GUI\\MDI"],
        ["Console application", "Console application"],
        ["DLL", "DLL"],
        ["Windows Service", "windowsService"],
        ["Test Suite", "TestSuite"],
    ]);
    assert.equal(registry[0].description, "GUI application multiple document interface (MDI)");
});

test("a template is asked for by its short name, its name or its folder, in any case", () => {
    const registry = parseRegistry(REGISTRY);
    const name = (wanted) => resolvePattern(registry, wanted)?.name;
    assert.equal(name("console"), "Console application");
    assert.equal(name("dll"), "DLL");
    assert.equal(name("service"), "Windows Service");
    assert.equal(name("Windows service"), "Windows Service");
    assert.equal(name("windows_service"), "Windows Service");
    assert.equal(name("ConsoleApplication"), "Console application");
    assert.equal(name("TestSuite"), "Test Suite");
    assert.equal(name("gui"), undefined);
});

test("the name as an identifier", () => {
    assert.equal(codeName("myTool_2"), "myTool_2");
    assert.equal(codeName("demo-service"), "demoservice");
    assert.equal(codeName("My Service"), "MyService");
    assert.equal(codeName("a.b"), "ab");
});

test("the variables of a template, named in any case; escaped in XML; one that is not known stays", () => {
    const project = { pattern: { name: "DLL" }, name: "A&B Tool", description: "an <example> & more", author: "Oleg", company: 'PDC "A/S"', copyright: "(c) Oleg" };
    const text = "$$(Project.name) $$(project.name~c) $$( Project.description ) $$(Project.author) $$(Project.company) $$(Project.copyright) $$(Project.pattern) $$(Project.nowhere)";
    const unknown = new Set();
    assert.equal(expand(text, valuesOf(project), unknown), 'A&B Tool ABTool an <example> & more Oleg PDC "A/S" (c) Oleg DLL $$(Project.nowhere)');
    assert.deepEqual([...unknown], ["$$(Project.nowhere)"]);
    assert.equal(expand('<v a="$$(Project.name)" b="$$(Project.description)" c="$$(Project.company)"/>', valuesOf(project, true)), '<v a="A&amp;B Tool" b="an &lt;example&gt; &amp; more" c="PDC &quot;A/S&quot;"/>');
});

test("the copyright as the first line, after the byte order mark, in the file's own line endings", () => {
    assert.equal(withCopyright("\uFEFFclass main\r\n\r\nend class main\r\n", "Copyright (c) 2026 Me"), "\uFEFF% Copyright (c) 2026 Me\r\n\r\nclass main\r\n\r\nend class main\r\n");
    assert.equal(withCopyright("implement main\n", "(c) Me"), "% (c) Me\n\nimplement main\n");
    assert.equal(withCopyright("% Already\nmore\n", "(c) Me"), "% Already\nmore\n");
    assert.equal(withCopyright("implement main\n", ""), "implement main\n");
});

test("a project from a template folder: paths and text expanded, a binary file copied, a folder that is not empty refused", (t) => {
    const root = scratch(t);
    writeTemplate(path.join(root, "template"));
    const pattern = { name: "Windows Service", folder: "windowsService" };
    const project = { templateFolder: path.join(root, "template"), pattern, name: "demo-service", description: "Demo", author: "Oleg", company: "", copyright: "Copyright (c) 2026 Oleg" };
    const target = path.join(root, "demo-service");
    const { files, unknown } = scaffold({ ...project, target });
    assert.deepEqual(files.sort(), ["demo-service.ico", "demo-service.vipprj", path.join("demoservice", "demoservice.cl")]);
    assert.deepEqual(unknown, ["$$(Project.nowhere)"]);
    // The project file: escaped, its byte order mark and line endings as they were.
    assert.equal(fs.readFileSync(path.join(target, "demo-service.vipprj"), "utf8"), '\uFEFF<?xml version="1.0"?>\n<project name="demo-service" description="Demo" pattern="Windows Service" />\n');
    // The class: its folder and file by `~c`, the copyright first, the unknown variable left.
    assert.equal(fs.readFileSync(path.join(target, "demoservice", "demoservice.cl"), "utf8"), "\uFEFF% Copyright (c) 2026 Oleg\r\n\r\nclass demoservice\r\n    % $$(Project.nowhere)\r\nend class demoservice\r\n");
    assert.deepEqual([...fs.readFileSync(path.join(target, "demo-service.ico"))], [0, 1, 0, 2, 0]);
    // What it made is a project now: not written over, forced or not.
    assert.throws(() => scaffold({ ...project, target }), /is the folder of the Visual Prolog project/);
    // A folder with something in it that is no project: refused unless forced; what is there stays.
    const used = path.join(root, "used");
    fs.mkdirSync(used);
    fs.writeFileSync(path.join(used, "notes.txt"), "keep");
    assert.throws(() => scaffold({ ...project, target: used }), /not empty/);
    scaffold({ ...project, target: used, force: true });
    assert.equal(fs.readFileSync(path.join(used, "notes.txt"), "utf8"), "keep");
    assert.ok(fs.existsSync(path.join(used, "demo-service.vipprj")));
    const empty = path.join(root, "empty");
    fs.mkdirSync(empty);
    scaffold({ ...project, target: empty });
    assert.ok(fs.existsSync(path.join(empty, "demo-service.vipprj")));
});

test("a project is not made in the folder of one, nor below it; --force does not change that", (t) => {
    const root = scratch(t);
    writeTemplate(path.join(root, "template"));
    const values = { templateFolder: path.join(root, "template"), pattern: { name: "DLL", folder: "DLL" }, name: "new-one", description: "", author: "", company: "", copyright: "" };
    // An existing project, with folders of its own below it.
    const outer = path.join(root, "outer");
    fs.mkdirSync(path.join(outer, "sub", "deeper"), { recursive: true });
    fs.writeFileSync(path.join(outer, "Outer.VIPPRJ"), "");
    assert.equal(projectAround(path.join(outer, "sub", "deeper", "x")), path.join(outer, "Outer.VIPPRJ"));
    assert.equal(projectAround(root), undefined);
    // Below it, directly or deep down: refused, and nothing is written.
    for (const target of [path.join(outer, "new-one"), path.join(outer, "sub", "deeper", "new-one")]) {
        assert.throws(() => scaffold({ ...values, target }), /would be inside the folder of the Visual Prolog project .*Outer\.VIPPRJ'/);
        assert.throws(() => scaffold({ ...values, target, force: true }), /inside the folder of the Visual Prolog project/);
        assert.ok(!fs.existsSync(target));
    }
    // A folder that is a project itself: refused, forced or not.
    const existing = path.join(root, "existing");
    fs.mkdirSync(existing);
    fs.writeFileSync(path.join(existing, "Existing.vipprj"), "");
    assert.throws(() => scaffold({ ...values, target: existing, force: true }), /is the folder of the Visual Prolog project .*Existing\.vipprj' already/);
    assert.ok(!fs.existsSync(path.join(existing, "new-one.vipprj")));
    // Beside it: made.
    scaffold({ ...values, target: path.join(root, "elsewhere", "new-one") });
    assert.ok(fs.existsSync(path.join(root, "elsewhere", "new-one", "new-one.vipprj")));
});

test("beside the template: a README with the build and what to run, a .gitignore of the builder's folders", () => {
    const installation = { directory: path.join("C:", "VIP"), builder: path.join("C:", "VIP", "bin64", "vipBuilder.exe") };
    assert.match(gitignore(), /exe\/\r?\nexe64\//);
    assert.match(gitignore(), /Lib\/\r?\nLib64\//);
    const service = { pattern: { name: "Windows Service" }, name: "my-service", code: "myservice", description: "A service", installation };
    const text = readme(service);
    assert.match(text, /# my-service\r?\n\r?\nA service\r?\n/);
    assert.ok(text.includes(`${path.join("C:", "VIP", "bin64", "vipBuilder.exe")} my-service.vipprj /build`));
    assert.match(text, /`myservice\\myservice\.cl`/);
    assert.match(text, /my-service\.exe -install/);
    assert.deepEqual(nextSteps({ ...service, target: path.join("C:", "work", "my-service") }), [`cd ${path.join("C:", "work", "my-service")}`, `${path.join("C:", "VIP", "bin64", "vipBuilder.exe")} my-service.vipprj /build`, "exe64\\my-service.exe -install      :: as Administrator; -uninstall removes the service"]);
    assert.match(readme({ pattern: { name: "DLL" }, name: "my-dll", code: "mydll", description: "", installation }), /Lib64\\my-dll\.lib/);
    // A template that is not one of the offered: no section about running it, and vipBuilder when no installation is named.
    assert.ok(!readme({ pattern: { name: "Test Suite" }, name: "suite", code: "suite", description: "", installation }).includes("## Run"));
    assert.ok(readme({ pattern: { name: "Test Suite" }, name: "suite", code: "suite", description: "", installation: undefined }).includes("\nvipBuilder suite.vipprj /build\n"));
});

test("the options: a name, a template, values, flags; what is wrong is said", () => {
    assert.deepEqual(parseArgs(["demo", "--template", "dll", "--dir", "C:\\x", "--force"]), { force: true, template: "dll", dir: "C:\\x", name: "demo" });
    assert.deepEqual(parseArgs(["demo", "-t", "dll", "--author=Oleg", "--company=", "-f"]), { force: true, template: "dll", author: "Oleg", company: "", name: "demo" });
    assert.throws(() => parseArgs(["--template"]), /'--template' wants a value/);
    assert.throws(() => parseArgs(["a", "b"]), /one name, not 2/);
    assert.throws(() => parseArgs(["--nope"]), /unknown option '--nope'/);
    // A bare `--`, which npx hands over in some of its forms, is passed over.
    assert.deepEqual(parseArgs(["--", "--help"]), { help: true, name: undefined });
    assert.deepEqual(parseArgs(["demo", "--template", "dll", "--"]), { template: "dll", name: "demo" });
});

test("the template is asked for: a number, a short name, a registered one; empty is the first", async (t) => {
    t.mock.method(console, "log", () => undefined);
    const registry = parseRegistry(REGISTRY);
    const answering = (...lines) => {
        const queue = lines;
        return async () => queue.shift();
    };
    assert.equal((await askTemplate(answering(""), registry)).name, "Console application");
    assert.equal((await askTemplate(answering("3"), registry)).name, "Windows Service");
    assert.equal((await askTemplate(answering("nope", "dll"), registry)).name, "DLL");
    assert.equal((await askTemplate(answering("Test Suite"), registry)).name, "Test Suite");
});

test("the project of the options: its name and values; what cannot be; what is asked for", async (t) => {
    t.mock.method(console, "log", () => undefined);
    const registry = parseRegistry(REGISTRY);
    const project = await projectOf({ name: "Demo Tool", template: "service", dir: os.tmpdir(), author: "Oleg", company: "BestProlog" }, registry);
    assert.deepEqual([project.name, project.code, project.pattern.name, project.target, project.description, project.company, project.copyright], ["Demo Tool", "DemoTool", "Windows Service", path.join(os.tmpdir(), "Demo Tool"), "Demo Tool", "BestProlog", `Copyright (c) ${new Date().getFullYear()} BestProlog`]);
    await assert.rejects(projectOf({ template: "dll" }, registry), /a project name is wanted/);
    await assert.rejects(projectOf({ name: "123", template: "dll" }, registry), /'123' cannot name a class/);
    await assert.rejects(projectOf({ name: "a:b", template: "dll" }, registry), /'a:b' cannot name a folder/);
    await assert.rejects(projectOf({ name: "demo", template: "nope" }, registry), /no template is named 'nope'/);
    const asked = await projectOf({}, registry, async (question) => (question.startsWith("Project name") ? "asked" : "2"));
    assert.deepEqual([asked.name, asked.pattern.name], ["asked", "DLL"]);
});

// --- on the installation's templates -------------------------------------------------------------

const repoFolder = () => (fs.existsSync(path.join(ROOT, "GigaChat-App", "gigaAgent", "gigaAgent.vipprj")) ? ROOT : undefined);
const installation = repoFolder() ? findInstallation("", [repoFolder()]) : undefined;
const noVip = installation ? false : "Visual Prolog was not found";

const registryOf = () => parseRegistry(fs.readFileSync(path.join(installation.templates, "_order.dba"), "utf8"));

/** The three kinds, scaffolded into `root` under the names `prefix-console`, `prefix-dll` and `prefix-service`. */
function scaffoldThree(root) {
    const made = {};
    for (const [short, name] of [["console", "prefix-console"], ["dll", "prefix-dll"], ["service", "prefix-service"]]) {
        const pattern = resolvePattern(registryOf(), short);
        const target = path.join(root, name);
        made[short] = { name, target, ...scaffold({ templateFolder: path.join(installation.templates, pattern.folder), pattern, name, description: `A ${short}`, author: "Oleg Erjomin", company: "", copyright: "Copyright (c) 2026 BestProlog", target }) };
    }
    return made;
}

test("from the installation's templates: the console application, the DLL and the Windows service", { skip: noVip }, (t) => {
    const root = scratch(t);
    const registry = registryOf();
    assert.ok(registry.length >= 9, "the registry of the installation");
    const made = scaffoldThree(root);
    assert.deepEqual(made.console.files.sort(), ["ProjectIcon.ico", "main.cl", "main.manifest", "main.pack", "main.ph", "main.pro", "main.version", "prefix-console.vipprj"]);
    assert.deepEqual(made.dll.files.sort(), ["export.cl", "export.pro", "main.cl", "main.manifest", "main.pack", "main.ph", "main.pro", "main.version", "prefix-dll.vipprj"]);
    // The service names its class, its folder and its files by `~c`: the dash is gone.
    assert.deepEqual(made.service.files.sort(), ["main.cl", "main.manifest", "main.pack", "main.ph", "main.pro", "prefix-service.ico", "prefix-service.version", "prefix-service.vipprj", path.join("prefixservice", "prefixservice.cl"), path.join("prefixservice", "prefixservice.pack"), path.join("prefixservice", "prefixservice.ph"), path.join("prefixservice", "prefixservice.pro")]);
    for (const { target, files, unknown } of Object.values(made)) {
        assert.deepEqual(unknown, []);
        for (const file of files) {
            assert.ok(!file.includes("$$"), file);
            const data = fs.readFileSync(path.join(target, file));
            if (!file.endsWith(".ico")) {
                assert.ok(!data.includes(0) && !data.toString("utf8").includes("$$("), file);
            }
        }
    }
    // What the project files say of the projects.
    const read = (short, file) => fs.readFileSync(path.join(made[short].target, file), "utf8");
    assert.match(read("console", "prefix-console.vipprj"), /description="A console" [^>]*pattern="Console application" rules="Console"/);
    assert.match(read("dll", "prefix-dll.vipprj"), /description="A dll" [^>]*library_directory="Lib" [^>]*pattern="DLL" rules="DLL"/);
    assert.match(read("service", "prefix-service.vipprj"), /description="A service" [^>]*pattern="Windows Service"/);
    assert.match(read("service", "prefix-service.vipprj"), /filename="prefixservice\\prefixservice\.pack"/);
    assert.equal(read("service", "prefix-service.version").trim(), '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\r\n<versionData-map author="Oleg Erjomin" company="" copyright="Copyright (c) 2026 BestProlog" version="2" />');
    // The copyright is the first line of a source file; the byte order mark comes first, where the template has one.
    assert.ok(read("service", path.join("prefixservice", "prefixservice.cl")).startsWith("\uFEFF% Copyright (c) 2026 BestProlog\r\n\r\nclass prefixservice : serviceImplementation"));
    assert.ok(read("dll", "export.pro").startsWith("% Copyright (c) 2026 BestProlog\r\n\r\n#export export"));
    assert.ok(read("service", path.join("prefixservice", "prefixservice.pro")).includes("implement prefixservice"));
});

test("the command: --help, --list, a project, and what is refused", { skip: noVip }, (t) => {
    const root = scratch(t);
    const run = (args) => spawnSync(process.execPath, [BIN, ...args], { encoding: "utf8", env: { ...process.env, VIP_DIR: installation.directory }, windowsHide: true });
    const help = run(["--help"]);
    assert.equal(help.status, 0, help.stderr);
    assert.match(help.stdout, /Usage: npx create-vip <name>/);
    const list = run(["--list"]);
    assert.equal(list.status, 0, list.stderr);
    assert.match(list.stdout, /Windows Service\s+\(service\)/);
    assert.equal(run(["--nope"]).status, 2);
    // The separator that npx hands over in some of its forms changes nothing.
    const through = run(["--", "--help"]);
    assert.equal(through.status, 0, through.stderr);
    assert.match(through.stdout, /Usage: npx create-vip <name>/);
    const created = run(["cli-console", "--template", "console", "--dir", root, "--copyright", "Copyright (c) 2026 Test"]);
    assert.equal(created.status, 0, created.stderr);
    assert.match(created.stdout, /Next:\r?\n  cd .+cli-console\r?\n  .+vipBuilder\.exe cli-console\.vipprj \/build/);
    assert.ok(fs.existsSync(path.join(root, "cli-console", "cli-console.vipprj")));
    assert.ok(fs.existsSync(path.join(root, "cli-console", "README.md")));
    // The same folder again is refused: it is a project now, forced or not.
    for (const extra of [[], ["-f"]]) {
        const again = run(["cli-console", "-t", "console", "-d", root, ...extra]);
        assert.equal(again.status, 1);
        assert.match(again.stderr, /is the folder of the Visual Prolog project/);
    }
    // A folder with something in it that is no project: refused, and written into when forced; what is there stays.
    const used = path.join(root, "used");
    fs.mkdirSync(used);
    fs.writeFileSync(path.join(used, "notes.txt"), "keep");
    const occupied = run(["used", "-t", "console", "-d", root]);
    assert.equal(occupied.status, 1);
    assert.match(occupied.stderr, /not empty/);
    const forced = run(["used", "-t", "console", "-d", root, "-f"]);
    assert.equal(forced.status, 0, forced.stderr);
    assert.ok(fs.existsSync(path.join(used, "used.vipprj")));
    assert.equal(fs.readFileSync(path.join(used, "notes.txt"), "utf8"), "keep");
    // No template named and no terminal to ask on: the console application, and it says so.
    const plain = run(["cli-plain", "--dir", root]);
    assert.equal(plain.status, 0, plain.stderr);
    assert.match(plain.stdout, /console application/);
    // A name that cannot name a class.
    const refused = run(["123", "-t", "dll", "-d", root]);
    assert.equal(refused.status, 1);
    assert.match(refused.stderr, /cannot name a class/);
    // In the folder of a project, or below it: refused, and nothing is made.
    const outer = path.join(root, "outer");
    fs.mkdirSync(path.join(outer, "sub"), { recursive: true });
    fs.writeFileSync(path.join(outer, "Outer.vipprj"), "");
    for (const dir of [outer, path.join(outer, "sub")]) {
        const nested = run(["inner", "-t", "console", "-d", dir]);
        assert.equal(nested.status, 1);
        assert.match(nested.stderr, /inside the folder of the Visual Prolog project .*Outer\.vipprj'/);
        assert.ok(!fs.existsSync(path.join(dir, "inner")));
    }
    // The templates folder of the installation, named: the same.
    const own = run(["cli-service", "-t", "service", "-d", root, "--templates", installation.templates, "--author", "A", "--company", "B"]);
    assert.equal(own.status, 0, own.stderr);
    assert.ok(fs.existsSync(path.join(root, "cli-service", "cliservice", "cliservice.cl")));
});

/** The command with stdin declared a terminal and the answers on it, all at once as a paste brings them. */
function interactive(answers, args) {
    const harness = [
        "process.stdin.isTTY = true;",
        "const path = require('node:path');",
        "const bin = path.join(process.argv[1], 'bin', 'create-vip.js');",
        "process.argv = [process.execPath, bin, ...process.argv.slice(2)];",
        "require(bin).main().then((code) => process.exit(code), (error) => { console.error(error.message); process.exit(1); });",
    ].join("\n");
    return spawnSync(process.execPath, ["-e", harness, "--", path.join(__dirname, ".."), ...args], { input: answers, encoding: "utf8", env: { ...process.env, VIP_DIR: installation.directory }, windowsHide: true });
}

test("the prompts, with the answers on the terminal at once: each waits its turn; input that ends is said", { skip: noVip }, (t) => {
    const root = scratch(t);
    const pasted = interactive("Pasted Tool\nnope\n3\n", ["--dir", root]);
    assert.equal(pasted.status, 0, pasted.stdout + pasted.stderr);
    assert.match(pasted.stdout, /'nope' is not one of them/);
    assert.match(pasted.stdout, /Pasted Tool — Windows Service/);
    assert.ok(fs.existsSync(path.join(root, "Pasted Tool", "PastedTool", "PastedTool.cl")));
    // The input ends before the template is named.
    const cut = interactive("Cut\n", ["--dir", root]);
    assert.equal(cut.status, 1);
    assert.match(cut.stderr, /the input ended before the answer/);
    assert.ok(!fs.existsSync(path.join(root, "Cut")));
});

test("each of the three builds with the installation's vipBuilder, Win32 and x64", { skip: process.env.VIP_BUILD_TEST ? noVip : "set VIP_BUILD_TEST=1: it builds three projects, a minute or two", timeout: 600000 }, (t) => {
    const root = scratch(t);
    scaffoldThree(root);
    const outputs = {
        "prefix-console": ["exe/prefix-console.exe", "exe64/prefix-console.exe"],
        "prefix-dll": ["exe/prefix-dll.dll", "exe64/prefix-dll.dll", "Lib/prefix-dll.lib", "Lib64/prefix-dll.lib"],
        "prefix-service": ["exe/prefix-service.exe", "exe64/prefix-service.exe"],
    };
    for (const [name, files] of Object.entries(outputs)) {
        const run = spawnSync(installation.builder, [name + ".vipprj", "/build"], { cwd: path.join(root, name), encoding: "utf8", windowsHide: true });
        assert.equal(run.status, 0, `${name}: ${run.stdout}${run.stderr}`);
        for (const file of files) {
            assert.ok(fs.existsSync(path.join(root, name, file)), `${name}: ${file}`);
        }
    }
});

test("extras are written", (t) => {
    const root = scratch(t);
    const target = path.join(root, "x");
    fs.mkdirSync(target);
    assert.deepEqual(extras({ pattern: { name: "DLL" }, name: "x", code: "x", description: "x", target, installation: undefined }), ["README.md", ".gitignore"]);
    assert.ok(fs.existsSync(path.join(target, ".gitignore")));
});
