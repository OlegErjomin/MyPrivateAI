# Change Log

## 0.1.3

- **Go to Definition** on a name: to its declaration, from a declaration to its clauses and back; `class::pred` is found in the project's packages and in the PFC, a bare name where Visual Prolog looks for it. **Hover** shows the declaration as written, its comment and its file; **signature help** in a call; **Go to Symbol in Workspace** over the project and the PFC; completion after `scope::`, after `This:` and on a word.
- The PFC and the sources of the project in work are indexed in the background, once; the status bar says so while it lasts.

## 0.1.2

- The adapter is picked to match the program's bitness: a Win32 program gets `bin\vipDA.exe`, an x64 program `bin64\vipDA.exe`. The 64-bit adapter on a Win32 program stopped with a WOW64 exception and never hit a breakpoint.
- The program's working directory defaults to the directory of the program itself, where its `config.json` is, as the Visual Prolog IDE starts it.
- The debugged program's console is shown in its own terminal window again: the adapter is started without `/nopresent`, which had hidden the window and with it the program's output.
- Text the adapter writes outside a DAP frame is passed on to VS Code as program output.
- Blank lines in that output are kept, and output right before a frame that arrives in parts is passed once.
- Debugging works with `vipDA.exe` again: the extension bridges VS Code's DAP framing to the adapter's `ContentLength:` framing and starts it through a PowerShell/.NET pipe helper, because the adapter cannot read Node's pipes.
- The launch request to `vipDA.exe` carries a camelCase `launchInfo` object (`executablePath`, `runArguments`, `startPath`, `projectFilename`, `debPath`, `dLLPath`, `idePID`) and `initialize` gets the installation's `appData\_Rules` folder as `clientID` — without it the adapter refuses to launch.
- The adapter's `initialized` event and its `touched` breakpoint event are normalized for VS Code; the empty `setBreakpoints` response is completed so breakpoints show as set.
- Messages to VS Code carry one increasing `seq`, so a synthesized request never leaves an adapter message out of order.
- The `threads` response gets the protocol's `id` on every thread (`vipDA.exe` sends only `threadId`): VS Code can now find the stopped thread, shows the paused location and call stack, and Continue, stepping and stack traces reach the adapter with the thread id it needs.
- Every DAP request and response, with its arguments, is logged in the Output panel's **Visual Prolog** log.
- Breakpoints are contributed for the `visual-prolog` language.
- The Debug Adapter Protocol traffic and the adapter's exit code are logged in the Output panel's **Visual Prolog** log.
- `vipDA.exe` is the first adapter name looked for.

## 0.1.1

- Debugging through the Debug Adapter of the installation, with the `visual-prolog` debugger type: breakpoints, stepping and variables in VS Code.
- **Debug** command: builds the platform it debugs and starts the session; a `launch.json` is optional.
- Settings `visualProlog.debug.adapter`, `visualProlog.debug.builderArguments` and `visualProlog.debug.arguments`.

## 0.1.0

First release.

- Coloring for Visual Prolog sources (`.pro`, `.cl`, `.i`, `.ph`, `.pack`) and for grammar files (`.vipgrm`); project and solution files open as XML.
- Comment handling, indentation, snippets.
- Outline, breadcrumbs and folding from the structure of a file.
- Include links and path completion for `#include @"…"` and `#requires @"…"`.
- Build, rebuild, build for a platform and run with `vipBuilder`, as commands and as tasks; the builder's problems in the Problems panel.
- Discovery of the installation — a folder or the npm package `@pdc_vip/visual-prolog` — or the `visualProlog.vipDir` setting.
- Go to the counterpart file of a class; open the project in the Visual Prolog IDE; open the help.
- New Class…: the source files of a class, registered in a package of the project or in a new one.
