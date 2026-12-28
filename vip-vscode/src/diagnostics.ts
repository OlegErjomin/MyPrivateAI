import * as vscode from "vscode";
import { BuildLog } from "./buildOutput";
import { trueCasePath } from "./toolchain";

/**
 * The problems of a build in the Problems panel. The builder prints every path in lower case;
 * VS Code keys diagnostics by the URI, so a lower-cased path would never reach the open document.
 */

const SEVERITY = { error: vscode.DiagnosticSeverity.Error, warning: vscode.DiagnosticSeverity.Warning, info: vscode.DiagnosticSeverity.Information } as const;

export interface BuildProblems {
    readonly errors: number;
    readonly warnings: number;
}

export class BuildDiagnostics {
    private readonly collection = vscode.languages.createDiagnosticCollection("visual-prolog");
    /** What the last build reported. */
    last: BuildProblems | undefined;

    /** Forgets the problems of the previous build. */
    clear(): void {
        this.collection.clear();
        this.last = undefined;
    }

    /** Puts the problems of a finished build in the Problems panel and returns their number. */
    report(project: vscode.Uri, log: BuildLog, exitCode: number, failure?: string): BuildProblems {
        const byFile = new Map<string, { uri: vscode.Uri; list: vscode.Diagnostic[] }>();
        const add = (uri: vscode.Uri, diagnostic: vscode.Diagnostic): void => {
            let entry = byFile.get(uri.toString());
            if (!entry) {
                entry = { uri, list: [] };
                byFile.set(uri.toString(), entry);
            }
            entry.list.push(diagnostic);
        };
        for (const problem of log.collector.problems) {
            const diagnostic = new vscode.Diagnostic(problem.line > 0 ? this.range(problem.file, problem.line, problem.column) : new vscode.Range(0, 0, 0, 1), problem.message, SEVERITY[problem.severity]);
            diagnostic.code = problem.code;
            diagnostic.source = "vipBuilder";
            // A problem without a file — a tool of the build complaining — goes to the project.
            add(problem.file ? vscode.Uri.file(trueCasePath(problem.file)) : project, diagnostic);
        }
        if (exitCode !== 0 && log.collector.errorCount === 0) {
            // The build failed without naming a place: the project file carries the reason.
            const reason = failure ?? [`The builder ended with code ${exitCode}.`, ...log.lastLines].join("\n");
            const diagnostic = new vscode.Diagnostic(new vscode.Range(0, 0, 0, 1), reason, vscode.DiagnosticSeverity.Error);
            diagnostic.source = "vipBuilder";
            add(project, diagnostic);
        }
        this.collection.clear();
        for (const { uri, list } of byFile.values()) {
            this.collection.set(uri, list);
        }
        const errors = [...byFile.values()].reduce((sum, { list }) => sum + list.filter((diagnostic) => diagnostic.severity === vscode.DiagnosticSeverity.Error).length, 0);
        this.last = { errors, warnings: log.collector.warningCount };
        return this.last;
    }

    /** The word the builder points at in an open document, else one character. */
    private range(file: string, line: number, column: number): vscode.Range {
        const row = Math.max(0, line - 1);
        const col = Math.max(0, column - 1);
        const target = vscode.Uri.file(trueCasePath(file));
        const document = vscode.workspace.textDocuments.find((open) => open.uri.toString().toLowerCase() === target.toString().toLowerCase());
        if (!document || row >= document.lineCount || col >= document.lineAt(row).text.length) {
            return new vscode.Range(row, col, row, col + 1);
        }
        const word = /^[A-Za-z0-9_]+/.exec(document.lineAt(row).text.slice(col))?.[0].length ?? 1;
        return new vscode.Range(row, col, row, col + word);
    }

    dispose(): void {
        this.collection.dispose();
    }
}
