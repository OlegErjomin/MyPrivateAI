import * as assert from "node:assert/strict";
import * as path from "path";
import { test } from "node:test";
import { applyInsertion } from "../edit";
import { buildablePlatforms, debugDirectoryOf, directoryOf, expandVariables, outputFile, parseVipProject, planItem, projectPacks, resolveProjectPath, targetOf, VipProjectError } from "../vipProject";

const PROJECT = [
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
    '<projectData-map auto-formatting="true" debug_directory="deb" description="gigaAgent" final_directory="exe" intermediate_directory="obj" pattern="Console application" rules="Console" version="6">',
    "  <include_directory-list>",
    "    <include_directory>.</include_directory>",
    "    <include_directory>$(ProDir)</include_directory>",
    "    <include_directory>..\\gigaAgent</include_directory>",
    "  </include_directory-list>",
    '  <item-set key="filename">',
    '    <item-map filename="$(ProDir)lib\\vipInit.lib" />',
    '    <item-map filename="gigaChatAgent\\gigaChatAgent.pack" />',
    '    <item-map filename="ProjectIcon.ico" resource_id="application_icon" />',
    "  </item-set>",
    '  <setting-set key="target">',
    '    <setting-map target="Win32">',
    "      <var-list>",
    '        <var-map name="Target.Machine" value="x86" />',
    "      </var-list>",
    "    </setting-map>",
    '    <setting-map hidden="true" target="x64">',
    "      <var-list>",
    '        <var-map name="Target.Machine" value="x64" />',
    '        <var-map name="Target.DirPrefix" value="64" />',
    "      </var-list>",
    "    </setting-map>",
    "  </setting-set>",
    "</projectData-map>",
].join("\r\n");
const PROJECT_FILE = path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "gigaAgent.vipprj");

test("what a project file says", () => {
    const project = parseVipProject(PROJECT);
    assert.equal(project.attributes.rules, "Console");
    assert.equal(project.attributes.final_directory, "exe");
    assert.deepEqual(project.includeDirectories, [".", "$(ProDir)", "..\\gigaAgent"]);
    assert.deepEqual(project.items.map((item) => item.filename), ["$(ProDir)lib\\vipInit.lib", "gigaChatAgent\\gigaChatAgent.pack", "ProjectIcon.ico"]);
    assert.deepEqual(project.targets.map((target) => [target.name, target.hidden, target.settings]), [
        ["Win32", false, { "Target.Machine": "x86" }],
        ["x64", true, { "Target.Machine": "x64", "Target.DirPrefix": "64" }],
    ]);
    assert.equal(project.element.children.length, 3);
    assert.ok(project.element.closeStart > 0);
});

test("a file that is no project is refused", () => {
    assert.throws(() => parseVipProject("<html></html>"), VipProjectError);
    assert.throws(() => parseVipProject(""), VipProjectError);
    assert.throws(() => parseVipProject(""), /expected <projectData-map>/);
});

test("platforms: the target of each platform, the ones the IDE builds", () => {
    const project = parseVipProject(PROJECT);
    assert.equal(targetOf(project, "x64")?.settings["Target.DirPrefix"], "64");
    assert.equal(targetOf(project, "ARM"), undefined);
    assert.deepEqual(buildablePlatforms(project), ["Win32"]);
    assert.deepEqual(buildablePlatforms(parseVipProject('<projectData-map version="6" />')), []);
});

test("the directories a platform builds into carry the target's prefix", () => {
    const project = parseVipProject(PROJECT);
    assert.equal(directoryOf(project, "final", "Win32"), "exe");
    assert.equal(directoryOf(project, "intermediate", "Win32"), "obj");
    assert.equal(directoryOf(project, "debug", "Win32"), "deb");
    assert.equal(directoryOf(project, "final", "x64"), "exe64");
    assert.equal(directoryOf(project, "intermediate", "x64"), "obj64");
    assert.equal(directoryOf(project, "debug", "x64"), "deb64");
    const bare = parseVipProject('<projectData-map version="6" />');
    assert.deepEqual(["final", "intermediate", "debug"].map((kind) => directoryOf(bare, kind as "final", "Win32")), ["exe", "obj", "deb"]);
});

test("the program a build produces is named after the project file", () => {
    const project = parseVipProject(PROJECT);
    assert.equal(outputFile(project, PROJECT_FILE, "x64"), path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "exe64", "gigaAgent.exe"));
    assert.equal(outputFile(project, PROJECT_FILE, "Win32"), path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "exe", "gigaAgent.exe"));
    assert.equal(outputFile(parseVipProject('<projectData-map rules="DLL" version="6" />'), "C:\\x\\thing.vipprj", "Win32"), path.resolve("C:\\x", "exe", "thing.dll"));
});

test("the debug directory of a platform's build", () => {
    const project = parseVipProject(PROJECT);
    assert.equal(debugDirectoryOf(project, PROJECT_FILE, "Win32"), path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "deb"));
    assert.equal(debugDirectoryOf(project, PROJECT_FILE, "x64"), path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "deb64"));
});

test("variables, the project's own packs, the path of a listed file", () => {
    assert.equal(expandVariables("$(ProDir)pfc\\core.pack", { ProDir: "C:\\VIP\\" }), "C:\\VIP\\pfc\\core.pack");
    assert.equal(expandVariables("$(Unknown) and $(ProDir)", { ProDir: "x" }), "$(Unknown) and x");
    assert.deepEqual(projectPacks(parseVipProject(PROJECT)), ["gigaChatAgent\\gigaChatAgent.pack"]);
    assert.equal(resolveProjectPath(PROJECT_FILE, "gigaChatAgent\\gigaChatAgent.pack"), path.resolve("C:\\work", "GigaChat-App", "gigaAgent", "gigaChatAgent", "gigaChatAgent.pack"));
    assert.equal(resolveProjectPath(PROJECT_FILE, "$(ProDir)pfc\\core.pack", "C:\\VIP\\"), path.resolve("C:\\VIP", "pfc", "core.pack"));
});

test("a file goes after the last item, indented like the items", () => {
    const project = parseVipProject(PROJECT);
    const insertion = planItem(project, "utils\\utils.pack");
    const lines = applyInsertion(PROJECT, insertion).split("\r\n");
    assert.deepEqual(lines.slice(9, 13), [
        '    <item-map filename="gigaChatAgent\\gigaChatAgent.pack" />',
        '    <item-map filename="ProjectIcon.ico" resource_id="application_icon" />',
        '    <item-map filename="utils\\utils.pack" />',
        "  </item-set>",
    ]);
    // The file is otherwise byte for byte the same.
    assert.equal(applyInsertion(PROJECT, insertion).replace(insertion.text, ""), PROJECT);
    assert.equal(planItem(project, "a&b\"c.pack").text, '\r\n    <item-map filename="a&amp;b&quot;c.pack" />');
});

test("an empty list gets its first item", () => {
    const withEndTag = '<projectData-map version="6">\r\n  <item-set key="filename">\r\n  </item-set>\r\n</projectData-map>';
    assert.equal(applyInsertion(withEndTag, planItem(parseVipProject(withEndTag), "b.pack")), '<projectData-map version="6">\r\n  <item-set key="filename">\r\n    <item-map filename="b.pack" />\r\n  </item-set>\r\n</projectData-map>');
    const selfClosed = '<projectData-map version="6">\n  <item-set key="filename" />\n</projectData-map>';
    assert.equal(applyInsertion(selfClosed, planItem(parseVipProject(selfClosed), "b.pack")), '<projectData-map version="6">\n  <item-set key="filename">\n    <item-map filename="b.pack" />\n  </item-set>\n</projectData-map>');
    assert.throws(() => planItem(parseVipProject('<projectData-map version="6" />'), "b.pack"), VipProjectError);
});
