import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import { test } from "node:test";
import { stripCommentsAndStrings } from "../lexis";
import { blockFolds, computeFolds, parseStructure, StructureNode } from "../structure";
import { noRepo, repoFolder, sources } from "./fixtures";

/** The nodes as `kind name [first-last] detail@line:column`, one line each. */
const outline = (nodes: readonly StructureNode[], depth = 0): string[] =>
    nodes.flatMap((node) => [
        `${"  ".repeat(depth)}${node.kind} ${node.name} [${node.startLine}-${node.endLine}] ${node.detail}@${node.nameLine}:${node.nameColumn}`,
        ...outline(node.children, depth + 1),
    ]);

const SOURCE = [
    "namespace demo",
    "",
    "interface widget",
    "    open core",
    "",
    "predicates",
    "    % @short Does it.",
    "    does : ().",
    "",
    "end interface widget",
    "",
    "class widget : widget",
    "end class widget",
    "",
    "implement widget",
    "    open core",
    "",
    "facts - state",
    "    count : integer := 0.",
    "",
    "class predicates",
    "    helper : (integer X) -> integer.",
    "",
    "clauses",
    "    new() :-",
    "        succeed.",
    "",
    "    does() :-",
    "        if true then",
    "            foreach X in [1] do",
    "                helper(X)",
    "            end foreach",
    "        end if.",
    "",
    "    helper(X) = X.",
    "",
    "end implement",
    "",
    "goal",
    "    main::run().",
].join("\n");

test("a compilation unit: its scopes, their sections and items", () => {
    assert.deepEqual(outline(parseStructure(SOURCE)), [
        "namespace demo [0-36] @0:10",
        "  interface widget [2-9] interface@2:10",
        "    predicates predicates [5-7] @5:0",
        "      predicate does [6-7] : ()@7:4",
        "  class widget [11-12] class : widget@11:6",
        "  implement widget [14-36] implement@14:10",
        "    facts facts - state [17-18] @17:0",
        "      fact count [18-18] : integer := 0@18:4",
        "    predicates class predicates [20-21] @20:0",
        "      predicate helper [21-21] : (integer X) -> integer@21:4",
        "    clauses clauses [23-34] @23:0",
        "      clause new [24-25] ()@24:4",
        "      clause does [27-32] ()@27:4",
        "      clause helper [34-34] (X) = X@34:4",
        "goal goal [38-39] @38:0",
    ]);
});

test("folding: every multi-line node and every if, foreach, try and match", () => {
    const folds = computeFolds(SOURCE).map((fold) => `${fold.kind === "block" ? "b" : "n"}${fold.startLine}-${fold.endLine}`);
    assert.deepEqual(folds, ["n0-36", "n2-9", "n5-7", "n6-7", "n11-12", "n14-36", "n17-18", "n20-21", "n23-34", "n24-25", "n27-32", "b28-32", "b29-31", "n38-39"]);
});

test("a scope that is never closed ends where the next one begins; a stray close is ignored", () => {
    const source = ["implement a", "clauses", "    a() :- b.", "implement b", "end implement", "end implement a"].join("\n");
    assert.deepEqual(outline(parseStructure(source)), ["implement a [0-2] implement@0:10", "  clauses clauses [1-2] @1:0", "    clause a [2-2] ()@2:4", "implement b [3-4] implement@3:10"]);
});

test("a doc comment above an item belongs to it, a blank line cuts it off", () => {
    const source = ["clauses", "% first", "% second", "    a() :- b.", "", "% third", "    c() :- d."].join("\n");
    const clauses = parseStructure(source)[0].children;
    assert.deepEqual(clauses.map((clause) => `${clause.name} [${clause.startLine}-${clause.endLine}]`), ["a [1-3]", "c [5-6]"]);
});

test("a guarded clause of a monitor is a clause; `resolve` blocks are skipped", () => {
    const source = ["clauses", "    get guard", "        { :- not(isErroneous(value)) }.", "    get() = value.", "resolve", "    fromBinary externally"].join("\n");
    assert.deepEqual(outline(parseStructure(source)[0].children), [
        "clause get [1-2] guard { :- not(isErroneous(value)) }@1:4",
        "clause get [3-3] () = value@3:4",
    ]);
});

test("a block opened after other code folds from the next line; directives open nothing", () => {
    const folded = (lines: string[]): string[] => blockFolds(lines).map((fold) => `${fold.startLine}-${fold.endLine}`);
    assert.deepEqual(folded(["clauses", "    p() :- if X then", "        q(),", "    end if."]), ["2-3"]);
    assert.deepEqual(folded(["    try", "        q()", "    catch E do", "        r(E)", "    end try"]), ["0-4"]);
    assert.deepEqual(folded(["    match X with", "        1 = Y : q()", "    end match"]), ["0-2"]);
    assert.deepEqual(folded(["#if debug #then", "p() :- q().", "#else", "p() :- r().", "#endif"]), []);
    assert.deepEqual(folded(["    foreach X in L do", "        q(X)", "    end foreach."]), ["0-2"]);
});

test("on the sources of the repository: no node outside its parent, none beyond its file", { skip: noRepo }, () => {
    let files = 0;
    let clauses = 0;
    for (const file of sources(path.join(repoFolder() as string, "GigaChat-App"))) {
        const text = fs.readFileSync(file, "utf8");
        const lines = text.split(/\r\n|\n|\r/);
        const check = (nodes: readonly StructureNode[], parent: StructureNode | undefined): void => {
            for (const node of nodes) {
                assert.ok(node.startLine <= node.nameLine && node.nameLine <= node.endLine, `${file}: ${node.kind} ${node.name}`);
                assert.ok(node.endLine < lines.length, `${file}: ${node.kind} ${node.name} ends beyond the file`);
                if (node.kind === "clause") {
                    clauses++;
                    // The line a clause starts on is a head: a lowercase name followed by `(` or `guard`.
                    assert.match(lines[node.nameLine], /^[ \t]*[a-z][A-Za-z0-9_]*(\{[^}\n]*\})?[ \t]*(\(|guard\b)/, `${file}:${node.nameLine + 1}`);
                }
                if (parent) {
                    assert.ok(node.startLine >= parent.startLine && node.endLine <= parent.endLine, `${file}: ${node.kind} ${node.name} outside ${parent.kind}`);
                }
                check(node.children, node);
            }
        };
        check(parseStructure(text), undefined);
        computeFolds(text);
        // Blanking keeps every position of the file, a BOM included.
        assert.equal(stripCommentsAndStrings(text).length, text.length);
        files++;
    }
    assert.ok(files >= 40, `only ${files} sources`);
    assert.ok(clauses >= 250, `only ${clauses} clauses`);
});
