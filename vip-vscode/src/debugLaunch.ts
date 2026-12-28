/**
 * The launch request as `vipDA.exe` reads it. The adapter is written in Visual Prolog, and its
 * launch arguments come from a struct in `debug\dapTypes`: the request's `arguments` carry a
 * `launchInfo` object whose fields are the struct's field names in camelCase —
 *
 *     executablePath    the debugged program
 *     runArguments      the program's command line, one string
 *     startPath         the program's working directory
 *     projectFilename   the .vipprj file
 *     debPath           the debug directory with the symbols
 *     dLLPath           the program when the project is a DLL
 *     idePID            the process of the IDE that attached; none for VS Code
 *
 * These names were read off the traffic the Visual Prolog IDE sends to the 12.7 `vipDA.exe`.
 */

/** The `launchInfo` object of the launch request. */
export interface LaunchInfo {
    readonly executablePath: string;
    readonly runArguments: string;
    readonly startPath: string;
    readonly projectFilename: string;
    readonly debPath: string;
    readonly dLLPath: string;
    readonly idePID: number;
}

/** Quotes one argument of a Windows command line, as the C runtime's `argv` parses it back. */
export function quoteArgument(argument: string): string {
    if (argument !== "" && !/[\s"]/.test(argument)) {
        return argument;
    }
    let quoted = '"';
    let backslashes = 0;
    for (const c of argument) {
        if (c === "\\") {
            backslashes++;
        } else if (c === '"') {
            quoted += "\\".repeat(backslashes * 2 + 1) + '"';
            backslashes = 0;
        } else {
            quoted += "\\".repeat(backslashes) + c;
            backslashes = 0;
        }
    }
    return quoted + "\\".repeat(backslashes * 2) + '"';
}

/** A command line from arguments: the inverse of `splitCommandLine` for what it produces. */
export function joinCommandLine(args: readonly string[]): string {
    return args.map(quoteArgument).join(" ");
}

/** The `launchInfo` `vipDA.exe` reads for a program. */
export function launchInfo(program: string, cwd: string, args: readonly string[], project: string, debugDirectory: string, isDll: boolean): LaunchInfo {
    return {
        executablePath: program,
        runArguments: joinCommandLine(args),
        startPath: cwd,
        projectFilename: project,
        debPath: debugDirectory,
        dLLPath: isDll ? program : "",
        idePID: 0,
    };
}
