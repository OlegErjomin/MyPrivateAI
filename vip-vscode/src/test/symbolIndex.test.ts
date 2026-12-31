import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import { test } from "node:test";
import { Context } from "../declarations";
import { parseVipProject } from "../vipProject";
import { clausesOf, librarySourceFiles, membersOf, MemberEntry, projectSourceFiles, resolveMember, resolveName, scopesQualified, SymbolIndex } from "../symbolIndex";
import { findInstallation } from "../toolchain";
import { noRepo, repoFolder } from "./fixtures";

/** A small project: a library of three classes and an application that uses them. */
function project(): { index: SymbolIndex; file: (name: string) => string } {
    const index = new SymbolIndex();
    const root = process.platform === "win32" ? "C:\\src" : "/src";
    const file = (name: string): string => path.join(root, ...name.split("\\"));
    const add = (name: string, text: string): void => index.add(file(name), text);
    add("lib\\core.cl", "class core\n    class predicates\n        succeed : () procedure.\n        fail : () failure.\n    domains\n        runnable = predicate.\nend class core\n");
    add("lib\\list.cl", "class list\n    open core\n    predicates\n        length : (Elem* List) -> positive Length.\n        % @short The length of the list.\nend class list\n");
    add("lib\\stdio.cl", "class stdio\n    class predicates\n        write : (...).\n        writef : (string Format, ...).\nend class stdio\n");
    add("app\\shape.i", "interface shape\n    predicates\n        draw : (integer X, integer Y).\nend interface shape\n");
    add("app\\widget.i", "interface widget supports shape\n    open core\n    predicates\n        resize : (integer W, integer H) -> widget.\nend interface widget\n");
    add("app\\widget.cl", "class widget : widget\n    constructors\n        new : ().\n        new : (integer Id).\nend class widget\n");
    add("app\\widget.pro", "implement widget\n    open core\n    clauses\n        new() :- succeed.\n        new(_) :- fail.\n        draw(X, Y) :- stdio::write(X, Y).\n        resize(W, H) = W.\nend implement widget\n");
    add("app\\picker.i", "namespace demo\\ui\ninterface picker\nend interface picker\n");
    return { index, file };
}

const outside = (opens: string[]): Context => ({ scope: undefined, namespace: "", opens });
const use = (name: string, arity = -1) => ({ name, arity });
const where = (entry: { file: string; declaration?: { kind: string } }): string => `${path.basename(entry.file)}:${entry.declaration?.kind ?? "scope"}`;

test("a qualifier names a scope by its name, with its namespace or without", () => {
    const { index, file } = project();
    assert.deepEqual(scopesQualified(index, "list").map((entry) => entry.file), [file("lib\\list.cl")]);
    assert.deepEqual(scopesQualified(index, "demo\\ui\\picker").map((entry) => entry.scope.name), ["picker"]);
    assert.deepEqual(scopesQualified(index, "ui\\picker").map((entry) => entry.scope.name), ["picker"]);
    assert.deepEqual(scopesQualified(index, "nope"), []);
    assert.deepEqual(membersOf(index, "list").map((entry) => [entry.declaration.name, entry.declaration.doc]), [["length", "The length of the list."]]);
    assert.deepEqual(membersOf(index, "stdio").map((entry) => entry.declaration.name), ["write", "writef"]);
});

test("a bare name is found in what a file opens, and only there — the arity decides between overloads", () => {
    const { index, file } = project();
    const length = resolveName(index, outside(["core", "list"]), use("length", 1));
    assert.deepEqual(length.map((entry) => entry.file), [file("lib\\list.cl")]);
    // No `open list`: a bare member is not looked up in every scope.
    assert.deepEqual(resolveName(index, outside(["core"]), use("length", 1)), []);
    // A bare scope is, as a last resort.
    assert.deepEqual(resolveName(index, outside([]), use("list")).map((entry) => entry.scope.name), ["list"]);
    assert.deepEqual(resolveName(index, outside(["core"]), use("succeed", 1)), []);
    assert.equal(resolveName(index, outside(["core"]), use("succeed", 0)).length, 1);
    assert.equal(resolveName(index, outside(["core"]), use("runnable")).length, 1);
    // A variadic predicate takes any number of arguments beyond its own.
    assert.equal(resolveName(index, outside(["stdio"]), use("write", 3)).length, 1);
    assert.deepEqual(resolveName(index, outside(["stdio"]), use("writef", 0)), []);
    assert.equal(resolveName(index, outside(["stdio"]), use("writef", 4)).length, 1);
    assert.deepEqual(resolveName(index, outside(["core"]), use("nowhere")), []);
});

test("in an implementation: the declaration, through the interface it supports, and the clause next to it", () => {
    const { index, file } = project();
    const implementation = index.get(file("app\\widget.pro"))!;
    assert.ok(implementation);
    const clause = implementation.scopes[0].members.find((m) => m.name === "draw")!;
    const context = implementation.contextAt(clause.start.line);
    assert.deepEqual(resolveName(index, context, use("draw", 2)).map(where), ["widget.pro:clause", "shape.i:predicate"]);
    // From the declaration, on to the clauses; only those of the same arity.
    const declaration = resolveName(index, context, use("draw", 2)).find((entry): entry is MemberEntry => entry.kind === "member" && entry.declaration.kind === "predicate")!;
    assert.deepEqual(clausesOf(index, declaration).map(where), ["widget.pro:clause"]);
    const constructors = index.get(file("app\\widget.cl"))!.scopes[0].members.filter((m) => m.name === "new");
    assert.deepEqual(clausesOf(index, { kind: "member", declaration: constructors[0], scope: index.get(file("app\\widget.cl"))!.scopes[0], file: file("app\\widget.cl") }).map((entry) => entry.declaration.text), ["new()"]);
    assert.deepEqual(clausesOf(index, { kind: "member", declaration: constructors[1], scope: index.get(file("app\\widget.cl"))!.scopes[0], file: file("app\\widget.cl") }).map((entry) => entry.declaration.text), ["new(_)"]);
    // Called on an object: the predicates and properties, not the constructors.
    assert.deepEqual(resolveMember(index, context, use("draw", 2)).map(where), ["shape.i:predicate"]);
    assert.deepEqual(resolveMember(index, context, use("new", 0)), []);
    assert.deepEqual(resolveMember(index, context, use("resize", 2)).map(where), ["widget.i:predicate"]);
    // What the implementation opens is in reach of its own names.
    assert.equal(resolveName(index, context, use("succeed", 0)).length, 1);
    // `widget` from outside is the class and the interface, never the implementation.
    assert.deepEqual(scopesQualified(index, "widget").map((entry) => path.basename(entry.file)), ["widget.i", "widget.cl"]);
});

test("an opened namespace brings its scopes, not their members", () => {
    const { index } = project();
    assert.deepEqual(resolveName(index, outside(["demo\\ui"]), use("picker")).map((entry) => entry.scope.namespace + "\\" + entry.scope.name), ["demo\\ui\\picker"]);
    assert.deepEqual(membersOf(index, "demo\\ui\\picker"), []);
});

test("a file indexed again replaces what it had", () => {
    const { index, file } = project();
    const size = index.size;
    index.add(file("lib\\list.cl"), "class list\nend class list\n");
    assert.equal(index.size, size);
    assert.deepEqual(index.membersNamed("length"), []);
    assert.equal(index.allScopes().filter((entry) => entry.scope.name === "list").length, 1);
    index.delete(file("lib\\list.cl"));
    assert.deepEqual(index.scopesNamed("list"), []);
    assert.equal(index.size, size - 1);
});

const installation = () => (repoFolder() ? findInstallation("", [repoFolder() as string]) : undefined);
const noVip = installation() ? false : "Visual Prolog was not found";

test("the PFC indexed: a library call resolves to its class, its clause and its documentation", { skip: noVip, timeout: 60000 }, (t) => {
    const proDir = installation()!.directory;
    const files = librarySourceFiles(proDir);
    const index = new SymbolIndex();
    const started = Date.now();
    for (const file of files) {
        index.add(file, fs.readFileSync(file, "utf8"));
    }
    t.diagnostic(`${files.length} files indexed in ${Date.now() - started} ms`);
    assert.equal(index.size, files.length);
    const list = scopesQualified(index, "list");
    assert.equal(list.length, 1);
    assert.equal(path.relative(proDir, list[0].file), path.join("pfc", "list", "list.cl"));
    const length = membersOf(index, "list").find((entry) => entry.declaration.name === "length")!;
    assert.deepEqual([length.declaration.arity, length.declaration.doc], [1, "Returns the length of the list `List`."]);
    assert.deepEqual(clausesOf(index, length).map((entry) => path.relative(proDir, entry.file)), [path.join("pfc", "list", "list.pro")]);
    // What a file with `open core` can name: core's own declarations (`succeed` and `fail` are
    // built in and declared nowhere), and the namespace a scope sits in.
    const isString = resolveName(index, outside(["core"]), use("isString", 1));
    assert.equal(isString.length, 1);
    assert.equal(path.relative(proDir, isString[0].file), path.join("pfc", "core.cl"));
    assert.equal(path.relative(proDir, resolveName(index, outside(["core"]), use("runnable"))[0].file), path.join("pfc", "core.cl"));
    assert.equal(path.relative(proDir, scopesQualified(index, "pfc\\pie\\pie")[0].file), path.join("pfc", "pie", "pie.cl"));
    assert.ok(membersOf(index, "console").some((entry) => entry.declaration.name === "runUtf8" && entry.declaration.arity === 1));
    // In the list class itself, `core` being open, `isString` is in reach.
    const listCl = index.get(list[0].file)!;
    assert.equal(resolveName(index, listCl.contextAt(listCl.scopes[0].start.line + 1), use("isString", 1)).length, 1);
});

test("a project's own sources: found through its packs, resolved next to the PFC", { skip: noVip || noRepo, timeout: 60000 }, (t) => {
    const proDir = installation()!.directory;
    const projectFile = path.join(repoFolder() as string, "GigaChat-App", "gigaAgent", "gigaAgent.vipprj");
    const sources = projectSourceFiles(parseVipProject(fs.readFileSync(projectFile, "utf8")), projectFile, proDir);
    const root = path.dirname(projectFile);
    assert.ok(sources.length > 10);
    assert.ok(sources.every((source) => path.relative(root, source) && !/^pfc/i.test(path.relative(root, source))), "no PFC file among them");
    assert.ok(sources.some((source) => path.relative(root, source) === path.join("gigaChatAgent", "gigaChatAgent.pro")));
    const index = new SymbolIndex();
    for (const file of [...librarySourceFiles(proDir), ...sources]) {
        index.add(file, fs.readFileSync(file, "utf8"));
    }
    t.diagnostic(`${index.size} files indexed, ${index.allScopes().length} scopes, ${index.allMembers().length} members`);
    // `main::run` where main.pro implements it: the declaration in main.cl and the clause in main.pro.
    const mainPro = path.join(root, "main.pro");
    const implementation = index.get(mainPro)!.scopes[0];
    const context = index.get(mainPro)!.contextAt(implementation.start.line + 1);
    const run = resolveName(index, context, use("run", 0));
    assert.deepEqual(run.map((entry) => path.relative(root, entry.file)).sort(), ["main.cl", "main.pro"]);
    assert.equal(scopesQualified(index, "main").length, 1);
    assert.ok(membersOf(index, "console").some((entry) => entry.declaration.name === "runUtf8"));
});
