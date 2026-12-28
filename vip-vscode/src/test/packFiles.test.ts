import * as assert from "node:assert/strict";
import { test } from "node:test";
import { addInclude, newPackText, newPackageHeaderText, parseIncludes, planInclude } from "../packFiles";

const PACK = ["#include @\"utils\\utils.ph\"", "", "% privately used packages", "#include @\"pfc\\core.ph\"", "", "% implementations", "#include @\"utils\\utils.pro\""].join("\r\n");
const HEADER = ["#requires @\"utils\\utils.pack\"", "% publicly used packages", "#include @\"pfc\\core.ph\"", "", "% exported interfaces", "% exported classes", "#include @\"utils\\utils.cl\""].join("\r\n");
const lines = (text: string): string[] => text.split(/\r\n|\n/);

test("the include lines of a package and of a package header", () => {
    const includes = parseIncludes(["\uFEFF% own pack", "#include @\"main.ph\"", "  #requires @\"a\\b.pack\"", '#include @"x""y.pro"', '#include @"not closed', '#include plain.pro', "% #include @\"commented.pro\""].join("\r\n"));
    assert.deepEqual(
        includes.map((include) => [include.directive, include.file, include.line, include.start, include.end]),
        [
            ["include", "main.ph", 1, 13, 32],
            ["requires", "a\\b.pack", 2, 34, 57],
            ["include", 'x"y.pro', 3, 59, 79],
        ],
    );
});

test("an implementation goes after the last implementation of the package file", () => {
    assert.deepEqual(lines(addInclude(PACK, "implementation", "utils\\agentLog.pro")), [
        "#include @\"utils\\utils.ph\"",
        "",
        "% privately used packages",
        "#include @\"pfc\\core.ph\"",
        "",
        "% implementations",
        "#include @\"utils\\utils.pro\"",
        "#include @\"utils\\agentLog.pro\"",
    ]);
    // In the middle of a file, not after its last line break but after the include's own.
    const insertion = planInclude(PACK + "\r\n% tail\r\n", "implementation", "utils\\agentLog.pro");
    assert.equal(insertion.offset, PACK.length + 2);
    assert.equal(insertion.text, '#include @"utils\\agentLog.pro"\r\n');
});

test("in a package header an interface goes under its part, a class after the last class", () => {
    assert.deepEqual(lines(addInclude(HEADER, "interface", "utils\\demo.i")), [
        "#requires @\"utils\\utils.pack\"",
        "% publicly used packages",
        "#include @\"pfc\\core.ph\"",
        "",
        "% exported interfaces",
        "#include @\"utils\\demo.i\"",
        "% exported classes",
        "#include @\"utils\\utils.cl\"",
    ]);
    assert.deepEqual(lines(addInclude(HEADER, "class", "utils\\demo.cl")).slice(-2), ["#include @\"utils\\utils.cl\"", "#include @\"utils\\demo.cl\""]);
    // A header without classes: the interface follows the comment that names its part.
    const noClasses = HEADER.replace("% exported classes\r\n#include @\"utils\\utils.cl\"", "% exported classes");
    assert.deepEqual(lines(addInclude(noClasses, "interface", "utils\\demo.i")), ["#requires @\"utils\\utils.pack\"", "% publicly used packages", "#include @\"pfc\\core.ph\"", "", "% exported interfaces", "#include @\"utils\\demo.i\"", "% exported classes"]);
});

test("a part the file does not have is added at the end", () => {
    assert.equal(addInclude(PACK, "class", "utils\\demo.cl"), PACK + "\r\n\r\n% exported classes\r\n#include @\"utils\\demo.cl\"\r\n");
    assert.equal(addInclude("#include @\"a\\a.ph\"", "implementation", "a\\a.pro"), '#include @"a\\a.ph"\r\n\r\n% implementations\r\n#include @"a\\a.pro"\r\n');
    assert.equal(addInclude("", "implementation", "a\\a.pro"), "% implementations\r\n#include @\"a\\a.pro\"\r\n");
    // A file with LF keeps LF.
    assert.equal(addInclude("#include @\"a\\a.ph\"\n", "implementation", "a\\a.pro"), '#include @"a\\a.ph"\n\n% implementations\n#include @"a\\a.pro"\n');
    // A file whose last line is an include without a line break gets one first.
    assert.equal(addInclude("% implementations\n#include @\"a\\a.pro\"", "implementation", "a\\b.pro"), '% implementations\n#include @"a\\a.pro"\n#include @"a\\b.pro"');
});

test("new package files as the IDE lays them out", () => {
    assert.equal(newPackText("demo\\demo.ph", ["demo\\demo.pro"], ["pfc\\core.ph"]), [
        "#include @\"demo\\demo.ph\"",
        "",
        "% privately used packages",
        "#include @\"pfc\\core.ph\"",
        "",
        "% implementations",
        "#include @\"demo\\demo.pro\"",
        "",
    ].join("\r\n"));
    assert.equal(
        newPackText("demo\\demo.ph", []),
        ["#include @\"demo\\demo.ph\"", "", "% privately used packages", "% implementations", ""].join("\r\n"),
    );
    assert.equal(newPackageHeaderText("demo\\demo.pack", ["demo\\demo.cl"], ["demo\\demo.i"], ["pfc\\core.ph"]), [
        "#requires @\"demo\\demo.pack\"",
        "% publicly used packages",
        "#include @\"pfc\\core.ph\"",
        "",
        "% exported interfaces",
        "#include @\"demo\\demo.i\"",
        "",
        "% exported classes",
        "#include @\"demo\\demo.cl\"",
        "",
    ].join("\r\n"));
    assert.equal(
        newPackageHeaderText("demo\\demo.pack", ["demo\\demo.cl"]),
        ["#requires @\"demo\\demo.pack\"", "% publicly used packages", "% exported interfaces", "% exported classes", "#include @\"demo\\demo.cl\"", ""].join("\r\n"),
    );
});
