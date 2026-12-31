# AGENTS.md

## Repo shape
- Independent Windows Visual Prolog (PDC / BestProlog) projects; no root build, workspace, or package manager.
- `GigaChat-App/` is the active app: `gigaAgent` (32-bit console client), `gigaChatDesktop` (window client with the transcript in a WebView2 control, built on the packages of `gigaAgent`) and `mcpServer` (64-bit MCP stdio server with a 1C COM tool).
- `VIP-Ollama/`, `TestCOM/`, and `Python Exercises/` are separate experiments.
- `vip-vscode/` is the VS Code extension for Visual Prolog (TypeScript, with its own `package.json`, `npm run compile` and `npm test`): coloring, outline and folding, `vipBuilder` tasks that put the builder's problems in the Problems panel, and a New Class wizard. `vip-vscode/README.md` has the rest.
- `create-vip/` is the npm package behind `npx create-vip <name> --template console|dll|service`: it scaffolds a Visual Prolog project from the installation's `appData\ProjectTemplates`, expanded as the IDE's project wizard expands them. Plain Node, no dependencies; `npm test` there (`VIP_BUILD_TEST=1` also builds one project of each kind). `create-vip/README.md` has the rest.
- Load the repo-local `visual-prolog` skill (`skills/visual-prolog/SKILL.md`) before editing `.pro`/`.cl`/`.i`/`.pack`.

## Build and run
Run from each project directory; the target comes from the project.
```cmd
cd GigaChat-App\gigaAgent
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaAgent.vipprj /build

cd ..\mcpServer
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe mcpServer.vipprj /build

cd ..\gigaChatDesktop
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaChatDesktop.vipprj /build
```
- `vipBuilder /build` without `/platform` builds both targets of a project, Win32 first and then x64. `gigaAgent` is used as Win32 → `gigaAgent\exe\gigaAgent.exe`; `mcpServer` is x64 → `mcpServer\exe64\mcpServer.exe`; `gigaChatDesktop` as either → `gigaChatDesktop\exe\` or `exe64\`.
- `vipBuilder /build` recompiles a package only when its `.pack` is newer than its object: after editing a `.pro`/`.cl`/`.i`/`.ph` touch the `.pack` (or use `/rebuild`), otherwise it prints `No changes.` and keeps the old exe.
- `GIGACODE.md` is an overview that lags behind in details; trust the `.vipprj`, `.env`, `main.pack`, and source.
- `gigaAgent.exe` and `gigaChatDesktop.exe` read the same `config.json` from the working directory; `-config <path>` overrides. `mcp.json` is a separate client config for the same server. The config also carries the agent's `diagnostic` flag and the optional `onec` connection parameters (see `GigaChat-App\AGENTS.md`).
- No test suite. Verify by building plus the stdio smoke test below.

## Module wiring
- `.vipprj` lists PFC packs and the project's `main.pack`, not individual `.pro` files.
- `main.pack` is the real module list: `#include @"pfc\...\x.ph"` for dependencies, `#include @"x.pro"` for implementations. `mcpServer` includes all its classes there; `gigaAgent` has one `.pack` per subfolder required from `main.pack`.
- Adding a class means creating `.cl` (plus `.i` if public) and `.pro`, then adding the `.pro` to the owning `.pack`; editing only the `.vipprj` does nothing.

## MCP server
- stdio framing is newline-delimited JSON, one message per line — not LSP `Content-Length` headers. Responses must stay on one line.
- Requests are processed serially: the loop blocks on `Future:getResult()`. Every request produces exactly one response line; an exception raised while handling one is written with its full dump to `mcpServer.log` and answered with a JSON-RPC `Internal error` (see "Log files and errors" in `GigaChat-App\AGENTS.md`).
- Smoke test:
```powershell
'{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' |
  & GigaChat-App\mcpServer\exe64\mcpServer.exe
```
- Tool descriptors and handlers are in `mcpServer\mcpTools.pro`; `onec_connect` is in `mcpServer\onecConnection.pro`, `onec_query` in `mcpServer\onecQuery.pro`.
- The 1C connection is established by the `onec_connect` tool (`connection_string`, `usr`, `pwd`) and cached for the life of the server process. `gigaAgent` sends it at session start from the `onec` section of `config.json`, so the model never sees the credentials.

## COM and 1C
- `console::runUtf8` already initializes COM as STA (`mainExe::run(..., exe_api::ole)`); the extra `coInitializeEx` in `mcpServer\main.pro` is redundant. `async::submit` pool threads also default to `exe_api::ole`, so each request gets COM on its own STA thread.
- COM objects belong to the thread that created them, and requests run on different pool threads. So the cached 1C connection has one dedicated STA thread in `onecConnection`: it creates the connection, runs every job for `onec_connect`/`onec_query`, and releases it when stdin closes. Never touch a COM object on a request thread.
- `mcpServer` is x64 and uses `V83.COMConnector`; a 32-bit-only 1C install will not register that class for it (`REGDB_E_CLASSNOTREG`).

## Secrets and git
- `GigaChat-App\config.json` and `GigaChat-App\gigaAgent\test.ps1` are tracked and contain OAuth `clientSecret` / `authorizationKey`. Do not print, copy, or commit new credentials; these need rotation. The tracked `config.json` has an empty `onec` template: real 1C credentials go into the git-ignored `gigaAgent\exe\config.json`. The desktop client takes a copy of that file in its own `exe\` or `exe64\` (git-ignored).
- `.gitignore` lives only in `GigaChat-App\`, so root-level build output (`VIP-Ollama\exe64`, `TestCOM`, `Python Exercises\__pycache__`) appears untracked.

## Conventions
- `gigaChatAgent` caps tool round-trips at `maxSteps` = 8 and logs tool calls/results only when `diagnostic` is on in `config.json`. Both front ends share it: it reports through the `tokenHandler`, `lineHandler` and `diagnosticHandler` properties, and `agentSetup` holds the start-up steps they have in common.
- `GIGACODE.md` and `ProjectReview.md` are overviews that lag behind in details (the review's findings are historical). Prefer source and update the docs when you touch the area.
