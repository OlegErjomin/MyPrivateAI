import * as assert from "node:assert/strict";
import { test } from "node:test";
import { stripCommentsAndStrings } from "../lexis";
import { arityAfter, enclosingCall, parametersOf, useSiteAt } from "../useSite";

const TEXT = [
    "clauses",
    "    run() :-",
    "        N = list::length([1, 2]),",
    "        This:draw(N, pfc\\pie\\pie::valueOf(7)),   % list::length",
    "        stdio::writef(\"fmt %d\", N),",
    "        succeed.",
    "    foo(X) :- bar( X , baz(1, 2),",
].join("\n");
const CLEAN = stripCommentsAndStrings(TEXT);
/** The offset of the `n`th occurrence of a text in the source. */
const at = (needle: string, nth = 0): number => {
    let from = -1;
    for (let k = 0; k <= nth; k++) {
        from = TEXT.indexOf(needle, from + 1);
    }
    return from;
};
const brief = (site: ReturnType<typeof useSiteAt>): unknown => site && [site.name, site.qualifier, site.access, site.receiver, site.arity];

test("the name at the cursor, what qualifies it and how it is called", () => {
    assert.deepEqual(brief(useSiteAt(CLEAN, at("length"))), ["length", "list", "::", "", 1]);
    // The cursor right behind a name still is on it.
    assert.deepEqual(brief(useSiteAt(CLEAN, at("length") + "length".length)), ["length", "list", "::", "", 1]);
    assert.deepEqual(brief(useSiteAt(CLEAN, at("list"))), ["list", "", "", "", -1]);
    assert.deepEqual(brief(useSiteAt(CLEAN, at("draw"))), ["draw", "", ":", "This", 2]);
    assert.deepEqual(brief(useSiteAt(CLEAN, at("valueOf"))), ["valueOf", "pfc\\pie\\pie", "::", "", 1]);
    assert.deepEqual(brief(useSiteAt(CLEAN, at("writef"))), ["writef", "stdio", "::", "", 2]);
    assert.deepEqual(brief(useSiteAt(CLEAN, at("foo"))), ["foo", "", "", "", 1]);
    // A list that never closes does not count.
    assert.deepEqual(brief(useSiteAt(CLEAN, at("bar"))), ["bar", "", "", "", -1]);
    // In a string, in a comment, on a digit, on nothing: no name.
    assert.equal(useSiteAt(CLEAN, at("fmt %d")), undefined);
    assert.equal(useSiteAt(CLEAN, at("length", 1)), undefined);
    assert.equal(useSiteAt(CLEAN, at("7")), undefined);
    assert.equal(useSiteAt(CLEAN, at(":-")), undefined);
    // Right behind a name is still on it: `run(`.
    assert.deepEqual(brief(useSiteAt(CLEAN, at("("))), ["run", "", "", "", 0]);
});

test("the arguments of the list that follows a name", () => {
    assert.equal(arityAfter("foo()", 3), 0);
    assert.equal(arityAfter("foo( )", 3), 0);
    assert.equal(arityAfter("foo(a)", 3), 1);
    assert.equal(arityAfter("foo(a, b)", 3), 2);
    assert.equal(arityAfter("foo (a)", 3), 1);
    assert.equal(arityAfter("foo([H|T])", 3), 1);
    assert.equal(arityAfter("foo(pair{A, B})", 3), 1);
    assert.equal(arityAfter("foo", 3), -1);
    assert.equal(arityAfter("foo [1]", 3), -1);
    assert.equal(arityAfter("foo(a", 3), -1);
});

test("the call a position is an argument of", () => {
    const call = (offset: number): unknown => {
        const found = enclosingCall(CLEAN, offset);
        return found && [found.qualifier, found.name, found.argument];
    };
    assert.deepEqual(call(at("baz")), ["", "bar", 1]);
    assert.deepEqual(call(at("bar") + "bar(".length), ["", "bar", 0]);
    assert.deepEqual(call(at("7")), ["pfc\\pie\\pie", "valueOf", 0]);
    assert.deepEqual(call(at("N", 2)), ["stdio", "writef", 1]);
    assert.deepEqual(call(at("[1, 2]") + 1), ["list", "length", 0]);
    assert.equal(call(at("succeed")), undefined);
    assert.equal(call(0), undefined);
});

test("the parameters of a declaration, one per argument", () => {
    assert.deepEqual(parametersOf("Elem Value, Elem* List"), ["Elem Value", "Elem* List"]);
    assert.deepEqual(parametersOf("comparator{Test, Elem} C, Test V"), ["comparator{Test, Elem} C", "Test V"]);
    assert.deepEqual(parametersOf(""), []);
    assert.deepEqual(parametersOf("string Format, ..."), ["string Format", "..."]);
});
