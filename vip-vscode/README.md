# Visual Prolog for VS Code

Language support and toolchain integration for **Visual Prolog** (PDC, tested with 12.7) in VS Code: coloring, snippets, an outline, folding, go-to-definition, hover and completion over the project and the PFC, building with `vipBuilder` and the problems in the Problems panel, running the program, debugging through the Debug Adapter, navigation between the files of a class and a wizard that creates a class.

## What it gives you

**Language**

- Coloring for `.pro`, `.cl`, `.i`, `.ph` and `.pack` files: scopes and their sections, declarations, clause heads, literals — including the `@c … c` strings — nested block comments, directives and the doc-comment tags.
- Coloring for `.vipgrm` grammar files; `.vipprj` and `.vipsln` open as XML.
- Comment and bracket handling, indentation after `:-`, `if … then`, `do`, section keywords and the like, `shift+alt+a` block comments, `%` line comments.
- 27 snippets, among them: `implement`, `class`, `interface`, `predicates`, `pred`, `predv`, `ctor`, `prop`, `clauses`, `cl`, `fn`, `new`, `facts`, `factvar`, `domains`, `constants`, `if`, `foreach`, `try`, `match`, `obj`, `open`, `goal`, `inc`, `doc`.
- **Outline** and **breadcrumbs**: `namespace › implement › predicates › run`; every predicate, property, fact, domain, constant and clause is listed with its declaration.
- **Folding** of scopes, sections, declarations, clauses and the `if`, `foreach`, `try` and `match` statements.
- `#include @"…"` and `#requires @"…"` are links to the file, and path completion inside them; the files are looked up in the include directories of the project and in the installation.
- **Go to Definition** (`f12`) on a name: to the declaration, from a declaration to its clauses, from a clause back to its declaration. `class::pred` finds the member of that class, in the project or in the PFC; a bare name is looked for where Visual Prolog looks for it — in the scope, in what it supports and `open`s, in the namespaces opened — and by its arity.
- **Hover**: the declaration as written, its `% @short` / `% @detail` comment, and the file it is in.
- **Signature help** in a call: the parameters of every predicate of that name and arity, the one under the cursor highlighted.
- **Go to Symbol in Workspace** (`ctrl+t`): the classes and interfaces of the project and of the PFC by a subsequence of their names, and their members.
- **Completion**: after `scope::` the members of the scope, after `This:` the object members in reach, on a word the scopes so named and the members in reach. `:` and `\` trigger it; suggestions as you type follow `editor.quickSuggestions` — to have them in Visual Prolog files, set `"[visual-prolog]": {"editor.quickSuggestions": {"other": "on"}}`.
- **Go to Counterpart File**, in the editor's context menu: `.cl ↔ .pro ↔ .i`, and from a class declaration to the interface it supports.

The PFC and the sources of the project in work are indexed in the background once, the first time anything asks; the status bar says so while it lasts, and a request that comes before it is done waits for it.

**Projects and the toolchain**

- **Build**, **Rebuild**, **Build for Platform…** and **Run** — in the command palette, on the editor title bar, and in the Explorer's context menu of a `.vipprj` file.
- Builds run as VS Code tasks of the type `visual-prolog`; the builder's errors and warnings go to the **Problems** panel with the file names in their real case, squiggles in the editors, each one listed once even when both platforms are built.
- **Run** builds the platform it runs and starts the program in a terminal in the project's directory, so it finds its `config.json`.
- **Debug** builds the same way and starts a debug session of the program with the Debug Adapter of the installation: breakpoints, stepping and variables work as with any VS Code debugger (see [Debugging](#debugging)).
- **Select Project** when a workspace has several; the choice is remembered. Without a choice the commands take the project file they were invoked on, else the nearest one above the current file, else the only one.
- The status bar shows the project; the language status shows the installation.
- **Open Project in Visual Prolog IDE**, **Open Visual Prolog Help**.
- **New Class…**: a class with interface, with or without a constructor, a class without interface, or an interface alone. It writes the files the way this code base does, registers them in the package you pick — or in a package it creates and lists in the project — in one undoable edit, and offers to build.

## Requirements

- Visual Prolog 9 or later with `vipBuilder.exe`; tested with 12.7 (Build 1200 Step 7). The installation may be a plain folder or the npm package `@pdc_vip/visual-prolog`.
- The extension builds; it does not install Visual Prolog.

### Finding the installation

The builder is looked for in this order:

1. The setting `visualProlog.vipDir`.
2. A folder `node_modules\@pdc_vip\visual-prolog` in a workspace folder or any of its parents, or anywhere up to three levels below a workspace folder.
3. `vipBuilder` on the `PATH`.
4. The program Windows associates with `.vipprj` files.
5. `C:\VIP-*` and `%ProgramFiles%\Visual Prolog*`.

When nothing is found, a message offers **Locate…** (pick `vipBuilder.exe`; the folder is kept in the user settings) and **Open Settings**. When `vipDir` names a folder that holds no builder, that is what the message says.

## Settings

| Setting | Default | Meaning |
| --- | --- | --- |
| `visualProlog.vipDir` | `""` | The installation, the folder with `bin64\vipBuilder.exe`. Empty: look for it. |
| `visualProlog.build.platform` | `"all"` | What **Build**, **Rebuild** and the tasks build: `all` (Win32 first, then x64), `Win32` or `x64`. |
| `visualProlog.build.builderArguments` | `[]` | Extra arguments for the builder, e.g. `["/numberofprocess", "4"]`. |
| `visualProlog.run.platform` | `"auto"` | What **Run** builds and starts: `Win32`, `x64`, or `auto` — the build platform when it names one, else the platform whose program is already there, Win32 before x64. |
| `visualProlog.run.arguments` | `""` | Arguments of the program **Run** starts. |
| `visualProlog.debug.adapter` | `""` | The Debug Adapter: its executable, a folder to look in, or a command line. Empty: look in the installation for `vipDA.exe` — `bin` for a Win32 program, `bin64` for an x64 one, then the other — or failing that an `.exe` whose name speaks of debugging and an adapter. |
| `visualProlog.debug.builderArguments` | `[]` | Extra arguments for `vipBuilder` when a debug session builds the project. |
| `visualProlog.debug.arguments` | `""` | Arguments of the program a debug session starts when its configuration names none; split as a command line. |
| `visualProlog.exclude` | `["**/node_modules/**"]` | Folders that are not searched for `.vipprj` files. |

## Tasks

`Tasks: Run Task` lists a build and a rebuild for every project of the workspace. A task of your own in `tasks.json` looks like this:

```json
{
  "label": "build agent (Win32)",
  "type": "visual-prolog",
  "project": "GigaChat-App/gigaAgent/gigaAgent.vipprj",
  "target": "build",
  "platform": "Win32",
  "args": ["/numberofprocess", "4"]
}
```

`project` is absolute or relative to the task's folder; `${workspaceFolder}` works. The task's own terminal collects the problems, so it needs no problem matcher. A `shell` or `process` task that runs `vipBuilder.exe` directly can use the matcher `visual-prolog`:

```json
{
  "label": "build agent",
  "type": "process",
  "command": "C:/VIP/pack/node_modules/@pdc_vip/visual-prolog/bin64/vipBuilder.exe",
  "args": ["${workspaceFolder}/GigaChat-App/gigaAgent/gigaAgent.vipprj"],
  "problemMatcher": ["visual-prolog"]
}
```

## Debugging

Since version 11 Visual Prolog debugs through a **Debug Adapter**: a separate program of the installation that connects to the debugged process and speaks the Debug Adapter Protocol. VS Code speaks that protocol too, so the extension starts the adapter of the installation and hands it the session: the project, the platform, the program, its working directory and arguments, and the debug directory with the symbols.

- **Debug** — in the command palette, on the editor title bar, and in the Explorer's context menu of a `.vipprj` file — builds the platform it debugs and starts the session. No `launch.json` is needed; F5 in a Visual Prolog file asks for the project to debug when there is none.
- The adapter is `vipDA.exe` of the installation, matched to the bitness of the program: `bin\vipDA.exe` (32-bit) for a Win32 program, `bin64\vipDA.exe` (64-bit) for an x64 one. The 64-bit adapter stops a Win32 program with a WOW64 exception and never hits a breakpoint. The search also takes an `.exe` whose name tells of debugging and an adapter; if your installation names it differently, set `visualProlog.debug.adapter` to the executable, to a folder, or to a command line.
- Building is the default before debugging and can be turned off in the configuration; the build is a task of the usual kind, so its problems appear in the Problems panel, and a failed build does not start the session.
- `vipDA.exe` is close to the protocol but not quite: it frames messages with Visual Prolog's `ContentLength:` header (not DAP's `Content-Length:`), wants the launch data as a camelCase `launchInfo` object, wants the installation's `appData\_Rules` folder in `initialize`, and cannot read the pipes Node creates for a child process. The extension's bridge translates the framing and the messages and starts the adapter through a small PowerShell helper (`resources/vipDapPipe.ps1`) with .NET's pipes.
- The debugged program runs in its own console window, as a Windows Terminal window titled with the program's path, so its output and input work there; `"adapterArguments": ["/nopresent"]` hides that window and the program's output with it.
- What passes between VS Code and the adapter is logged in the Output panel under **Visual Prolog**: the DAP messages and the adapter's exit code, which is the first place to look when a session does not start or breakpoints stay hollow.
- Breakpoints are set in `.pro`, `.cl`, `.i`, `.ph` and `.pack` files; the extension contributes the `visual-prolog` language to VS Code's breakpoint support, and the bridge completes the adapter's empty `setBreakpoints` responses so VS Code shows the breakpoints as set.

A configuration of your own in `launch.json` — **Run and Debug → create a launch.json file → Visual Prolog** — looks like this; every field but the type and the request may be left out:

```json
{
  "type": "visual-prolog",
  "request": "launch",
  "name": "Debug gigaAgent",
  "project": "${workspaceFolder}/gigaAgent/gigaAgent.vipprj",
  "platform": "auto",
  "args": ["--verbose"],
  "build": true
}
```

| Field | Default | Meaning |
| --- | --- | --- |
| `project` | the project of the active file, else the selected one | The `.vipprj` file to debug. |
| `platform` | `"auto"` | `Win32`, `x64` or `auto` — the build setting when it names one, else the platform whose program is already there. |
| `program` | the program the project builds | The program to debug. |
| `cwd` | the directory of the program | Working directory of the program, where its `config.json` is. |
| `args` | `[]`, or `visualProlog.debug.arguments` | Arguments of the program; a string is split as a command line. |
| `build` | `true` | Build the project before debugging. |
| `debugDirectory` | `deb`, `deb64` for x64 | Where the debug information is. |
| `adapter` | `visualProlog.debug.adapter`, else the adapter found | The Debug Adapter to start. |
| `adapterArguments` | `[]` | Extra arguments for the Debug Adapter, e.g. `["/nopresent"]` to hide the program's console window. |

## Key bindings

| Keys | Command | When |
| --- | --- | --- |
| `ctrl+f5` | Visual Prolog: Run | a Visual Prolog file has focus |

## What it does not do

There is no language server: names are resolved by name, from the declarations of the project's files and of the PFC, and the type of an expression is not inferred. A member through some object (`Stream:close`) is not found; one through `This` or a scope's name (`stdio::errorStream`) is. There are no diagnostics while typing: errors come from the builder when you build.

## Development

```cmd
npm install
npm run compile      :: TypeScript
npm test             :: node --test out/test/ — the logic and the grammars, without VS Code
npm run test:host    :: the navigation features in a real VS Code, on ..\GigaChat-App
npm run package      :: the .vsix
```

F5 starts the **Extension Development Host**. The grammar is `syntaxes/visual-prolog.tmLanguage.json`; the code that reads a file's structure is `src/structure.ts`, kept free of `vscode` so that it runs in plain Node. The navigation is three such modules — `src/declarations.ts` reads a file's declarations, `src/symbolIndex.ts` indexes them and resolves names, `src/useSite.ts` reads the name at a cursor — and `src/navigation.ts` wires them to VS Code.

`npm run test:host` starts VS Code with the extension under development, a profile of its own and `..\GigaChat-App` open, and asks the providers for definitions, hovers, signature help, workspace symbols and completion on the agent's sources, as the editor does.

`VIP_BUILD_TEST=1 npm test` also builds, with the real `vipBuilder`, a copy of `GigaChat-App\mcpServer` with classes made from the wizard's templates.

`npm test` also runs the bridge against a scripted adapter through the real `vipDapPipe.ps1` and the adapter's framing. `VIP_DEBUG_TEST=1 npm test` additionally builds a small console program and, for each platform, debugs it with the installation's `vipDA.exe`: three stops at a breakpoint, each with its thread, call stack and a variable, then on to the end. The program's console window shows.
