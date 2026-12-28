import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import { test } from "node:test";
import { applyInsertion, lineEnding, lineStarts, splitCommandLine } from "../edit";
import { contains, globRegExp, samePath } from "../paths";
import { childOf, childrenOf, decodeEntities, elementText, encodeAttribute, parseXml } from "../xml";

test("an insertion goes in at its offset and may replace what is there", () => {
    assert.equal(applyInsertion("abcd", { offset: 2, text: "XY" }), "abXYcd");
    assert.equal(applyInsertion("abcd", { offset: 2, text: "XY", remove: 2 }), "abXY");
    assert.equal(applyInsertion("abcd", { offset: 0, text: "X", remove: 0 }), "Xabcd");
});

test("the line end a text uses", () => {
    assert.equal(lineEnding("a\r\nb"), "\r\n");
    assert.equal(lineEnding("a\nb"), "\n");
    assert.equal(lineEnding("ab"), "\r\n");
});

test("where the lines start, on every line end", () => {
    assert.deepEqual(lineStarts("a\r\nbb\rc\n"), [0, 3, 6, 8]);
    assert.deepEqual(lineStarts("abc"), [0]);
    assert.deepEqual(lineStarts(""), [0]);
});

test("a command line: spaces separate, double quotes group", () => {
    assert.deepEqual(splitCommandLine('-config "C:\\a b\\c.json" --trace'), ["-config", "C:\\a b\\c.json", "--trace"]);
    assert.deepEqual(splitCommandLine(""), []);
    assert.deepEqual(splitCommandLine("  a   b  "), ["a", "b"]);
    assert.deepEqual(splitCommandLine('"x y" z'), ["x y", "z"]);
});

test("paths compare as Windows compares them, and a folder contains what is below it", () => {
    assert.ok(samePath("C:\\A\\b.pro", "c:/a/B.pro"));
    assert.ok(!samePath("C:\\A\\b.pro", "C:\\A\\c.pro"));
    assert.ok(contains("C:\\A", "C:\\A\\b\\c.pro"));
    assert.ok(contains("C:\\A\\b", "C:\\A\\b"));
    assert.ok(!contains("C:\\A\\b", "C:\\A\\bb\\c.pro"));
    assert.ok(!contains("C:\\A\\b", "C:\\A\\c.pro"));
});

test("the globs of a setting match the way VS Code matches them", () => {
    const nodes = globRegExp("**/node_modules/**");
    assert.ok(nodes.test("Backend/node_modules/@pdc_vip/x.vipprj"));
    assert.ok(nodes.test("node_modules/x.vipprj"));
    assert.ok(!nodes.test("Backend/a.vipprj"));
    assert.ok(!nodes.test("Backend/node_modules_old/x.vipprj"));
    const out = globRegExp("out/**");
    assert.ok(out.test("out/a.vipprj") && out.test("out/x/y.vipprj") && !out.test("src/out/a.vipprj"));
    assert.ok(globRegExp("*.vipprj").test("a.vipprj") && !globRegExp("*.vipprj").test("x/a.vipprj"));
    assert.ok(globRegExp("**/a/**").test("x/a/y"));
    assert.ok(globRegExp("**/*.vipprj").test("A.VIPPRJ"), "case does not matter on Windows");
    // `?` is one character, `*` any number — also none.
    assert.ok(globRegExp("**/build-?/**").test("a/build-1/b") && !globRegExp("**/build-?/**").test("a/build-12/b") && !globRegExp("**/build-?/**").test("a/build-/b"));
    assert.ok(globRegExp("**/build-?*/**").test("a/build-1/b") && globRegExp("**/build-?*/**").test("a/build-12/b"));
    assert.ok(globRegExp("**/a+b/**").test("a/a+b/c") && !globRegExp("**/a+b/**").test("a/aab/c"));
});

test("a small XML document: elements, attributes, text, offsets", () => {
    const text = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>', '<!-- a comment -->', '<root a="1" b="x &amp; y &lt;z&gt;">', "  <list key=\"k\">", '    <item name="a&quot;b" />', "  </list>", "  <tail>text &amp; more</tail>", "</root>"].join("\r\n");
    const root = parseXml(text);
    assert.ok(root);
    assert.equal(root.name, "root");
    assert.deepEqual(root.attributes, { a: "1", b: "x & y <z>" });
    assert.equal(text.slice(root.start, root.openEnd), '<root a="1" b="x &amp; y &lt;z&gt;">');
    assert.equal(text.slice(root.closeStart, root.end), "</root>");
    assert.deepEqual(childrenOf(root, "list").map((list) => list.attributes.key), ["k"]);
    const item = childOf(childOf(root, "list") as NonNullable<typeof root>, "item");
    assert.deepEqual(item?.attributes, { name: 'a"b' });
    assert.equal(text.slice(item?.start ?? -1, item?.end ?? -1), '<item name="a&quot;b" />');
    assert.equal(item?.closeStart, item?.start, "an empty element closes where it starts");
    assert.equal(childOf(root, "tail")?.text, "text & more");
    const mismatched = parseXml("<a><b></a></b>");
    assert.ok(mismatched && mismatched.name === "a", "mismatched tags do not throw");
    assert.equal(parseXml("just text"), undefined);
    assert.equal(parseXml(""), undefined);
});

test("entities", () => {
    assert.equal(decodeEntities("&lt;&gt;&amp;&quot;&apos;&#65;&#x42;&nope;&"), "<>&\"'AB&nope;&");
    assert.equal(encodeAttribute('a&b"c<d'), "a&amp;b&quot;c&lt;d");
    assert.equal(elementText("item-map", { filename: "a\\b.pack" }), '<item-map filename="a\\b.pack" />');
    assert.equal(elementText("item-map", {}), "<item-map />");
    assert.equal(elementText("var-map", { name: "Target.Machine", value: "x64" }), '<var-map name="Target.Machine" value="x64" />');
});

test("the files the manifest contributes are there", () => {
    const root = path.resolve(__dirname, "..", "..");
    const manifest = JSON.parse(fs.readFileSync(path.join(root, "package.json"), "utf8")) as { main: string; contributes: { grammars: { path: string }[]; languages: { configuration?: string }[]; snippets: { path: string }[] } };
    assert.ok(fs.existsSync(path.join(root, manifest.main)));
    for (const file of [...manifest.contributes.grammars.map((grammar) => grammar.path), ...manifest.contributes.languages.map((language) => language.configuration ?? ""), ...manifest.contributes.snippets.map((snippet) => snippet.path)]) {
        if (file) {
            assert.ok(fs.existsSync(path.join(root, file)), file);
            JSON.parse(fs.readFileSync(path.join(root, file), "utf8"));
        }
    }
    const snippets = JSON.parse(fs.readFileSync(path.join(root, manifest.contributes.snippets[0].path), "utf8")) as Record<string, { body: unknown; prefix?: string; description?: string }>;
    assert.ok(Object.keys(snippets).length >= 20);
    for (const [name, snippet] of Object.entries(snippets)) {
        assert.ok(Array.isArray(snippet.body) && snippet.body.length > 0, name);
        assert.ok(typeof snippet.prefix === "string" && snippet.prefix.length > 0, name);
    }
});
