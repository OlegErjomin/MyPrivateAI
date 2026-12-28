import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { after, before, test } from "node:test";
import { runPlatform } from "../platform";
import { parseVipProject } from "../vipProject";

const PROJECT = [
    '<projectData-map debug_directory="deb" final_directory="exe" intermediate_directory="obj" rules="Console" version="6">',
    '  <setting-set key="target">',
    '    <setting-map target="Win32"><var-list /></setting-map>',
    '    <setting-map target="x64"><var-list><var-map name="Target.DirPrefix" value="64" /></var-list></setting-map>',
    "  </setting-set>",
    "</projectData-map>",
].join("\n");

let folder = "";

before(() => {
    folder = fs.mkdtempSync(path.join(os.tmpdir(), "vip-platform-test-"));
});

after(() => {
    fs.rmSync(folder, { recursive: true, force: true });
});

test("the platform to run and debug: the setting, else the build setting, else the program that is there", () => {
    const project = parseVipProject(PROJECT);
    const projectFile = path.join(folder, "app.vipprj");
    // Neither program is built yet: the first buildable platform.
    assert.equal(runPlatform(project, projectFile, "auto", "all"), "Win32");
    // The build setting names a platform the project builds.
    assert.equal(runPlatform(project, projectFile, "auto", "x64"), "x64");
    // The run setting names one outright.
    assert.equal(runPlatform(project, projectFile, "Win32", "x64"), "Win32");
    // Only the x64 program is there.
    fs.mkdirSync(path.join(folder, "exe64"), { recursive: true });
    fs.writeFileSync(path.join(folder, "exe64", "app.exe"), "");
    assert.equal(runPlatform(project, projectFile, "auto", "all"), "x64");
    // With both there, Win32 comes first.
    fs.mkdirSync(path.join(folder, "exe"), { recursive: true });
    fs.writeFileSync(path.join(folder, "exe", "app.exe"), "");
    assert.equal(runPlatform(project, projectFile, "auto", "all"), "Win32");
});
