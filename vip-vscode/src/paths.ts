import * as path from "path";

/** Paths, compared the way Windows compares them, and the globs of the settings. */

/** Whether two paths name the same file or folder. */
export const samePath = (a: string, b: string): boolean => path.resolve(a).toLowerCase() === path.resolve(b).toLowerCase();

/** Whether `folder` is `file` or one of the folders above it. */
export function contains(folder: string, file: string): boolean {
    const relative = path.relative(folder, file);
    return relative === "" || (!relative.startsWith("..") && !path.isAbsolute(relative));
}

/**
 * The regular expression of a glob with `**`, `*` and `?`, for paths with forward slashes that
 * are relative to the folder of their workspace — the way VS Code matches them.
 */
export function globRegExp(glob: string): RegExp {
    let source = "";
    for (let i = 0; i < glob.length; i++) {
        const c = glob[i];
        if (c === "*" && glob[i + 1] === "*") {
            if (glob[i + 2] === "/") {
                source += "(?:[^/]+/)*"; // `**/`: any number of folders, none included
                i += 2;
            } else {
                source += ".*";
                i += 1;
            }
        } else if (c === "*") {
            source += "[^/]*";
        } else if (c === "?") {
            source += "[^/]";
        } else {
            source += c.replace(/[.+^${}()|[\]\\]/g, "\\$&");
        }
    }
    return new RegExp(`^${source}$`, "i");
}
