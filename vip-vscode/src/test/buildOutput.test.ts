import * as assert from "node:assert/strict";
import * as fs from "fs";
import * as path from "path";
import { test } from "node:test";
import { BuildLog, BUILD_SUCCEEDED, LineBuffer, parseProblemLine, PROBLEM_PATTERNS, ProblemCollector } from "../buildOutput";

/** The output `vipBuilder` wrote for a project of this repository, with its paths shortened. */
const ERRORS = ["Project: C:\\work\\mcpServer\\mcpServer.vipprj", "24.12.2026 9:23:29", "file 'main.pack' compiled", "c:\\work\\mcpsession.pro(59,26) : error c150: Syntax error", "c:\\work\\onecexec.pro(84,5) : error c150: Syntax error", "2 errors", "Compile time: 5.2 sec", "Total build time: 5.4 sec", "Build process failed due to errors.", ""].join("\r\n");

const WARNINGS = [
    "Project: C:\\work\\mcpServer\\mcpServer.vipprj",
    "c:\\work\\mcpsession.pro(67,27) : warning c304: Deprecated entity 'core::integer_list': Use integer* instead",
    "c:\\work\\mcpsession.pro(63,9) : warning c507: Unused variable: 'Unused'",
    "c:\\work\\mcpsession.pro(4,22) : warning c231: Scope or namespace 'list' is opened, but it is not used",
    "3 warnings",
    "Compile time: 4.0 sec",
    "Total build time: 4.4 sec",
    BUILD_SUCCEEDED,
    // The second platform reports the same warnings again.
    "c:\\work\\mcpsession.pro(67,27) : warning c304: Deprecated entity 'core::integer_list': Use integer* instead",
    "c:\\work\\mcpsession.pro(63,9) : warning c507: Unused variable: 'Unused'",
    "c:\\work\\mcpsession.pro(4,22) : warning c231: Scope or namespace 'list' is opened, but it is not used",
    "3 warnings",
    "Compile time: 4.3 sec",
    "Total build time: 4.6 sec",
    BUILD_SUCCEEDED,
    "",
].join("\r\n");

const feed = (output: string): BuildLog => {
    const log = new BuildLog();
    for (const line of output.split("\r\n")) {
        log.push(line);
    }
    return log;
};

test("the problems of a failed build", () => {
    const log = feed(ERRORS);
    assert.deepEqual(log.collector.problems, [
        { file: "c:\\work\\mcpsession.pro", line: 59, column: 26, severity: "error", code: "c150", message: "Syntax error" },
        { file: "c:\\work\\onecexec.pro", line: 84, column: 5, severity: "error", code: "c150", message: "Syntax error" },
    ]);
    assert.equal(log.collector.errorCount, 2);
    assert.equal(log.collector.warningCount, 0);
    assert.equal(log.failed, 1);
    assert.equal(log.succeeded, 0);
    assert.equal(log.errorCount, 2);
    assert.deepEqual(log.lastLines.slice(-2), ["Total build time: 5.4 sec", "Build process failed due to errors."]);
});

test("the warnings of two platforms are reported once; each platform counts as built", () => {
    const log = feed(WARNINGS);
    assert.deepEqual(
        log.collector.problems.map((problem) => [problem.line, problem.column, problem.code]),
        [
            [67, 27, "c304"],
            [63, 9, "c507"],
            [4, 22, "c231"],
        ],
    );
    assert.equal(log.collector.warningCount, 3);
    assert.equal(log.collector.errorCount, 0);
    assert.equal(log.succeeded, 2);
    assert.equal(log.failed, 0);
    assert.equal(log.warningCount, 6);
});

test("a path in Cyrillic keeps its letters", () => {
    const line = "c:\\work\\тестовая папка\\onecquery.pro(233,13) : error c115: Unterminated literal";
    assert.deepEqual(parseProblemLine(line), { file: "c:\\work\\тестовая папка\\onecquery.pro", line: 233, column: 13, severity: "error", code: "c115", message: "Unterminated literal" });
});

test("the linker: a file or the tool in front of the message", () => {
    assert.deepEqual(parseProblemLine("C:\\work\\exe64\\mcpServer.exe : fatal error LNK1120: 2 unresolved externals"), { file: "C:\\work\\exe64\\mcpServer.exe", line: 0, column: 0, severity: "error", code: "LNK1120", message: "2 unresolved externals" });
    // `LINK` is the tool, not a file: the whole line is the message and the problem is the build's.
    assert.deepEqual(parseProblemLine("LINK : fatal error LNK1104: cannot open file 'x.lib'"), { file: "", line: 0, column: 0, severity: "error", code: "LNK1104", message: "LINK : fatal error LNK1104: cannot open file 'x.lib'" });
});

test("a tool complaining without a file is the build's own problem", () => {
    assert.deepEqual(parseProblemLine("fatal error c1010070: Failed to load and parse the manifest"), { file: "", line: 0, column: 0, severity: "error", code: "c1010070", message: "Failed to load and parse the manifest" });
    assert.deepEqual(parseProblemLine("x\\relative.pro(3, 4) : information i123: a note"), { file: "", line: 0, column: 0, severity: "info", code: "i123", message: "x\\relative.pro(3, 4) : information i123: a note" });
});

test("what is no problem", () => {
    for (const line of ["Project: C:\\work\\mcpServer\\mcpServer.vipprj", "file 'main.pack' compiled", "2 errors", "Compile time: 5.2 sec", BUILD_SUCCEEDED, "Build process failed due to errors.", "Project name parameter is missed or invalid options: ''", "", "File 'vipRun.dll' (Version 12.1200.7.0) was copied from 'C:\\VIP\\dll64\\' to 'C:\\work\\exe64\\'."]) {
        assert.equal(parseProblemLine(line), undefined, line);
    }
});

test("the collector keeps each problem once, by place, code and message", () => {
    const collector = new ProblemCollector();
    const problem = { file: "c:\\a.pro", line: 1, column: 2, severity: "error" as const, code: "c1", message: "m" };
    assert.equal(collector.add(problem), true);
    assert.equal(collector.add({ ...problem }), false);
    assert.equal(collector.add({ ...problem, code: "c2" }), true);
    assert.equal(collector.add({ ...problem, severity: "warning", message: "other" }), true);
    assert.equal(collector.problems.length, 3);
    assert.equal(collector.errorCount, 2);
    assert.equal(collector.warningCount, 1);
});

test("lines out of a stream that arrives in pieces", () => {
    const text = "a\r\nbb\nccc\rdddd\r\ne\r\n";
    const expected = ["a", "bb", "ccc", "dddd", "e"];
    // Wherever the pieces are cut, the lines are the same.
    for (let cut = 0; cut <= text.length; cut++) {
        const buffer = new LineBuffer();
        assert.deepEqual([...buffer.push(text.slice(0, cut)), ...buffer.push(text.slice(cut)), ...buffer.flush()], expected, `cut at ${cut}`);
    }
    const oneByOne = new LineBuffer();
    assert.deepEqual([...text].flatMap((character) => oneByOne.push(character)).concat(oneByOne.flush()), expected);
    // A line end between the last two lines makes an empty line; a stream may end without a line end.
    const buffer = new LineBuffer();
    assert.deepEqual([...buffer.push("a\r"), ...buffer.push("\n\r"), ...buffer.push("\nb"), ...buffer.flush()], ["a", "", "b"]);
    assert.deepEqual(new LineBuffer().flush(), []);
});

test("the patterns are the ones of the problem matcher in package.json", () => {
    const manifest = JSON.parse(fs.readFileSync(path.join(__dirname, "..", "..", "package.json"), "utf8")) as { contributes: { problemMatchers: { name: string; pattern: Record<string, unknown>[] }[] } };
    const matcher = manifest.contributes.problemMatchers.find((candidate) => candidate.name === "visual-prolog");
    assert.ok(matcher);
    assert.deepEqual(matcher.pattern.map((pattern) => pattern.regexp), PROBLEM_PATTERNS.map((pattern) => pattern.source));
    // Which group plays which part.
    assert.deepEqual(matcher.pattern[0], { regexp: PROBLEM_PATTERNS[0].source, file: 1, line: 2, column: 3, severity: 4, code: 5, message: 6 });
    assert.deepEqual(matcher.pattern[1], { regexp: PROBLEM_PATTERNS[1].source, file: 1, severity: 2, code: 3, message: 4 });
    // The matcher tells a file, a place and a severity from a line of the builder.
    const positioned = new RegExp(matcher.pattern[0].regexp).exec("c:\\work\\mcpsession.pro(59,26) : error c150: Syntax error");
    assert.deepEqual(positioned?.slice(1), ["c:\\work\\mcpsession.pro", "59", "26", "error", "c150", "Syntax error"]);
    assert.match(new RegExp(matcher.pattern[1].regexp).exec("C:\\work\\mcpServer.exe : fatal error LNK1120: 2 unresolved externals")?.[3] ?? "", /^LNK1120$/);
});
