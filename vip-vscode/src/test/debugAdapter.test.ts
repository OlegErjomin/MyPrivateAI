import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { after, before, test } from "node:test";
import { configuredAdapter, findDebugAdapter } from "../debugAdapter";

let root = "";

const touch = (file: string): void => {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, "");
};

before(() => {
    root = fs.mkdtempSync(path.join(os.tmpdir(), "vip-debug-test-"));
    // An installation whose adapter is named the way the older ones are.
    touch(path.join(root, "plain", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "plain", "bin64", "VipDebugAdapter.exe"));
    touch(path.join(root, "plain", "bin64", "Vip.exe"));
    // 32-bit tools only.
    touch(path.join(root, "old", "bin", "vipBuilder.exe"));
    touch(path.join(root, "old", "bin", "DebugAdapter.exe"));
    // An adapter with an unexpected name, found by what its name says.
    touch(path.join(root, "named", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "named", "bin64", "dbgAdapter.exe"));
    touch(path.join(root, "named", "bin64", "pfc.dll"));
    // No adapter at all.
    touch(path.join(root, "none", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "none", "bin64", "Vip.exe"));
    // An adapter named outright.
    touch(path.join(root, "custom", "tools", "myDbg.exe"));
    // The name the 12.x installations use.
    touch(path.join(root, "vipda", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "vipda", "bin64", "vipDA.exe"));
    touch(path.join(root, "vipda", "bin64", "Vip.exe"));
    // Both bitnesses: the 32-bit adapter in bin, the 64-bit one in bin64.
    touch(path.join(root, "bothbits", "bin64", "vipDA.exe"));
    touch(path.join(root, "bothbits", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "bothbits", "bin", "vipDA.exe"));
    touch(path.join(root, "bothbits", "bin", "vipBuilder.exe"));
    // Two candidates: the one that names the adapter wins over a bare `vipDebug.exe`.
    touch(path.join(root, "both", "bin64", "vipBuilder.exe"));
    touch(path.join(root, "both", "bin64", "vipDebug.exe"));
    touch(path.join(root, "both", "bin64", "vipDA.exe"));
});

after(() => {
    fs.rmSync(root, { recursive: true, force: true });
});

test("the adapter of an installation is looked for in bin64, then bin", () => {
    assert.equal(findDebugAdapter({ directory: path.join(root, "plain") })?.command, path.join(root, "plain", "bin64", "VipDebugAdapter.exe"));
    assert.equal(findDebugAdapter({ directory: path.join(root, "old") })?.command, path.join(root, "old", "bin", "DebugAdapter.exe"));
    assert.equal(findDebugAdapter({ directory: path.join(root, "named") })?.command, path.join(root, "named", "bin64", "dbgAdapter.exe"));
    assert.equal(findDebugAdapter({ directory: path.join(root, "none") }), undefined);
    assert.equal(findDebugAdapter({ directory: path.join(root, "nowhere") }), undefined);
});

test("vipDA.exe, the adapter of the 12.x installations, is found", () => {
    assert.equal(findDebugAdapter({ directory: path.join(root, "vipda") })?.command, path.join(root, "vipda", "bin64", "vipDA.exe"));
    // A known name beats an unknown one that merely looks like a debugger.
    assert.equal(findDebugAdapter({ directory: path.join(root, "both") })?.command, path.join(root, "both", "bin64", "vipDA.exe"));
});

test("a Win32 program gets the 32-bit adapter, an x64 program the 64-bit one", () => {
    const installation = { directory: path.join(root, "bothbits") };
    assert.equal(findDebugAdapter(installation, "", "Win32")?.command, path.join(root, "bothbits", "bin", "vipDA.exe"));
    assert.equal(findDebugAdapter(installation, "", "x64")?.command, path.join(root, "bothbits", "bin64", "vipDA.exe"));
    assert.equal(findDebugAdapter(installation, "", "")?.command, path.join(root, "bothbits", "bin64", "vipDA.exe"));
    // A folder that holds one bitness only still gives its adapter for the other platform.
    assert.equal(findDebugAdapter({ directory: path.join(root, "plain") }, "", "Win32")?.command, path.join(root, "plain", "bin64", "VipDebugAdapter.exe"));
    assert.equal(findDebugAdapter({ directory: path.join(root, "old") }, "", "x64")?.command, path.join(root, "old", "bin", "DebugAdapter.exe"));
});

test("the configured adapter: a file, a folder, or a command line", () => {
    assert.deepEqual(configuredAdapter(path.join(root, "custom", "tools", "myDbg.exe")), { command: path.join(root, "custom", "tools", "myDbg.exe"), args: [] });
    assert.deepEqual(configuredAdapter(`"${path.join(root, "custom", "tools", "myDbg.exe")}" --log "a b"`), { command: path.join(root, "custom", "tools", "myDbg.exe"), args: ["--log", "a b"] });
    assert.deepEqual(configuredAdapter(path.join(root, "plain", "bin64")), { command: path.join(root, "plain", "bin64", "VipDebugAdapter.exe"), args: [] });
    assert.equal(configuredAdapter(""), undefined);
    assert.equal(configuredAdapter(path.join(root, "no", "such", "file.exe")), undefined);
});

test("a configured adapter wins over the one found", () => {
    const configured = path.join(root, "custom", "tools", "myDbg.exe");
    assert.equal(findDebugAdapter({ directory: path.join(root, "plain") }, configured)?.command, configured);
    assert.equal(findDebugAdapter({ directory: path.join(root, "plain") }, path.join(root, "no", "such.exe")), undefined);
});
