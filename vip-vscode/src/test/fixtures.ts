import * as fs from "fs";
import * as path from "path";

/**
 * The extension lives in a folder of a bigger repository; when that repository is there, its
 * Visual Prolog sources are the corpus of the tests.
 */

const ROOT = path.resolve(__dirname, "..", "..", "..");

/** The root of the repository the extension is part of, when it is. */
export function repoFolder(): string | undefined {
    return fs.existsSync(path.join(ROOT, "GigaChat-App", "gigaAgent", "gigaAgent.vipprj")) ? ROOT : undefined;
}

/** The reason a test on the repository's sources is skipped. */
export const noRepo = repoFolder() ? false : "the repository the extension is part of is not there";

/** The `.pro`, `.cl` and `.i` files below a folder, outside `node_modules` and `.git`. */
export function sources(folder: string): string[] {
    const found: string[] = [];
    const walk = (directory: string): void => {
        for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
            const full = path.join(directory, entry.name);
            if (entry.isDirectory()) {
                if (!["node_modules", ".git", ".vs"].includes(entry.name)) {
                    walk(full);
                }
            } else if (/\.(pro|cl|i)$/i.test(entry.name)) {
                found.push(full);
            }
        }
    };
    walk(folder);
    return found.sort();
}
