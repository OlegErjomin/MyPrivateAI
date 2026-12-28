import * as path from "path";
import * as vscode from "vscode";
import { parseStructure } from "./structure";

/**
 * Go to the counterpart of a source file: between the declaration of a class and its
 * implementation, and on to its interface. They are the files of the same name in the same
 * folder — `foo.cl`, `foo.pro` and `foo.i` — or, for a class that supports an interface of
 * another name, that interface: `class foo : bar` opens `bar.i`.
 */

const COUNTERPARTS: Readonly<Record<string, readonly string[]>> = {
    ".pro": [".cl", ".i"],
    ".cl": [".pro", ".i"],
    ".i": [".cl", ".pro"],
};

async function existing(uri: vscode.Uri): Promise<boolean> {
    try {
        await vscode.workspace.fs.stat(uri);
        return true;
    } catch {
        return false;
    }
}

/** The interfaces a class declaration says it supports: `class foo : bar, baz`. */
async function supportedInterfaces(document: vscode.TextDocument): Promise<string[]> {
    const scope = parseStructure(document.getText()).find((node) => node.kind === "class");
    const supports = scope?.detail.match(/^class\s*:(.*)$/)?.[1];
    return supports ? supports.split(",").map((name) => name.trim().split("{")[0]).filter(Boolean) : [];
}

export async function goToCounterpart(): Promise<void> {
    const editor = vscode.window.activeTextEditor;
    const document = editor?.document;
    const extension = document && path.extname(document.uri.path).toLowerCase();
    if (!document || !extension || !(extension in COUNTERPARTS)) {
        void vscode.window.showInformationMessage("The counterpart of a .pro, .cl or .i file: open one first.");
        return;
    }
    const base = document.uri.fsPath.slice(0, -extension.length);
    const candidates = COUNTERPARTS[extension].map((other) => base + other);
    if (extension === ".cl") {
        candidates.push(...(await supportedInterfaces(document)).map((name) => path.join(path.dirname(base), name + ".i")));
    }
    for (const candidate of candidates) {
        const uri = vscode.Uri.file(candidate);
        if (await existing(uri)) {
            await vscode.window.showTextDocument(uri, { viewColumn: editor.viewColumn, preview: false });
            return;
        }
    }
    void vscode.window.showInformationMessage(`'${path.basename(document.uri.path)}' has no counterpart next to it.`);
}
