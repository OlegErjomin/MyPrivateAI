#!/usr/bin/env node
"use strict";

/**
 * A Visual Prolog project from the IDE's project templates.
 *
 *     npx create-vip <name> [--template console|dll|service] [options]
 *
 * The templates are taken from the Visual Prolog installation, found the way the Visual Prolog
 * extension for VS Code finds it. With a terminal to ask on, a missing name or template is asked
 * for; without one, the name is required and the template is the console application.
 */

const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const readline = require("node:readline/promises");
const { stdin, stdout } = require("node:process");
const { findInstallation } = require("../lib/installation");
const { OFFERED, SHORT, codeName, parseRegistry, resolvePattern, scaffold } = require("../lib/templates");
const { extras, nextSteps } = require("../lib/extras");

const USAGE = `Usage: npx create-vip <name> [options]

  A Visual Prolog project from the IDE's project templates.

  <name>                   The project; also the name of its folder and of its project file.

Options:
  -t, --template <name>    console | dll | service, or any template the installation registers
                           (default: ask; without a terminal, console)
  -d, --dir <dir>          Where to create the folder (default: the current directory)
      --description <text> (default: the name)
      --author <text>      (default: git's user.name, else the Windows user)
      --company <text>     (default: none)
      --copyright <text>   (default: Copyright (c) <year> <company or author>)
      --prodir <dir>       The Visual Prolog to take the templates from: its ProDir, or its
                           vipBuilder.exe (default: found as the IDE's is; see below)
      --templates <dir>    A ProjectTemplates folder of your own
  -f, --force              Write into a folder that is not empty and is no project
      --list               List the templates the installation registers
  -h, --help               This text
  -v, --version

A project is not made in the folder of a Visual Prolog project, nor in a folder below one: a
project owns its folder and everything below it. Name a folder outside with --dir.

Where Visual Prolog is looked for: in --prodir or VIP_DIR; as the npm package
@pdc_vip/visual-prolog in this folder and its parents, then up to three levels below it; on the
PATH; where Windows associates .vipprj files with the IDE; in Program Files\\Visual Prolog ...`;

const OPTIONS = {
    "-t": "template", "--template": "template",
    "-d": "dir", "--dir": "dir",
    "--description": "description", "--author": "author", "--company": "company", "--copyright": "copyright",
    "--prodir": "prodir", "--templates": "templates",
    "-f": "force", "--force": "force",
    "-h": "help", "--help": "help",
    "-v": "version", "--version": "version",
    "--list": "list",
};
const FLAGS = new Set(["force", "help", "version", "list"]);

class UsageError extends Error {}

function parseArgs(argv) {
    const options = {};
    const positional = [];
    for (let i = 0; i < argv.length; i++) {
        const arg = argv[i];
        if (arg === "--") {
            continue; // the separator, which npx hands over in some of its forms
        }
        const eq = arg.startsWith("--") ? arg.indexOf("=") : -1;
        const name = eq > 0 ? arg.slice(0, eq) : arg;
        const key = OPTIONS[name];
        if (!key) {
            if (arg.startsWith("-") && arg !== "-") {
                throw new UsageError(`unknown option '${arg}'`);
            }
            positional.push(arg);
        } else if (FLAGS.has(key)) {
            options[key] = true;
        } else {
            const value = eq > 0 ? arg.slice(eq + 1) : argv[++i];
            if (value === undefined) {
                throw new UsageError(`'${name}' wants a value`);
            }
            options[key] = value;
        }
    }
    if (positional.length > 1) {
        throw new UsageError(`one name, not ${positional.length}`);
    }
    options.name = positional[0];
    return options;
}

/** What git knows the user as; nothing when it does not. */
function gitUserName() {
    try {
        return execFileSync("git", ["config", "user.name"], { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"], windowsHide: true }).trim() || undefined;
    } catch {
        return undefined;
    }
}

/** The templates the installation registers; the offered ones first, with their short names. */
function listTemplates(registry, templatesFolder) {
    console.log(`Templates in ${templatesFolder}`);
    for (const pattern of registry) {
        const short = SHORT[pattern.name];
        console.log(`  ${pattern.description}${short ? ` (${short})` : ""}  [${pattern.name}]  ${pattern.folder}`);
    }
}

/** Asks which template; `ask` answers the text of a line. Answers with the registered pattern. */
async function askTemplate(ask, registry) {
    const offered = OFFERED.map((name) => registry.find((pattern) => pattern.name === name)).filter(Boolean);
    console.log("Templates:");
    offered.forEach((pattern, index) => console.log(`  ${index + 1}) ${pattern.description}   (${SHORT[pattern.name]})`));
    for (;;) {
        const answer = (await ask("Template [1]: ")).trim();
        if (answer === "") {
            return offered[0];
        }
        const picked = /^\d+$/.test(answer) ? offered[Number(answer) - 1] : resolvePattern(registry, answer);
        if (picked) {
            return picked;
        }
        console.log(`  '${answer}' is not one of them: a number, a short name, or the name of a template the installation registers.`);
    }
}

/** The project the options name and the terminal supplies; the values the template is expanded with. */
async function projectOf(options, registry, ask) {
    let name = options.name;
    if (!name) {
        if (!ask) {
            throw new UsageError("a project name is wanted");
        }
        name = (await ask("Project name: ")).trim();
    }
    if (name === "") {
        throw new UsageError("the project name is empty");
    }
    if (/[\\/:*?"<>|]/.test(name)) {
        throw new UsageError(`'${name}' cannot name a folder`);
    }
    if (!/^[A-Za-z_]/.test(codeName(name))) {
        throw new UsageError(`'${name}' cannot name a class: a project name starts with a letter`);
    }

    let wanted = options.template;
    if (!wanted) {
        if (ask) {
            wanted = (await askTemplate(ask, registry)).name;
        } else {
            wanted = "console";
            console.log("No template named, and no terminal to ask on: the console application.");
        }
    }
    const pattern = resolvePattern(registry, wanted);
    if (!pattern) {
        throw new UsageError(`no template is named '${wanted}'; --list shows them`);
    }
    const author = options.author ?? gitUserName() ?? os.userInfo().username;
    const company = options.company ?? "";
    return {
        pattern,
        name,
        code: codeName(name),
        description: options.description ?? name,
        author,
        company,
        copyright: options.copyright ?? `Copyright (c) ${new Date().getFullYear()} ${company || author}`,
        target: path.resolve(options.dir ?? process.cwd(), name),
    };
}

/**
 * The terminal as the questions are asked on it: `ask` writes the question and answers the next
 * line. A line that arrives before its question — several answers pasted at once — waits its
 * turn; a terminal that closes leaves no question pending without an answer.
 */
function terminal() {
    const rl = readline.createInterface({ input: stdin, output: stdout });
    const lines = [];
    const waiting = [];
    rl.on("line", (line) => {
        const next = waiting.shift();
        if (next) {
            next.resolve(line);
        } else {
            lines.push(line);
        }
    });
    rl.on("close", () => waiting.splice(0).forEach((pending) => pending.reject(new UsageError("the input ended before the answer"))));
    return {
        ask(question) {
            return new Promise((resolve, reject) => {
                stdout.write(question);
                const line = lines.shift();
                if (line === undefined) {
                    waiting.push({ resolve, reject });
                } else {
                    resolve(line);
                }
            });
        },
        close: () => rl.close(),
    };
}

async function main() {
    let options;
    try {
        options = parseArgs(process.argv.slice(2));
    } catch (error) {
        if (!(error instanceof UsageError)) {
            throw error;
        }
        console.error(`${error.message}\n\n${USAGE}`);
        return 2;
    }
    if (options.version) {
        console.log(require("../package.json").version);
        return 0;
    }
    if (options.help) {
        console.log(USAGE);
        return 0;
    }

    // Where the templates come from: the installation's, or a folder of the user's own.
    const installation = options.templates ? undefined : findInstallation(options.prodir ?? process.env.VIP_DIR ?? "", [process.cwd()]);
    const templatesFolder = path.resolve(options.templates ?? installation?.templates ?? path.join("appData", "ProjectTemplates"));
    const registryFile = path.join(templatesFolder, "_order.dba");
    if (!fs.existsSync(registryFile)) {
        console.error(`Visual Prolog was not found: there are no project templates at '${templatesFolder}'.\n\nName the installation with --prodir <ProDir> or VIP_DIR, or a templates folder with --templates <dir>; --help says where else it is looked for.`);
        return 1;
    }
    const registry = parseRegistry(fs.readFileSync(registryFile, "utf8"));
    if (options.list) {
        listTemplates(registry, templatesFolder);
        return 0;
    }

    const tty = (!options.name || !options.template) && stdin.isTTY ? terminal() : undefined;
    try {
        const project = await projectOf(options, registry, tty?.ask);
        const { files, unknown } = scaffold({
            templateFolder: path.join(templatesFolder, project.pattern.folder),
            ...project,
            force: options.force,
        });
        const written = [...files, ...extras({ ...project, installation })];

        console.log(`${project.name} — ${project.pattern.description}, from the template '${project.pattern.folder}' of Visual Prolog${installation ? ` at ${installation.directory}` : ""}`);
        console.log(`  ${project.target}`);
        for (const file of written) {
            console.log(`    ${file}`);
        }
        if (unknown.length > 0) {
            console.log(`\nLeft as they are, no value known: ${unknown.join(", ")}`);
        }
        console.log("\nNext:");
        for (const step of nextSteps({ ...project, installation })) {
            console.log(`  ${step}`);
        }
        return 0;
    } finally {
        tty?.close();
    }
}

module.exports = { askTemplate, main, parseArgs, projectOf, terminal };

if (require.main === module) {
    main().then(
        (code) => process.exit(code),
        (error) => {
            console.error(error instanceof UsageError ? `${error.message}\n\n${USAGE}` : error.message);
            process.exit(1);
        },
    );
}
