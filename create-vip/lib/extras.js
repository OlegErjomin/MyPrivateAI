"use strict";

/**
 * What a new project needs beside the files of its template: a README that says how to build and
 * run it, and a `.gitignore` of what the builder puts beside it.
 */

const fs = require("node:fs");
const path = require("node:path");

/** Where the builder works: the directories of Win32, and the same with `64` for x64. */
const OUTPUTS = ["obj", "exe", "deb", "Lib"];

/** The short names of the offered templates, by registered name. */
const SHORT = { "Console application": "console", "DLL": "dll", "Windows Service": "service" };

const quote = (text) => (/\s/.test(text) ? `"${text}"` : text);

/** What the offered templates make of a project: the section of its README, and what to run. */
const KINDS = {
    console: {
        section: (name) => [
            "## Run",
            "",
            `The program is \`exe64\\${name}.exe\` for x64 and \`exe\\${name}.exe\` for Win32, each with the runtime DLLs the builder puts beside it. It takes the options defined in \`main.pro\`; \`-help\` lists them.`,
        ],
        run: (name) => `exe64\\${name}.exe -help`,
    },
    dll: {
        section: (name) => [
            "## The DLL",
            "",
            `The DLL is \`exe64\\${name}.dll\` for x64 and \`exe\\${name}.dll\` for Win32; the library a program links to is \`Lib64\\${name}.lib\` or \`Lib\\${name}.lib\`. What the DLL offers is declared in \`export.cl\` and defined in \`export.pro\`: a predicate there with \`language … as "name"\` is exported under that name. \`main.pro\` holds what happens when the DLL is loaded and when it is unloaded.`,
        ],
        run: () => undefined,
    },
    service: {
        section: (name, code) => [
            "## The service",
            "",
            `The service is the class of \`${code}\\${code}.cl\`: \`run/0\` is its work cycle, \`configurator/1\` sets what the Services control panel shows of it. It is hosted by \`exe64\\${name}.exe\` for x64 and \`exe\\${name}.exe\` for Win32, which take these options:`,
            "",
            "```cmd",
            `${name}.exe -install      :: installs the service; as Administrator`,
            `${name}.exe -uninstall    :: removes the service; as Administrator`,
            "```",
            "",
            `Started by Windows, the host runs the service and logs to the Windows event log, under the source \`visualprolog.${code}\`.`,
        ],
        run: (name) => `exe64\\${name}.exe -install      :: as Administrator; -uninstall removes the service`,
    },
};

const kindOf = (pattern) => KINDS[SHORT[pattern.name]];

/** The builder of the installation as a command runs it; `vipBuilder` when the installation is not known. */
const builderOf = (installation) => (installation ? quote(installation.builder) : "vipBuilder");

/** The README of the project: what it is, how it is built, and what to do with what is built. */
function readme({ pattern, name, code, description, installation }) {
    const kind = kindOf(pattern);
    const lines = [
        `# ${name}`,
        "",
        description,
        "",
        `A Visual Prolog ${(pattern.description ?? pattern.name).toLowerCase()}, made from the IDE's project template with \`create-vip\`.`,
        "",
        "## Build",
        "",
        "```cmd",
        `${builderOf(installation)} ${name}.vipprj /build`,
        "```",
        "",
        "builds Win32 and x64; `/platform:Win32` or `/platform:x64` builds one of them. In VS Code with the Visual Prolog extension, **Build**, **Run** and **Debug** in the command palette do the same.",
        "",
        ...(kind ? kind.section(name, code) : []),
        "",
    ];
    return lines.join("\n");
}

/** What the builder writes: the output directories of both platforms. */
function gitignore() {
    return ["# What vipBuilder puts here", ...OUTPUTS.flatMap((directory) => [`${directory}/`, `${directory}64/`]), ""].join("\n");
}

/** Writes both into the project; answers their names. */
function extras(project) {
    const files = [["README.md", readme(project)], [".gitignore", gitignore()]];
    for (const [name, text] of files) {
        fs.writeFileSync(path.join(project.target, name), text);
    }
    return files.map(([name]) => name);
}

/** What to do next, one line each, for the terminal. */
function nextSteps({ pattern, name, target, installation }) {
    const kind = kindOf(pattern);
    const run = kind?.run(name);
    return [`cd ${quote(target)}`, `${builderOf(installation)} ${name}.vipprj /build`, ...(run ? [run] : [])];
}

module.exports = { extras, gitignore, nextSteps, readme };
