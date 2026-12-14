# AGENTS.md — GigaChat-App

GigaChat-App is the active app of the `MyPrivateAI` repo: a Visual Prolog console agent for the GigaChat LLM that calls tools over MCP. `../AGENTS.md` describes the whole repo; this file is the detailed guide to this directory and is the more precise version wherever they overlap.

## Before editing
- Load `../skills/visual-prolog/SKILL.md` before touching `.pro`/`.cl`/`.i`/`.pack`.
- The skill says Visual Prolog "cannot be compiled here" and that code must be handed over as untested. That does not hold in this repo: Visual Prolog 12.7 is installed at `C:\Git\wwPlatform\Backend\node_modules\@pdc_vip\visual-prolog`. Build instead of guessing, read exact PFC signatures in its `pfc\` sources, and use the docs in its `appData\doc\` (`Language_Reference.htm`, `vip.chm`).

## Build and run
Run from each project directory; there is no root build.
```cmd
cd gigaAgent
C:\Git\wwPlatform\Backend\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaAgent.vipprj /build
cd ..\mcpServer
C:\Git\wwPlatform\Backend\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe mcpServer.vipprj /build
```
- Output goes to `<project>\exe` (Win32) or `<project>\exe64` (x64). Without `/platform` vipBuilder uses the platform recorded in the project's `.env` (`<setting-map platform="...">`): `gigaAgent` is Win32 → `exe\gigaAgent.exe`, `mcpServer` is x64 → `exe64\mcpServer.exe`. Pass `/platform x64` or `/platform Win32` to build the other one on purpose. `gigaAgent\exe64\gigaAgent.exe` is an older x64 build.
- `gigaAgent.exe` reads `config.json` from the working directory (`-config <path>` overrides). A copy therefore sits in `gigaAgent\exe\`; editing `GigaChat-App\config.json` does not reach it. `gigaChat.mcpServer` is the server's full command line; the server inherits the agent's working directory.
- `mcp.json` is not read by any code here; it is a server definition for external MCP clients. `init.json` is a sample `initialize` request for manual tests.
- No test suite. Verify by building plus the smoke test below.

## Module wiring
- `.vipprj` lists PFC packs and the project's `main.pack`; it never lists `.pro` files.
- `main.pack` is the real module list (`pfc\...\*.ph` for PFC, `x.pro` for implementations). `mcpServer` lists every `.pro` there. `gigaAgent` has one package per subfolder: `main.pack` requires `gigaChatAgent` and `gigaChatApi`, which pull in `mcpClient`, `HttpUtility` and `utils` through their `.ph` files (dependency order `utils` ← `mcpClient` ← `gigaChatApi` ← `gigaChatAgent` ← `main`).
- Adding a class: create `.cl` (plus `.i` when it is an object type) and `.pro`; add the `.pro` to the owning `.pack`; export the `.cl`/`.i` from that package's `.ph` unless it is private. A new package also goes into the `.vipprj`. Editing only the `.vipprj` changes nothing.
- `*.env` files are tracked IDE state (breakpoints, open windows, current platform), not dotenv files. Never put secrets in them.

## mcpServer (x64 MCP stdio server)
- Framing is newline-delimited UTF-8 JSON, one message per line, not LSP `Content-Length` headers. A response must stay on one line.
- stdout is the protocol channel. Diagnostics go through `mcpSession::log` (stderr) only.
- Requests run serially: the loop blocks on `Future:getResult()`. Every request must produce exactly one response line; on an unhandled failure `main.pro` only logs to stderr and the client waits until its timeout.
- Handlers are registered in `main.pro` (`initialize`, `server/discover`) and `mcpTools.pro` (`ping`, `tools/list`, `tools/call`; the two notifications are logged and ignored). Protocol version strings are hard-coded (`2024-11-05`).
- Tools: `echo`, `get_time`, `onec_query`. A new tool needs a descriptor in `onToolsList` and a clause in `callTool`.
- Error levels: a tool-level failure (bad arguments, 1C error) is a normal result with `isError: true`, so the model sees it; an unknown tool raises a JSON-RPC error through `jsonRpcApiMap{mcpSession}::raise_callError`.
- Smoke test from `GigaChat-App\` (the server exits on EOF):
```bash
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | mcpServer/exe64/mcpServer.exe
```

## onec_query and COM
- `onecQuery.pro` reads `onec.connection` from the process working directory: one UTF-8 line such as `Srvr="server";Ref="erp";Usr="mcp_reader";Pwd="secret";` or `File="C:\Bases\ERP";Usr=...;Pwd=...;`. Because the server inherits the agent's directory, the file goes where `gigaAgent.exe` is launched, normally `gigaAgent\exe\`.
- It holds a 1C password and `.gitignore` does not cover it by name; it is ignored only inside the build directories (`exe*`, `obj*`). Do not create it in `GigaChat-App\` or `mcpServer\`, and never commit it.
- The server is x64 and creates `V83.COMConnector` by CLSID; a 32-bit-only 1C install gives `REGDB_E_CLASSNOTREG`.
- Create and use COM objects within one request; never keep them in class facts. Requests may run on different `async::submit` pool threads, which are initialized as COM STA, so `onec_query` opens a new connection per call. `console::runUtf8` already initializes COM as STA; the `coInitializeEx` in `main.pro` is redundant.
- The result JSON is `{columns, rows, rowCount, totalRows, truncated}`, also returned as `structuredContent`. Rows: default 100, hard cap 1000. `&Name` parameters take string, number, boolean or array, or `{type, value}` for typed values; references come back as `{type, value, presentation}` so the model can pass them on.
- `onecQuery::failed(Message, Details)`: `Message` is safe to show the model, `Details` (may name the server and user) goes to the log only.

## gigaAgent (Win32 client)
- GigaChat is called with the legacy `functions` / `function_call` API, not `tools`. The MCP `inputSchema` is passed through as `parameters`.
- A tool result goes back as a `role: "function"` message whose `content` is the JSON string `{"result": ...}`. The assistant message that carried `function_call` is re-sent verbatim (it may contain `functions_state_id`).
- Tool errors are fed to the model as text (`Tool error: ...`) and never abort the run. Tool round-trips are capped at `maxSteps` = 8.
- Conversation `history` persists across `run/1` calls; `reset()` clears it and has no caller.
- The access token is cached for 25 minutes. An HTTP 401 triggers one re-authentication and retry (`chat` and `chatStream`); any other non-2xx status raises a user exception, which `main.pro` reports per question and then keeps the session alive.
- `mcpClient:listTools` does not follow `nextCursor` pagination.
- The server's stderr is inherited, so `mcpSession::log` output shows in the agent's console. `close()` closes the server's stdin, waits 2 s, then terminates the process.

## Secrets and git
- `config.json` and `gigaAgent\test.ps1` are tracked and contain the OAuth `clientSecret` / `authorizationKey`. Do not print, copy or commit new credentials; these need rotation. Further copies of `config.json` sit in the git-ignored `gigaAgent\exe\` and `gigaAgent\exe64\`.
- `.gitignore` lives only here: `*.exe`, `*.obj`, `*.dll`, `*.scope`, `*.map`, `*.prjgrd`, `obj*`, `deb*`, `exe*`.

## Code conventions
- UTF-8 sources, English comments, a `% Copyright (c) 2026 BestProlog` header, `%---` rules between sections, camelCase identifiers in hand-written code.
- Network and pipe data is read as raw bytes (`string8`) and decoded once at the end (`string8::fromUtf8(utils::joinAll(...))`), so a multibyte UTF-8 character is never split. HTTP bodies must be `string8` bytes, not a UTF-16 `string`.

## Docs
- `GIGACODE.md` (English overview): the output table is reversed and the tool list lacks `onec_query`. `ProjectReview.md` (Russian review): its "`MCP:close()` is skipped on exception" finding is fixed, `main.pro` uses `try ... finally`. Prefer the source, and update both when you touch the area.
