import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { after, before, test } from "node:test";
import * as assert from "node:assert/strict";
import { builderVersion, findInstallation, formatBuilderVersion, installationAt, packageVersion, trueCasePath } from "../toolchain";

const touch = (file: string, content = ""): void => {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, content);
};
const NPM = ["node_modules", "@pdc_vip", "visual-prolog"];
let root = "";

before(() => {
    root = fs.mkdtempSync(path.join(os.tmpdir(), "vip-vscode-test-"));
    // A plain installation with both tool sets and its help file.
    touch(path.join(root, "plain", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "plain", "bin64", "Vip.exe"));
    touch(path.join(root, "plain", "appData", "doc", "vip.chm"));
    // An installation with 32-bit tools only.
    touch(path.join(root, "old", "bin", "vipBuilder.exe"));
    // The npm package in the tree of a workspace, and one nested in a branch.
    touch(path.join(root, "tree", ...NPM, "bin64", "vipBuilder.exe"));
    touch(path.join(root, "tree", ...NPM, "package.json"), JSON.stringify({ name: "@pdc_vip/visual-prolog", version: "9.9.9" }));
    touch(path.join(root, "nest", "x", "y", ...NPM, "bin64", "vipBuilder.exe"));
    touch(path.join(root, "MixedCase.pro"));
});

after(() => {
    fs.rmSync(root, { recursive: true, force: true });
});

test("the installation a folder holds", () => {
    const plain = installationAt(path.join(root, "plain"));
    assert.equal(plain?.builder, path.join(root, "plain", "bin64", "vipBuilder.exe"));
    assert.equal(plain?.ide, path.join(root, "plain", "bin64", "Vip.exe"));
    assert.equal(plain?.help, path.join(root, "plain", "appData", "doc", "vip.chm"));
    assert.equal(plain?.hasX64, true);

    const old = installationAt(path.join(root, "old"));
    assert.equal(old?.builder, path.join(root, "old", "bin", "vipBuilder.exe"));
    assert.equal(old?.hasX64, false);
    assert.equal(old?.ide, undefined);
    assert.equal(old?.help, undefined);

    assert.equal(installationAt(root), undefined);
    assert.equal(installationAt(path.join(root, "nope")), undefined);
});

test("the installation the setting names — and nothing else when it is wrong", () => {
    const plain = path.join(root, "plain");
    assert.equal(findInstallation(plain, [])?.directory, plain);
    assert.equal(findInstallation(`  "${plain}" `, [])?.directory, plain);
    // The builder itself may be named.
    assert.equal(findInstallation(path.join(plain, "bin64", "vipBuilder.exe"), [])?.directory, plain);
    assert.equal(findInstallation(path.join(root, "nope"), []), undefined);
    assert.equal(findInstallation(path.join(root, "MixedCase.pro"), []), undefined);
});

test("an installation that node_modules holds in a folder or one of its parents", () => {
    const inTree = path.join(root, "tree", ...NPM);
    const found = findInstallation("", [path.join(root, "tree", "a", "b", "c", "d", "e", "f.pro")]);
    assert.equal(found?.directory, inTree);
    assert.equal(found?.hasX64, true);
    assert.equal(packageVersion(found as NonNullable<typeof found>), "9.9.9");
});

test("an installation in a branch of the workspace, three levels deep", () => {
    assert.equal(findInstallation("", [path.join(root, "nest")])?.directory, path.join(root, "nest", "x", "y", ...NPM));
    // A folder with no installation of its own: the registry and the default places may still hold one.
    assert.equal(findInstallation(path.join(root, "tree"), [])?.directory, undefined);
});

test("the version", () => {
    assert.equal(formatBuilderVersion("Visual Prolog Builder 12 Step 7 Build 1200 Step 7; Build time: 2026-05-15 14:41\r\nPDC A/S"), "12.7");
    assert.equal(formatBuilderVersion("Some other text\n"), "Some other text");
    assert.equal(formatBuilderVersion(""), undefined);
    assert.equal(packageVersion(installationAt(path.join(root, "plain")) as NonNullable<ReturnType<typeof installationAt>>), undefined);
});

test("what vipBuilder /ver answers; nothing when it cannot run", async () => {
    assert.equal(await builderVersion(path.join(root, "plain", "bin64", "vipBuilder.exe")), undefined);
    assert.equal(await builderVersion(path.join(root, "nope.exe")), undefined);
});

test("a path gets the case the file system spells it with", () => {
    const lower = path.join(root, "mixedcase.pro");
    assert.equal(trueCasePath(lower), path.join(root, "MixedCase.pro"));
    // A file that is not there keeps its name; the folders above keep theirs.
    assert.equal(trueCasePath(path.join(root, "nope", "x.pro")), path.join(root, "nope", "x.pro"));
});
