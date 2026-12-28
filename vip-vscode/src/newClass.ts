import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";
import { Insertion } from "./edit";
import { newPackText, newPackageHeaderText, planInclude, SourceKind } from "./packFiles";
import { CLASS_KINDS, ClassKind, isClassName, planClass, projectPath, SourceFile } from "./templates";
import { parseVipProject, planItem, projectPacks, resolveProjectPath, VipProject } from "./vipProject";
import { VipWorkspace } from "./viprolog";

/**
 * **New Class…** asks for a name, what to create and the package the class belongs to, then
 * writes the source files and registers them in one edit, so that it can be undone in one step:
 * with an existing package by including the files in its header and its package file, with a
 * new one by creating `name.pack` and `name.ph` and listing the package in the project.
 */

/** Where the class goes: a package created with it, or one of the project's. */
export type PackagePlan =
    | { readonly created: true; readonly directory: string; readonly pack: string; readonly header: string }
    | { readonly created: false; readonly directory: string; readonly pack: vscode.Uri; readonly header: vscode.Uri };

export interface CreatedClass {
    /** What was written, by its path relative to the project's directory. */
    readonly files: readonly string[];
    /** The file to open: the implementation, else the interface. */
    readonly main: string;
}

const error = (e: unknown): string => (e instanceof Error ? e.message : String(e));

/** A folder relative to the project's directory, as an include names it; undefined on another drive. */
function projectPathOf(projectDirectory: string, folder: string): string | undefined {
    const relative = path.relative(projectDirectory, folder);
    return path.isAbsolute(relative) ? undefined : relative.split(path.sep).join("\\");
}

/** Asks for the folder that holds the folder of a new package. */
async function choosePackageFolder(projectDirectory: string, suggestion: string | undefined): Promise<string | undefined> {
    const candidates = [...new Set([suggestion, projectDirectory].filter((folder): folder is string => !!folder).map((folder) => path.resolve(folder)))];
    const pick = await vscode.window.showQuickPick(
        [
            ...candidates.map((folder) => ({ label: `$(folder) ${path.basename(folder) || folder}`, description: folder, folder })),
            { label: "$(folder-opened) Another folder…", folder: undefined as string | undefined }],
        { title: "Visual Prolog: new package", placeHolder: "The folder that holds the folder of the new package" },
    );
    if (!pick) {
        return undefined;
    }
    if (pick.folder) {
        return pick.folder;
    }
    const chosen = await vscode.window.showOpenDialog({
        title: "Visual Prolog: the folder that holds the folder of the new package",
        openLabel: "Create here",
        canSelectFolders: true,
        canSelectFiles: false,
        canSelectMany: false,
        defaultUri: vscode.Uri.file(projectDirectory),
    });
    return chosen?.[0].fsPath;
}

/**
 * Writes the files of a class and registers them in its package, in one edit. Nothing is written
 * when a file is already there; the reason is shown and undefined is returned.
 */
export async function createClass(project: vscode.Uri, name: string, kind: ClassKind, target: PackagePlan): Promise<CreatedClass | undefined> {
    const projectDirectory = path.dirname(project.fsPath);
    const plan = planClass(name, kind, target.directory);

    // Everything that is written, by its path relative to the project's directory.
    const writes: SourceFile[] = [...plan.files];
    if (target.created) {
        const ofKind = (source: SourceKind): string[] => plan.headerIncludes.filter((include) => include.kind === source).map((include) => include.file);
        writes.push(
            { file: target.header, content: newPackageHeaderText(target.pack, ofKind("class"), ofKind("interface"), ["pfc\\core.ph"]) },
            { file: target.pack, content: newPackText(target.header, plan.packIncludes, ["pfc\\core.ph"]) },
        );
    }
    const there = writes.filter((write) => fs.existsSync(path.resolve(projectDirectory, write.file)));
    if (there.length > 0) {
        void vscode.window.showErrorMessage(`Already there: ${there.map((write) => write.file).join(", ")}.`);
        return undefined;
    }

    // The files are read before anything is written, so that every position is the one of the file.
    const edit = new vscode.WorkspaceEdit();
    try {
        for (const write of writes) {
            edit.createFile(vscode.Uri.file(path.resolve(projectDirectory, write.file)), { contents: Buffer.from(write.content, "utf8"), overwrite: false });
        }
        if (target.created) {
            const document = await vscode.workspace.openTextDocument(project);
            putInsertion(edit, project, document, planItem(parseVipProject(document.getText()), target.pack));
        } else {
            for (const include of plan.headerIncludes) {
                await insertInclude(edit, target.header, include.kind, include.file);
            }
            for (const file of plan.packIncludes) {
                await insertInclude(edit, target.pack, "implementation", file);
            }
        }
    } catch (e) {
        void vscode.window.showErrorMessage(`The class cannot be registered: ${error(e)}`);
        return undefined;
    }
    if (!(await vscode.workspace.applyEdit(edit))) {
        void vscode.window.showErrorMessage(`The files of the class ${name} could not be written.`);
        return undefined;
    }
    const main = plan.files.find((file) => file.file.endsWith(".pro")) ?? plan.files[0];
    return { files: writes.map((write) => write.file), main: main.file };
}

export async function newClass(vip: VipWorkspace, argument?: unknown): Promise<void> {
    const project = await vip.projectFor(argument instanceof vscode.Uri ? argument : undefined);
    if (!project) {
        return;
    }
    const projectDirectory = path.dirname(project.fsPath);
    let parsed: VipProject;
    try {
        parsed = await vip.readProject(project);
    } catch (e) {
        void vscode.window.showErrorMessage(`'${path.basename(project.fsPath)}' is not a Visual Prolog project: ${error(e)}`);
        return;
    }

    const name = await vscode.window.showInputBox({
        title: "Visual Prolog: new class",
        prompt: "Name of the class; its files are named after it.",
        placeHolder: "myClass",
        validateInput: (value) => (isClassName(value) ? undefined : "A lowercase name — a letter, then letters, digits and _ — that is not a keyword."),
    });
    if (!name) {
        return;
    }
    const kindPick = await vscode.window.showQuickPick(CLASS_KINDS, { title: `New class ${name}`, placeHolder: "What to create", matchOnDetail: true });
    if (!kindPick) {
        return;
    }
    const kind: ClassKind = kindPick.classKind;

    // The package: a new one, or one of the project's — the one holding the current file is picked first.
    const active = vscode.window.activeTextEditor?.document.uri.fsPath;
    const packages = projectPacks(parsed)
        .map((file) => ({ file, path: resolveProjectPath(project.fsPath, file) }))
        .filter((entry) => fs.existsSync(entry.path));
    const nearest = packages.find((entry) => !!active && path.dirname(entry.path) === path.dirname(active))
        ?? packages.filter((entry) => !!active && !path.relative(path.dirname(entry.path), path.dirname(active)).startsWith("..")).sort((a, b) => a.path.length - b.path.length)[0];
    const choice = await vscode.window.showQuickPick(
        [
            { label: `$(add) New package "${name}"`, description: "a folder with name.pack and name.ph, listed in the project", fresh: true, picked: packages.length === 0 },
            ...packages.map((entry) => ({
                label: `$(file-submodule) ${entry.file}`,
                description: path.relative(projectDirectory, path.dirname(entry.path)) || ".",
                entry,
                picked: entry.path === nearest?.path,
            })),
        ],
        { title: `New class ${name}`, placeHolder: "The package the class belongs to", matchOnDescription: true },
    );
    if (!choice) {
        return;
    }
    let target: PackagePlan;
    if ("fresh" in choice) {
        const folder = await choosePackageFolder(projectDirectory, active && path.dirname(active));
        if (!folder) {
            return;
        }
        const parent = projectPathOf(projectDirectory, folder);
        if (parent === undefined) {
            void vscode.window.showErrorMessage("The package must be on the drive of the project file.");
            return;
        }
        const directory = projectPath(parent, name);
        target = { created: true, directory, pack: projectPath(directory, `${name}.pack`), header: projectPath(directory, `${name}.ph`) };
    } else {
        const { entry } = choice;
        target = { created: false, directory: projectPathOf(projectDirectory, path.dirname(entry.path)) ?? "", pack: vscode.Uri.file(entry.path), header: vscode.Uri.file(entry.path.replace(/\.pack$/i, ".ph")) };
    }
    const created = await createClass(project, name, kind, target);
    if (!created) {
        return;
    }
    await vscode.window.showTextDocument(vscode.Uri.file(path.resolve(projectDirectory, created.main)));
    if ((await vscode.window.showInformationMessage(`Class ${name} created in ${target.directory || "the folder of the project"}.`, "Build")) === "Build") {
        await vscode.commands.executeCommand("visualProlog.build");
    }
}

/** Adds to the edit what registers `file` in a package header or a package file. */
async function insertInclude(edit: vscode.WorkspaceEdit, target: vscode.Uri, kind: SourceKind, file: string): Promise<void> {
    const document = await vscode.workspace.openTextDocument(target);
    putInsertion(edit, target, document, planInclude(document.getText(), kind, file));
}

/** The insertion in the workspace edit, at the place it has in the document. */
function putInsertion(edit: vscode.WorkspaceEdit, uri: vscode.Uri, document: vscode.TextDocument, insertion: Insertion): void {
    const from = document.positionAt(insertion.offset);
    const range = new vscode.Range(from, document.positionAt(insertion.offset + (insertion.remove ?? 0)));
    if (range.isEmpty) {
        edit.insert(uri, range.start, insertion.text);
    } else {
        edit.replace(uri, range, insertion.text);
    }
}
