import * as assert from "node:assert/strict";
import * as fs from "fs";
import { createRequire } from "module";
import * as path from "path";
import { test } from "node:test";
import * as oniguruma from "vscode-oniguruma";
import * as vsctm from "vscode-textmate";
import { noRepo, repoFolder, sources } from "./fixtures";

/**
 * The grammars run through the engine VS Code uses — the same Oniguruma, the same textmate —,
 * so that what the tests see is what the editor colors.
 */

const ROOT = path.resolve(__dirname, "..", "..");
const SYNTAXES = path.join(ROOT, "syntaxes");
const FILES: Readonly<Record<string, string>> = { "source.visual-prolog": "visual-prolog.tmLanguage.json", "source.vip-grammar": "vip-grammar.tmLanguage.json" };
const nodeRequire = createRequire(__filename);
/** Oniguruma is loaded once for the process. */
const onig: Promise<vsctm.IOnigLib> = (async () => {
    const wasm = fs.readFileSync(path.join(path.dirname(nodeRequire.resolve("vscode-oniguruma")), "onig.wasm"));
    await oniguruma.loadWASM(wasm.buffer.slice(wasm.byteOffset, wasm.byteOffset + wasm.byteLength));
    return { createOnigScanner: (patterns: string[]) => new oniguruma.OnigScanner(patterns), createOnigString: (s: string) => new oniguruma.OnigString(s) };
})();

async function grammarOf(scopeName: string): Promise<vsctm.IGrammar> {
    const registry = new vsctm.Registry({
        onigLib: onig,
        loadGrammar: async (wanted: string) => {
            const file = path.join(SYNTAXES, FILES[wanted]);
            return fs.existsSync(file) ? vsctm.parseRawGrammar(fs.readFileSync(file, "utf8"), file) : null;
        },
    });
    return (await registry.loadGrammar(scopeName)) as vsctm.IGrammar;
}

interface Token {
    readonly start: number;
    readonly text: string;
    readonly scopes: readonly string[];
}

/** The tokens of a text, line by line; fails when a scope is left open. */
function tokenize(grammar: vsctm.IGrammar, text: string): Token[][] {
    const lines = text.split(/\r\n|\n|\r/);
    const tokens: Token[][] = [];
    let stack = vsctm.INITIAL;
    for (const line of lines) {
        const result = grammar.tokenizeLine(line, stack);
        stack = result.ruleStack;
        tokens.push(result.tokens.map((token) => ({ start: token.startIndex, text: line.slice(token.startIndex, token.endIndex), scopes: token.scopes })));
    }
    assert.equal(stack.depth, vsctm.INITIAL.depth, "a scope was left open");
    return tokens;
}

const SAMPLE = [
    "% Copyright",
    "implement main",
    "    open core",
    "",
    "class facts - state",
    "    count : integer := 5.",
    "",
    "clauses",
    "    run() :-",
    '        X = "a \\" b" + \'c\' + @[1, 2],   /* block',
    "           still block */ stdio::write(\"hello\"),",
    "        if X = 1 then succeed else fail end if.",
    "end implement main",
].join("\n");

test("what the grammar paints", async () => {
    const grammar = await grammarOf("source.visual-prolog");
    const lines = SAMPLE.split("\n");
    const tokens = tokenize(grammar, SAMPLE);
    /** The scopes of the token at the start of the first place `needle` is in. */
    const paint = (needle: string): string => {
        const row = lines.findIndex((line) => line.includes(needle));
        assert.ok(row >= 0, needle);
        const column = lines[row].indexOf(needle);
        const token = tokens[row].find((candidate) => candidate.start <= column && column < candidate.start + candidate.text.length);
        assert.ok(token, `${needle} at ${row}:${column}`);
        return token.scopes.join(" ");
    };
    assert.match(paint("% Copyright"), /comment\.line/);
    assert.match(paint("implement"), /storage\.type/);
    assert.match(paint("core"), /entity\.name\.namespace/);
    assert.match(paint("facts - state"), /storage\.type/);
    assert.match(paint("state"), /variable\.other\.member/);
    assert.match(paint("count : integer"), /variable\.other\.member/);
    assert.match(paint("integer"), /support\.type\.primitive/);
    assert.match(paint(":="), /keyword\.operator\.assignment/);
    assert.match(paint("5"), /constant\.numeric/);
    assert.match(paint("clauses"), /storage\.type/);
    assert.match(paint("run() :-"), /entity\.name\.function/);
    assert.match(paint(":-"), /keyword\.control\.clause/);
    assert.match(paint("X ="), /variable\.other/);
    assert.match(paint('"a \\" b"'), /string\.quoted\.double/);
    assert.match(paint("'c'"), /constant\.character/);
    assert.match(paint("@[1, 2]"), /string\.quoted\.other/);
    assert.match(paint("/* block"), /comment\.block/);
    assert.match(paint("still block"), /comment\.block/);
    assert.match(paint("stdio::write"), /entity\.name\.namespace/);
    assert.match(paint("write("), /entity\.name\.function/);
    assert.match(paint("if X"), /keyword\.control/);
    assert.match(paint("then"), /keyword\.control/);
    assert.match(paint("succeed"), /constant\.language/);
    assert.match(paint("end implement"), /storage\.type/);
});

test("a scope left open is seen", async () => {
    const grammar = await grammarOf("source.visual-prolog");
    assert.doesNotThrow(() => tokenize(grammar, SAMPLE));
    // A file that does not close its implement leaves its scope open.
    assert.throws(() => tokenize(grammar, SAMPLE.split("\n").slice(0, -1).join("\n")), /scope was left open/);
});

test("the grammar of the LALR generator's grammar files", async () => {
    const grammar = await grammarOf("source.vip-grammar");
    const tokens = tokenize(grammar, ["grammar demo", "terminals", '    [ident] = "[a-z]+".', "rules", "    expr { A } ==> A + B.", "end grammar"].join("\n")).flat();
    const paint = (text: string): string => tokens.find((token) => token.text.trim() === text)?.scopes.join(" ") ?? "";
    assert.match(paint("grammar"), /storage\.type/);
    assert.match(paint("demo"), /entity\.name\.type/);
    assert.match(paint("terminals"), /storage\.type/);
    assert.match(paint("rules"), /storage\.type/);
    assert.match(paint("ident"), /entity\.name\.tag/);
    assert.match(paint("==>"), /keyword\.operator\.definition/);
    assert.match(paint("A"), /variable\.other/);
});

test("on the sources of the repository: every line tokenizes and no scope is left open", { skip: noRepo, timeout: 60000 }, async () => {
    const grammar = await grammarOf("source.visual-prolog");
    let lines = 0;
    let tokens = 0;
    for (const file of sources(path.join(repoFolder() as string, "GigaChat-App"))) {
        for (const line of tokenize(grammar, fs.readFileSync(file, "utf8"))) {
            lines++;
            tokens += line.length;
        }
    }
    assert.ok(lines > 3000, `only ${lines} lines`);
    assert.ok(tokens > 15000, `only ${tokens} tokens`);
});
