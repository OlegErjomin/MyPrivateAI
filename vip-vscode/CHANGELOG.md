# Change Log

## 0.1.2

- Debugging works with `vipDA.exe` again: the extension bridges VS Code's DAP framing to the adapter's `ContentLength:` framing and starts it through a PowerShell/.NET pipe helper, because the adapter cannot read Node's pipes.
- The launch request to `vipDA.exe` carries a camelCase `launchInfo` object (`executablePath`, `runArguments`, `startPath`, `projectFilename`, `debPath`, `dLLPath`, `idePID`) and `initialize` gets the installation's `appData\_Rules` folder as `clientID` — without it the adapter refuses to launch.
- The adapter's `initialized` event and its `touched` breakpoint event are normalized for VS Code; the empty `setBreakpoints` response is completed so breakpoints show as set.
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
