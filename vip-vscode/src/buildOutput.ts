/**
 * The output of `vipBuilder`. A build names each problem on a line of its own, with the path in
 * lower case and no marker for the platform it is building — a project with two platforms
 * reports its warnings twice:
 *
 *     Project: C:\dir\mcpServer\mcpServer.vipprj
 *     file 'main.pack' compiled
 *     c:\dir\mcpsession.pro(59,26) : error c150: Syntax error
 *     c:\dir\mcpServer.exe : fatal error LNK1120: 2 unresolved externals
 *     LINK : fatal error LNK1104: cannot open file 'x.lib'
 *     2 errors
 *     Build process failed due to errors.
 *
 * and ends each platform with `Project has been built.`
 */
import * as path from "path";

export type Severity = "error" | "warning" | "info";

export interface Problem {
    /** Absolute path as the builder printed it — lower-cased — or empty when the problem is the build's own. */
    readonly file: string;
    /** 1-based; 0 when the builder gave no position. */
    readonly line: number;
    readonly column: number;
    readonly severity: Severity;
    /** `c150`, `LNK1104`, ... */
    readonly code: string;
    readonly message: string;
}

export const BUILD_SUCCEEDED = "Project has been built.";
export const BUILD_FAILED = "Build process failed due to errors.";

/**
 * The line patterns of the `visual-prolog` problem matcher in package.json, in its order; a
 * test checks that the two agree. The first group is the file:
 *
 *     c:\dir\file.pro(59,26) : error c150: Syntax error
 *     c:\dir\file.exe : fatal error LNK1120: 2 unresolved externals
 */
const POSITIONED = /^(.+?)\((\d+),\s*(\d+)\)\s*:\s*(?:fatal\s+)?(error|warning|info)(?:rmation)?\s+([A-Za-z]*\d*)\s*:\s*(.*)$/;
const LINKER = /^(.+?)\s*:\s*(?:fatal\s+)?(error|warning|info)(?:rmation)?\s+(LNK\d+)\s*:\s*(.*)$/;
export const PROBLEM_PATTERNS: readonly RegExp[] = [POSITIONED, LINKER];
/** A tool of the build complaining without naming a file: `fatal error c1010070: Failed to load and parse the manifest`. */
const UNPOSITIONED = /^(?:fatal\s+)?(error|warning|info(?:rmation)?)\s+([A-Za-z]*\d+)\s*:\s*(.*)$/;

const isAbsolute = (file: string): boolean => path.isAbsolute(file) || /^[A-Za-z]:[\\/]/.test(file);

function problem(file: string, line: number, column: number, severity: string, code: string, message: string): Problem {
    return {
        file: file.trim(),
        line,
        column,
        severity: severity.startsWith("info") ? "info" : (severity as Severity),
        code: code.trim(),
        message: message.trim(),
    };
}

/** The problem a line of the builder's output describes, if it is one. */
export function parseProblemLine(line: string): Problem | undefined {
    let m = POSITIONED.exec(line);
    if (m) {
        return isAbsolute(m[1]) ? problem(m[1], Number(m[2]), Number(m[3]), m[4], m[5], m[6]) : problem("", 0, 0, m[4], m[5], line.trim());
    }
    m = LINKER.exec(line);
    if (m) {
        // `LINK : fatal error LNK1104: ...` names the tool in front of the colon, not a file.
        return isAbsolute(m[1]) ? problem(m[1], 0, 0, m[2], m[3], m[4]) : problem("", 0, 0, m[2], m[3], line.trim());
    }
    m = UNPOSITIONED.exec(line);
    return m ? problem("", 0, 0, m[1], m[2], m[3]) : undefined;
}

/** Problems of one build, each once. */
export class ProblemCollector {
    private readonly seen = new Set<string>();
    readonly problems: Problem[] = [];

    /** Adds the problem unless the same one is there already: every platform reports its own. */
    add(problem: Problem): boolean {
        const key = [problem.file, problem.line, problem.column, problem.code, problem.message].join("|");
        if (this.seen.has(key)) {
            return false;
        }
        this.seen.add(key);
        this.problems.push(problem);
        return true;
    }

    get errorCount(): number {
        return this.problems.filter((problem) => problem.severity === "error").length;
    }

    get warningCount(): number {
        return this.problems.filter((problem) => problem.severity === "warning").length;
    }
}

/** Lines out of a stream that arrives in pieces; a line end split between two pieces is one. */
export class LineBuffer {
    private pending = "";

    push(chunk: string): string[] {
        this.pending += chunk;
        const lines: string[] = [];
        let start = 0;
        for (let i = 0; i < this.pending.length; i++) {
            const c = this.pending[i];
            if (c === "\n") {
                lines.push(this.pending.slice(start, i));
                start = i + 1;
            } else if (c === "\r") {
                if (i + 1 === this.pending.length) {
                    break; // `\r\n` or `\r`: the next piece tells
                }
                lines.push(this.pending.slice(start, i));
                if (this.pending[i + 1] === "\n") {
                    i++;
                }
                start = i + 1;
            }
        }
        this.pending = this.pending.slice(start);
        return lines;
    }

    /** The last line, when the stream did not end with a line break. */
    flush(): string[] {
        const last = this.pending;
        this.pending = "";
        return last === "" ? [] : [last];
    }
}

/** What the builder said during one build. */
export class BuildLog {
    readonly collector = new ProblemCollector();
    /** Platforms that ended with `Project has been built.` */
    succeeded = 0;
    /** Platforms that ended with `Build process failed due to errors.` */
    failed = 0;
    /** The errors and warnings the builder counted, over all platforms. */
    errorCount = 0;
    warningCount = 0;
    private readonly tail: string[] = [];

    push(line: string): void {
        const text = line.trim();
        if (text === "") {
            return;
        }
        if (text === BUILD_SUCCEEDED) {
            this.succeeded++;
        } else if (text === BUILD_FAILED) {
            this.failed++;
        }
        const count = /^(\d+) (errors?|warnings?)$/.exec(text);
        if (count) {
            if (count[2].startsWith("error")) {
                this.errorCount += Number(count[1]);
            } else {
                this.warningCount += Number(count[1]);
            }
        }
        const problem = parseProblemLine(text);
        if (problem) {
            this.collector.add(problem);
        }
        this.tail.push(text);
        if (this.tail.length > 8) {
            this.tail.shift();
        }
    }

    /** The last lines of the output, to show why a build failed that named no file. */
    get lastLines(): readonly string[] {
        return this.tail;
    }
}
