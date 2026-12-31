import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import { test } from "node:test";
import { Declaration, parseDeclarations, signatureOf, splitArguments } from "../declarations";
import { findInstallation } from "../toolchain";
import { repoFolder } from "./fixtures";

/** A scope and its members as `kind name [first-last] supports… opens…`, one member per line. */
const summary = (text: string): string[] =>
    parseDeclarations(text).scopes.flatMap((scope) => [
        `${scope.kind} ${scope.name} [${scope.start.line}-${scope.endLine}] ns=${scope.namespace || "-"} supports=${scope.supports.join(",") || "-"} opens=${scope.opens.join(",") || "-"} doc=${scope.doc || "-"}`,
        ...scope.members.map((m: Declaration) => `    ${m.kind} ${m.name}${m.typeParams ? "{" + m.typeParams + "}" : ""}${m.isStatic ? " (static)" : ""} /${m.arity}${m.variadic ? "+" : ""} -> ${m.returns || "-"} ${m.mode || "-"} @${m.start.line}:${m.start.column}-${m.endLine} | ${m.text}${m.doc ? " | " + m.doc : ""}`),
    ]);

const SOURCE = [
    "% Copyright demo",
    "%",
    "namespace demo\\ui",
    "",
    "% @short A widget.",
    "",
    "interface widget supports shape, drawer{integer}",
    "    open core",
    "    % @short Does it.",
    "    predicates",
    "    does : ().",
    "",
    "    predicates",
    "    draw : (integer X, integer Y) -> boolean Result determ.",
    "    % @short Draws at a point.",
    "    % @detail The result says whether",
    "    % anything was drawn.",
    "    % @end",
    "",
    "    properties",
    "    width : integer (o).",
    "",
    "end interface widget",
    "",
    "class widget : widget",
    "    open core, vpiDomains",
    "",
    "class predicates",
    "    helper : (integer X) -> integer.",
    "    varargs : (string Format, ...).",
    "    apicall : (integer N) language stdcall.",
    "    deprecated : () [deprecated(\"Use helper instead\")].",
    "",
    "end class widget",
    "",
    "implement widget",
    "    open core",
    "",
    "constants",
    "    maxSize = 100.",
    "    title : string = \"Hello, world.\".",
    "",
    "domains",
    "    pair{A, B} = pair(A First, B Second).",
    "    color = red; green; blue.",
    "",
    "facts - state",
    "    count : integer := 0.",
    "    parent : (string Child, string Parent).",
    "",
    "class facts",
    "    db : (string Name).",
    "",
    "clauses",
    "    new() :-",
    "        succeed.",
    "",
    "    does() :-",
    "        if true then",
    "            helper(1)",
    "        end if.",
    "",
    "    helper(X) = X.",
    "    varargs(F, _).",
    "",
    "end implement widget",
    "",
    "goal",
    "    main::run().",
].join("\r\n");

test("a class, an interface and an implementation: what they declare", () => {
    assert.deepEqual(summary(SOURCE), [
        "interface widget [6-22] ns=demo\\ui supports=shape,drawer opens=core doc=A widget.",
        "    predicate does /0 -> - - @10:4-10 | : (). | Does it.",
        "    predicate draw /2 -> boolean Result determ @13:4-13 | : (integer X, integer Y) -> boolean Result determ. | Draws at a point.\n\nThe result says whether anything was drawn.",
        "    property width /-1 -> - - @20:4-20 | : integer (o).",
        "class widget [24-33] ns=demo\\ui supports=widget opens=core,vpiDomains doc=-",
        "    predicate helper (static) /1 -> integer - @28:4-28 | : (integer X) -> integer.",
        "    predicate varargs (static) /1+ -> - - @29:4-29 | : (string Format, ...).",
        "    predicate apicall (static) /1 -> - - @30:4-30 | : (integer N) language stdcall.",
        "    predicate deprecated (static) /0 -> - - @31:4-31 | : () [deprecated(\"Use helper instead\")].",
        "implement widget [35-65] ns=demo\\ui supports=- opens=core doc=-",
        "    constant maxSize /-1 -> - - @39:4-39 | = 100.",
        "    constant title /-1 -> - - @40:4-40 | : string = \"Hello, world.\".",
        "    domain pair{A, B} /-1 -> - - @43:4-43 | {A, B} = pair(A First, B Second).",
        "    domain color /-1 -> - - @44:4-44 | = red; green; blue.",
        "    fact count /-1 -> - - @47:4-47 | : integer := 0.",
        "    fact parent /2 -> - - @48:4-48 | : (string Child, string Parent).",
        "    fact db (static) /1 -> - - @51:4-51 | : (string Name).",
        "    clause new /0 -> - - @54:4-55 | new()",
        "    clause does /0 -> - - @57:4-60 | does()",
        "    clause helper /1 -> - - @62:4-62 | helper(X) = X",
        "    clause varargs /2 -> - - @63:4-63 | varargs(F, _)",
    ]);
});

test("a multi-line declaration, a list continued on the next line, a scope that is not closed", () => {
    const text = [
        "class a",
        "    supports shape,",
        "        drawer",
        "",
        "class predicates",
        "    find : (comparator{Test, CompElem} Comparator,",
        "            Elem* List) -> Elem Member determ",
        "        where Elem supports CompElem.",
        "",
        "    get : (integer X)",
        "        -> integer Y procedure.",
        "",
        "    run : core::runnable.",
].join("\n");
    const [scope] = parseDeclarations(text).scopes;
    assert.equal(scope.supports.join(","), "shape,drawer");
    assert.deepEqual(scope.members.map((m: Declaration) => [m.name, m.arity, m.returns, m.mode, m.endLine - m.start.line]), [
        ["find", 2, "Elem Member", "determ", 2],
        ["get", 1, "integer Y", "procedure", 1],
        ["run", -1, "", "", 0],
    ]);
    assert.equal(scope.members[2].text, ": core::runnable.");
});

test("the context of a line: the innermost scope, the namespace and the opens in force", () => {
    const file = parseDeclarations(SOURCE);
    assert.deepEqual(file.contextAt(10), { scope: file.scopes[0], namespace: "demo\\ui", opens: ["core"] });
    assert.deepEqual(file.contextAt(28), { scope: file.scopes[1], namespace: "demo\\ui", opens: ["core", "vpiDomains"] });
    assert.equal(file.contextAt(1).namespace, "");
    assert.equal(file.contextAt(68).scope, undefined);
});

test("lists are split on their commas, the commas inside brackets aside", () => {
    assert.deepEqual(splitArguments("a, b{X, Y}, (c, d)"), ["a", "b{X, Y}", "(c, d)"]);
    assert.deepEqual(splitArguments(""), [""]);
});

test("a declaration is shown as its name and what follows it", () => {
    const [scope] = parseDeclarations(SOURCE).scopes;
    const shown = (name: string): string => signatureOf(scope.members.find((m: Declaration) => m.name === name) as Declaration);
    assert.equal(shown("draw"), "draw : (integer X, integer Y) -> boolean Result determ.");
    assert.equal(shown("width"), "width : integer (o).");
    assert.equal(signatureOf(parseDeclarations(SOURCE).scopes[2].members.find((m: Declaration) => m.name === "pair") as Declaration), "pair{A, B} = pair(A First, B Second).");
    assert.equal(signatureOf(parseDeclarations(SOURCE).scopes[2].members.find((m: Declaration) => m.name === "helper") as Declaration), "helper(X) = X");
});

const pfc = (): string | undefined => {
    if (!repoFolder()) {
        return undefined;
    }
    const installation = findInstallation("", [repoFolder() as string]);
    return installation ? path.join(installation.directory, "pfc") : undefined;
};
const noPfc = pfc() ? false : "Visual Prolog was not found";

test("on the PFC's list class: the declarations as they are written", { skip: noPfc }, () => {
    const file = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "list", "list.cl"), "utf8"));
    const [list] = file.scopes;
    assert.equal(list.kind, "class");
    assert.equal(list.name, "list");
    const length = list.members.find((m: Declaration) => m.name === "length") as Declaration;
    // In `predicates`, not in `class predicates`: reached through a list object.
    assert.deepEqual([length.kind, length.isStatic, length.arity, length.returns, length.mode, length.text], ["predicate", false, 1, "positive Length", "", ": (Elem* List) -> positive Length."]);
    assert.equal(length.doc, "Returns the length of the list `List`.");
    const member = list.members.find((m: Declaration) => m.name === "getMember_nd") as Declaration;
    assert.deepEqual([member.arity, member.returns, member.mode], [1, "Elem Value", "nondeterm"]);
    // Predicates, and one retired predicate domain.
    const domains = list.members.filter((m: Declaration) => m.kind !== "predicate");
    assert.deepEqual(domains.map((m: Declaration) => [m.kind, m.name, m.typeParams]), [["domain", "filterPredicate", "Elem"]]);
    assert.equal(list.members.length, 133);
});

test("on the PFC: the core class, a namespaced interface, variadic predicates, a language clause", { skip: noPfc }, () => {
    const core = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "core.cl"), "utf8")).scopes.find((s) => s.name === "core")!;
    const runnable = core.members.find((m: Declaration) => m.name === "runnable") as Declaration;
    assert.deepEqual([runnable.kind, runnable.arity, runnable.text, runnable.doc], ["domain", -1, "= predicate.", "A runnable is a nullary predicate."]);
    // No namespace line in the file: the folder it sits in is not one.
    const event = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "multiThread", "event", "event.i"), "utf8")).scopes[0];
    assert.deepEqual([event.kind, event.namespace, event.supports], ["interface", "", ["syncObject"]]);
    assert.match(event.doc, /^The interface specifies event synchronization object/);
    assert.match(event.members.find((m: Declaration) => m.name === "setSignaled")?.doc ?? "", /^Changes the state of the event object\.\n\nThe predicate sets the event object/);
    const socket = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "async", "asyncSocket", "asyncSocket.i"), "utf8")).scopes[0];
    assert.deepEqual([socket.kind, socket.name, socket.namespace, socket.opens], ["interface", "asyncSocket", "async", ["core"]]);
    assert.deepEqual(socket.members.find((m: Declaration) => m.name === "connect")?.mode, "suspending");
    const stdio = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "stream", "stdio.cl"), "utf8")).scopes[0];
    const write = stdio.members.find((m: Declaration) => m.name === "write") as Declaration;
    assert.deepEqual([write.arity, write.variadic], [0, true]);
    const writef = stdio.members.find((m: Declaration) => m.name === "writef") as Declaration;
    assert.deepEqual([writef.arity, writef.variadic], [1, true]);
    const string = parseDeclarations(fs.readFileSync(path.join(pfc() as string, "string", "string.cl"), "utf8")).scopes[0];
    const apicall = string.members.find((m: Declaration) => m.mode === "" && /\blanguage\b/.test(m.text)) as Declaration;
    assert.ok(apicall && !/\blanguage\b/.test(apicall.returns), apicall.text);
});

test("the whole PFC parses in a few seconds, and every declaration found its scope", { skip: noPfc, timeout: 60000 }, (t) => {
    const root = pfc() as string;
    const files: string[] = [];
    const walk = (folder: string): void => {
        for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
            const full = path.join(folder, entry.name);
            if (entry.isDirectory()) {
                walk(full);
            } else if (/\.(cl|i|pro)$/i.test(entry.name)) {
                files.push(full);
            }
        }
    };
    walk(root);
    const started = Date.now();
    let scopes = 0;
    let members = 0;
    for (const file of files) {
        for (const scope of parseDeclarations(fs.readFileSync(file, "utf8")).scopes) {
            scopes++;
            members += scope.members.length;
            for (const member of scope.members) {
                assert.ok(member.start.line >= scope.start.line && member.endLine <= scope.endLine, `${file}: ${member.name} outside ${scope.name}`);
                assert.ok(member.name.length > 0, file);
            }
        }
    }
    const ms = Date.now() - started;
    t.diagnostic(`${files.length} files, ${scopes} scopes, ${members} declarations in ${ms} ms`);
    assert.ok(files.length > 3000);
    // Not a benchmark: the test files run in parallel, and this one shares the machine with
    // another that parses the same files. It only rules out a parser gone pathologically slow.
    assert.ok(ms < 15000, `${ms} ms`);
});
