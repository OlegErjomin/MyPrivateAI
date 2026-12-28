import * as assert from "node:assert/strict";
import { test } from "node:test";
import { joinCommandLine, launchInfo, quoteArgument } from "../debugLaunch";

test("an argument is quoted as the Windows command line wants it", () => {
    assert.equal(quoteArgument("plain"), "plain");
    assert.equal(quoteArgument(""), '""');
    assert.equal(quoteArgument("a b"), '"a b"');
    assert.equal(quoteArgument('a"b'), '"a\\"b"');
    assert.equal(quoteArgument("C:\\dir with space\\"), '"C:\\dir with space\\\\"');
    assert.deepEqual(joinCommandLine(["--log", "a b", 'q"x']), '--log "a b" "q\\"x"');
});

test("the launchInfo uses the camelCase fields vipDA.exe reads", () => {
    assert.deepEqual(launchInfo("C:\\p\\exe\\app.exe", "C:\\p", ["--a", "b c"], "C:\\p\\app.vipprj", "C:\\p\\deb", false), {
        executablePath: "C:\\p\\exe\\app.exe",
        runArguments: '--a "b c"',
        startPath: "C:\\p",
        projectFilename: "C:\\p\\app.vipprj",
        debPath: "C:\\p\\deb",
        dLLPath: "",
        idePID: 0,
    });
    assert.equal(launchInfo("C:\\p\\exe\\thing.dll", "C:\\p", [], "C:\\p\\thing.vipprj", "C:\\p\\deb", true).dLLPath, "C:\\p\\exe\\thing.dll");
});
