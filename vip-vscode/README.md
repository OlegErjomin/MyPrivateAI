# Visual Prolog for VS Code

Language support and toolchain integration for **Visual Prolog** (PDC, tested with 12.7) in VS Code: coloring, snippets, an outline, folding, building with `vipBuilder` and the problems in the Problems panel, running the program, navigation between the files of a class and a wizard that creates a class.

## What it gives you

**Language**

- Coloring for `.pro`, `.cl`, `.i`, `.ph` and `.pack` files: scopes and their sections, declarations, clause heads, literals — including the `@c … c` strings — nested block comments, directives and the doc-comment tags.
- Coloring for `.vipgrm` grammar files; `.vipprj` and `.vipsln` open as XML.
- Comment and bracket handling, indentation after `:-`, `if … then`, `do`, section keywords and the like, `shift+alt+a` block comments, `%` line comments.
- 27 snippets, among them: `implement`, `class`, `interface`, `predicates`, `pred`, `predv`, `ctor`, `prop`, `clauses`, `cl`, `fn`, `new`, `facts`, `factvar`, `domains`, `constants`, `if`, `foreach`, `try`, `match`, `obj`, `open`, `goal`, `inc`, `doc`.
- **Outline** and **breadcrumbs**: `namespace › implement › predicates › run`; every predicate, property, fact, domain, constant and clause is listed with its declaration.
- **Folding** of scopes, sections, declarations, clauses and the `if`, `foreach`, `try` and `match` statements.
- `#include @"…"` and `#requires @"…"` are links to the file, and path completion inside them; the files are looked up in the include directories of the project and in the installation.
- **Go to Counterpart File**, in the editor's context menu: `.cl ↔ .pro ↔ .i`, and from a class declaration to the interface it supports.

**Projects and the toolchain**

- **Build**, **Rebuild**, **Build for Platform…** and **Run** — in the command palette, on the editor title bar, and in the Explorer's context menu of a `.vipprj` file.
- Builds run as VS Code tasks of the type `visual-prolog`; the builder's errors and warnings go to the **Problems** panel with the file names in their real case, squiggles in the editors, each one listed once even when both platforms are built.
- **Run** builds the platform it runs and starts the program in a terminal in the project's directory, so it finds its `config.json`.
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

## Key bindings

| Keys | Command | When |
| --- | --- | --- |
| `ctrl+f5` | Visual Prolog: Run | a Visual Prolog file has focus |

## What it does not do

There is no language server: no completion of predicates, no hover, no go-to-definition across files, no compiler-grade diagnostics while typing. The structure comes from the text of each file; errors come from the builder when you build.

## Development

```cmd
npm install
npm run compile      :: TypeScript
npm test             :: node --test out/test/ — the logic and the grammars, without VS Code
npm run package      :: the .vsix
```

F5 starts the **Extension Development Host**. The grammar is `syntaxes/visual-prolog.tmLanguage.json`; the code that reads a file's structure is `src/structure.ts`, kept free of `vscode` so that it runs in plain Node.

`VIP_BUILD_TEST=1 npm test` also builds, with the real `vipBuilder`, a copy of `GigaChat-App\mcpServer` with classes made from the wizard's templates.
