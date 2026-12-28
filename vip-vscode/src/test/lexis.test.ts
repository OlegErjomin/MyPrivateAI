import * as assert from "node:assert/strict";
import { test } from "node:test";
import { splitLines, stripCommentsAndStrings } from "../lexis";

const strip = stripCommentsAndStrings;
/** The words of a blanked text: what the lexer considered code. */
const code = (text: string): string[] => strip(text).split(/\s+/).filter(Boolean);

test("a percent comment runs to the end of its line", () => {
    assert.deepEqual(code("a :- b. % comment\r\nnext :- c."), ["a", ":-", "b.", "next", ":-", "c."]);
});

test("block comments nest", () => {
    assert.deepEqual(code("a /* one /* two */ still one */ b"), ["a", "b"]);
    // After the comment is closed a star-slash is code again.
    assert.deepEqual(code("a /* one */ b */ c"), ["a", "b", "*/", "c"]);
    // A comment that is never closed reaches the end of the file.
    assert.deepEqual(code("a /* never\nclosed"), ["a"]);
});

test("inside a block comment a percent comment hides the star-slash", () => {
    // The example of the Language Reference.
    const source = ["/* Begin of Comment1", "   % Nested Comment2 */ Comment 1 is not terminated (single-line comment)", "   This is the real termination of Comment1 */", "after"].join("\n");
    assert.deepEqual(code(source), ["after"]);
});

test("literals are blanked, the code around them stays", () => {
    assert.deepEqual(code('X = "abc", Y = 1'), ["X", "=", ",", "Y", "=", "1"]);
    assert.deepEqual(code('X = "a \\" b", Y = 1'), ["X", "=", ",", "Y", "=", "1"]);
    assert.deepEqual(code("X = 'a', Y = 1"), ["X", "=", ",", "Y", "=", "1"]);
});

test("a literal never continues on the next line", () => {
    assert.deepEqual(code('Y = "abc\nZ = 1'), ["Y", "=", "Z", "=", "1"]);
});

test("at-strings take any delimiter and close with the mirror of a bracket", () => {
    assert.deepEqual(code('Y = @"a "" b" + Z'), ["Y", "=", "+", "Z"]);
    assert.deepEqual(code("Y = @(a b) + Z"), ["Y", "=", "+", "Z"]);
    assert.deepEqual(code("Y = @[a (b)] + Z"), ["Y", "=", "+", "Z"]);
    assert.deepEqual(code("Y = @<a (b)c> + Z"), ["Y", "=", "+", "Z"]);
    assert.deepEqual(code("Y = @|a || b| + Z"), ["Y", "=", "+", "Z"]);
    // Brackets do not nest: the first closing bracket ends the string unless doubled.
    assert.deepEqual(code("Y = @(a (b) c) + Z"), ["Y", "=", "c)", "+", "Z"]);
    // The pairing is left to right: `>>` after `b` is one `>` inside a string that never closes.
    assert.deepEqual(code("Y = @<a <b>> + Z"), ["Y", "="]);
    assert.deepEqual(code("Y = @|a |b|| + Z"), ["Y", "=", "b||", "+", "Z"]);
});

test("a type parameter and a binary literal are code", () => {
    assert.deepEqual(code("pred{@T} = $[1, 2]"), ["pred{@T}", "=", "$[1,", "2]"]);
});

test("blanking keeps every position", () => {
    const source = ["% Copyright", "implement main /* a", "   % b */ still inside the comment", "   closed */ open core", '    X = @"a "" b" + "c\\\\", Y = 1. % d', "\r\nend implement main\r\n"].join("\n");
    const blanked = strip(source);
    assert.equal(blanked.length, source.length);
    assert.deepEqual(blanked.split("").filter((c) => c === "\n"), source.split("").filter((c) => c === "\n"));
    assert.deepEqual(blanked.split("").filter((c) => c === "\r"), source.split("").filter((c) => c === "\r"));
    assert.deepEqual(code(source), ["implement", "main", "open", "core", "X", "=", "+", ",", "Y", "=", "1.", "end", "implement", "main"]);
});

test("lines are split on every line end a file may have, a BOM is dropped", () => {
    assert.deepEqual(splitLines("\uFEFFa\r\nb\nc\rd\n"), ["a", "b", "c", "d", ""]);
    assert.deepEqual(splitLines("a\r\n\r\nb"), ["a", "", "b"]);
    assert.deepEqual(splitLines(""), [""]);
});
