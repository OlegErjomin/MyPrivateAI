import * as fs from "fs";
import { buildablePlatforms, outputFile, VipProject } from "./vipProject";

/**
 * The platform **Run** and **Debug** start: the setting — `Win32`, `x64` or `auto` — else the one
 * of the build setting when it names a platform the project builds, else the one whose program is
 * already there, Win32 before x64.
 */
export function runPlatform(project: VipProject, projectFile: string, setting: string, buildSetting: string): string {
    const buildable = buildablePlatforms(project);
    if (setting !== "auto") {
        return setting;
    }
    if (buildSetting !== "all" && buildable.includes(buildSetting)) {
        return buildSetting;
    }
    return buildable.find((platform) => fs.existsSync(outputFile(project, projectFile, platform))) ?? buildable[0] ?? "Win32";
}
