import * as path from "path";
import { Insertion, lineEnding } from "./edit";
import { childOf, childrenOf, elementText, parseXml, XmlElement } from "./xml";

/**
 * A project file (`.vipprj`). The IDE keeps it as a `projectData-map` element whose attributes
 * name the directories and the kind of program, with the list of the files to build, the include
 * directories and one setting map per platform.
 */
export type Platform = "Win32" | "x64";

export const PLATFORMS: readonly Platform[] = ["Win32", "x64"];

export interface VipProjectTarget {
    /** The platform as the IDE names it: `Win32` or `x64`. */
    readonly name: string;
    readonly hidden: boolean;
    /** `Target.Machine`, `Target.DirPrefix`, ... */
    readonly settings: Readonly<Record<string, string>>;
}

export interface VipProjectItem {
    /** As written: `$(ProDir)` included. */
    readonly filename: string;
    readonly element: XmlElement;
}

export interface VipProject {
    /** The `projectData-map` element: description, rules, the directories, ... */
    readonly element: XmlElement;
    /** The document; the offsets of the elements are into it. */
    readonly text: string;
    readonly attributes: Readonly<Record<string, string>>;
    readonly includeDirectories: readonly string[];
    readonly items: readonly VipProjectItem[];
    readonly targets: readonly VipProjectTarget[];
}

export class VipProjectError extends Error {}

export function parseVipProject(text: string): VipProject {
    const root = parseXml(text);
    if (!root || root.name !== "projectData-map") {
        throw new VipProjectError(`Not a Visual Prolog project: the root element is ${root ? `<${root.name}>` : "missing"}, expected <projectData-map>.`);
    }
    const targetSet = root.children.find((child) => child.name === "setting-set" && child.attributes.key === "target");
    return {
        element: root,
        text,
        attributes: root.attributes,
        includeDirectories: childrenOf(root, "include_directory-list")
            .flatMap((list) => childrenOf(list, "include_directory").map((directory) => directory.text.trim()))
            .filter(Boolean),
        items: childrenOf(root, "item-set")
            .filter((set) => (set.attributes.key ?? "filename") === "filename")
            .flatMap((set) => childrenOf(set, "item-map").map((item) => ({ filename: item.attributes.filename ?? "", element: item }))),
        targets: (targetSet ? childrenOf(targetSet, "setting-map") : []).map((map) => ({
            name: map.attributes.target ?? "",
            hidden: map.attributes.hidden === "true",
            settings: Object.fromEntries(
                childrenOf(childOf(map, "var-list") ?? map, "var-map").map((variable) => [variable.attributes.name ?? "", variable.attributes.value ?? ""]),
            ),
        })),
    };
}

export function targetOf(project: VipProject, platform: string): VipProjectTarget | undefined {
    return project.targets.find((target) => target.name === platform);
}

/** The platforms the IDE builds: those with a target, hidden ones aside. */
export function buildablePlatforms(project: VipProject): string[] {
    return project.targets.filter((target) => !target.hidden).map((target) => target.name);
}

/** Replaces `$(name)` with its value; an unknown name stays as it is. */
export function expandVariables(text: string, variables: Readonly<Record<string, string>>): string {
    return text.replace(/\$\((\w+)\)/g, (whole: string, name: string) => (Object.prototype.hasOwnProperty.call(variables, name) ? variables[name] : whole));
}

/** The packs of the project itself: those that do not come from a `$(...)` variable, as written. */
export function projectPacks(project: VipProject): string[] {
    return project.items.map((item) => item.filename).filter((filename) => /\.pack$/i.test(filename) && !/\$\(/.test(filename));
}

/** An absolute path for a file named in a project: relative to the project's directory, `$(ProDir)` expanded. */
export function resolveProjectPath(projectFile: string, filename: string, proDir = ""): string {
    return path.resolve(path.dirname(projectFile), expandVariables(filename, { ProDir: proDir }));
}

const DIRECTORY = { final: ["final_directory", "exe"], intermediate: ["intermediate_directory", "obj"], debug: ["debug_directory", "deb"] } as const;

/**
 * The directory a platform's build puts its files in, relative to the project's directory. It is
 * the one the project names — `exe`, `obj`, `deb` by default — with the prefix of the platform's
 * target appended, `64` for x64.
 */
export function directoryOf(project: VipProject, kind: keyof typeof DIRECTORY, platform: string): string {
    const [attribute, fallback] = DIRECTORY[kind];
    return (project.attributes[attribute] || fallback) + (targetOf(project, platform)?.settings["Target.DirPrefix"] ?? "");
}

/** The program a platform's build produces: the project's name with `.exe`, or `.dll` for a DLL. */
export function outputFile(project: VipProject, projectFile: string, platform: string): string {
    const extension = project.attributes.rules === "DLL" ? ".dll" : ".exe";
    return path.resolve(path.dirname(projectFile), directoryOf(project, "final", platform), path.basename(projectFile, path.extname(projectFile)) + extension);
}

/** Where the debug information of a platform's build goes, absolute: the debug directory the debugger reads. */
export function debugDirectoryOf(project: VipProject, projectFile: string, platform: string): string {
    return path.resolve(path.dirname(projectFile), directoryOf(project, "debug", platform));
}

/**
 * Where a file goes in the project: after the last item of its list, on a line indented like the
 * items already there.
 */
export function planItem(project: VipProject, filename: string): Insertion {
    const set = project.element.children.find((child) => child.name === "item-set" && (child.attributes.key ?? "filename") === "filename");
    if (!set || set.closeStart < 0) {
        throw new VipProjectError("The project has no file list to add the file to.");
    }
    const entry = elementText("item-map", { filename });
    const eol = lineEnding(project.text);
    /** The whitespace in front of a tag. */
    const indentationOf = (element: XmlElement): string => project.text.slice(project.text.lastIndexOf("\n", element.start - 1) + 1, element.start);
    const last = set.children[set.children.length - 1];
    if (last) {
        return { offset: last.end, text: eol + indentationOf(last) + entry };
    }
    const indent = indentationOf(set) + "  ";
    if (set.closeStart === set.start) {
        // An empty list, `<item-set ... />`, gets the item and an end tag of its own.
        const slash = project.text.lastIndexOf("/>", set.openEnd);
        const from = /\s/.test(project.text[slash - 1] ?? "") ? slash - 1 : slash;
        return { offset: from, remove: slash + 2 - from, text: ">" + eol + indent + entry + eol + indentationOf(set) + "</item-set>" };
    }
    return { offset: set.openEnd, text: eol + indent + entry };
}
