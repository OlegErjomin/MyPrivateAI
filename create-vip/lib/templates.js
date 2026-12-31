"use strict";

/**
 * The IDE's project templates, expanded the way the IDE's project wizard expands them.
 *
 * `ProjectTemplates\_order.dba` registers them, one fact per template:
 *
 *     pattern("Windows Service", "windowsService", "Windows Service").
 *
 * — the name the project file's `pattern` attribute gets, the folder of the template, and a
 * description. A template is a folder of files; in the files' names, and in the contents of text
 * files, a variable in `$$(…)` stands for a value of the new project. The names are matched
 * without regard to case, as the IDE's template expander does (`project.name` in the service
 * template, `Project.name` in the others):
 *
 *     $$(Project.name)         the name; the folder's and the project file's too
 *     $$(Project.name~c)       the name as an identifier: all that is not a letter, a digit or
 *                              an underscore goes — for a name that is an identifier, itself
 *     $$(Project.description)  $$(Project.author)  $$(Project.company)  $$(Project.copyright)
 *     $$(Project.pattern)      the registered name of the template
 *
 * A `.cl`, `.pro` or `.i` file gets the copyright as its first line, a comment, as the IDE writes
 * it. In a project, version or manifest file the values are escaped as XML.
 */

const fs = require("node:fs");
const path = require("node:path");

/** The templates offered to choose from; any registered one can be named with `--template`. */
const OFFERED = ["Console application", "DLL", "Windows Service"];

/** Short names for the offered ones, and the other way round. */
const ALIASES = { console: "Console application", dll: "DLL", service: "Windows Service" };
const SHORT = Object.fromEntries(Object.entries(ALIASES).map(([alias, name]) => [name, alias]));

const VARIABLE = /\$\$\(\s*([A-Za-z]+)\s*\.\s*([A-Za-z]+)\s*(~[A-Za-z]+)?\s*\)/g;
const XML = new Set([".vipprj", ".version", ".manifest"]);
const COMMENTED = new Set([".cl", ".pro", ".i"]);

const normalize = (text) => text.trim().toLowerCase().replace(/[\s_-]+/g, "");

/** A Prolog string as the registry writes it: `\\` and `\"` stand for themselves. */
const unescape = (text) => text.replace(/\\(["\\])/g, "$1");

/** The `pattern(…)` facts of `_order.dba`, in order. */
function parseRegistry(text) {
    const patterns = [];
    for (const line of text.split(/\r?\n/)) {
        const m = /^\s*pattern\("((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"\)\.?\s*$/.exec(line);
        if (m) {
            patterns.push({ name: unescape(m[1]), folder: unescape(m[2]), description: unescape(m[3]) });
        }
    }
    return patterns;
}

/** The registered pattern asked for: a short name, the registered name or the folder, in any case. */
function resolvePattern(registry, wanted) {
    const key = normalize(wanted);
    const named = registry.find((pattern) => normalize(pattern.name) === key || normalize(pattern.folder) === key);
    if (named) {
        return named;
    }
    const alias = ALIASES[key];
    return alias ? registry.find((pattern) => pattern.name === alias) : undefined;
}

/** The name as an identifier, the IDE's `~c`: what is not a letter, a digit or an underscore goes. */
const codeName = (name) => name.replace(/[^A-Za-z0-9_]/g, "");

const escapeXml = (text) => text.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&apos;" })[c]);

/** The values of a new project as the variables stand for them, by lower-case name; `xml` escapes them for an XML file. */
function valuesOf(project, xml = false) {
    const put = (value) => (xml ? escapeXml(value) : value);
    return {
        "project.name": put(project.name),
        "project.name~c": put(codeName(project.name)),
        "project.description": put(project.description),
        "project.author": put(project.author),
        "project.company": put(project.company),
        "project.copyright": put(project.copyright),
        "project.pattern": put(project.pattern.name),
    };
}

/** The text with the variables replaced; one that is not known stays, and is added to `unknown`. */
function expand(text, values, unknown = new Set()) {
    return text.replace(VARIABLE, (whole, domain, key, modifier) => {
        const value = values[(domain + "." + key + (modifier ?? "")).toLowerCase()];
        if (value === undefined) {
            unknown.add(whole);
            return whole;
        }
        return value;
    });
}

/** The copyright as the first line of a source file, in the file's own encoding and line endings. */
function withCopyright(text, copyright) {
    const bom = text.startsWith("\uFEFF") ? "\uFEFF" : "";
    const body = text.slice(bom.length);
    if (copyright === "" || body.startsWith("%")) {
        return text; // no copyright, or a header of the template's own
    }
    const eol = body.includes("\r\n") ? "\r\n" : "\n";
    return `${bom}% ${copyright}${eol}${eol}${body}`;
}

/** The files below `folder`, in a stable order. */
function filesUnder(folder) {
    const found = [];
    const walk = (directory) => {
        for (const entry of fs.readdirSync(directory, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
            const full = path.join(directory, entry.name);
            if (entry.isDirectory()) {
                walk(full);
            } else if (entry.isFile()) {
                found.push(full);
            }
        }
    };
    walk(folder);
    return found;
}

/**
 * The project file of the Visual Prolog project that `folder` belongs to: one in `folder` itself,
 * or in a folder above it — a project owns its folder and everything below it. Nothing when the
 * folder is outside every project.
 */
function projectAround(folder) {
    for (let current = path.resolve(folder); ; current = path.dirname(current)) {
        let names;
        try {
            names = fs.readdirSync(current);
        } catch {
            names = []; // not there yet, or not to be listed: nothing of a project in it
        }
        const project = names.find((name) => /\.vipprj$/i.test(name));
        if (project) {
            return path.join(current, project);
        }
        if (path.dirname(current) === current) {
            return undefined;
        }
    }
}

/**
 * Creates a project from a template folder: every file is copied, its path and — unless it is
 * binary — its contents expanded. The target is to be new or empty, unless `force`, and outside
 * every other project: a project is not made in the folder of one, nor inside it. Answers the
 * files written, relative to the target, and the variables the template uses that are not known.
 */
function scaffold({ templateFolder, pattern, name, description, author, company, copyright, target, force = false }) {
    if (!fs.existsSync(templateFolder)) {
        throw new Error(`the template folder '${templateFolder}' is not there`);
    }
    const around = projectAround(target);
    if (around && path.dirname(around) === path.resolve(target)) {
        throw new Error(`'${target}' is the folder of the Visual Prolog project '${around}' already: a new project is not made in it.`);
    }
    if (around) {
        throw new Error(`'${target}' would be inside the folder of the Visual Prolog project '${around}': a new project is not made inside another project's folder.`);
    }
    if (fs.existsSync(target) && !force && fs.readdirSync(target).length > 0) {
        throw new Error(`'${target}' is not empty; --force writes into it`);
    }
    const project = { pattern, name, description, author, company, copyright };
    const plain = valuesOf(project);
    const xml = valuesOf(project, true);
    const unknown = new Set();
    const files = [];
    for (const source of filesUnder(templateFolder)) {
        const relative = path.relative(templateFolder, source);
        const parts = relative.split(path.sep).map((part) => expand(part, plain, unknown));
        const destination = path.join(target, ...parts);
        fs.mkdirSync(path.dirname(destination), { recursive: true });
        const data = fs.readFileSync(source);
        const extension = path.extname(source).toLowerCase();
        if (extension === ".ico" || data.includes(0)) {
            fs.writeFileSync(destination, data);
        } else {
            let text = expand(data.toString("utf8"), XML.has(extension) ? xml : plain, unknown);
            if (COMMENTED.has(extension)) {
                text = withCopyright(text, copyright);
            }
            fs.writeFileSync(destination, text, "utf8");
        }
        files.push(path.relative(target, destination));
    }
    return { files, unknown: [...unknown] };
}

module.exports = { OFFERED, SHORT, codeName, expand, parseRegistry, projectAround, resolvePattern, scaffold, valuesOf, withCopyright };
