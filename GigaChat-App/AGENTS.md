# AGENTS.md — GigaChat-App

GigaChat-App is the active app of the `MyPrivateAI` repo: a Visual Prolog console agent for the GigaChat LLM that calls tools over MCP. `../AGENTS.md` describes the whole repo; this file is the detailed guide to this directory and is the more precise version wherever they overlap.

## Before editing
- Load `../skills/visual-prolog/SKILL.md` before touching `.pro`/`.cl`/`.i`/`.pack`.
- The skill says Visual Prolog "cannot be compiled here" and that code must be handed over as untested. That does not hold in this repo: Visual Prolog 12.7 is installed at `C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog`. Build instead of guessing, read exact PFC signatures in its `pfc\` sources, and use the docs in its `appData\doc\` (`Language_Reference.htm`, `vip.chm`).

## Build and run
Run from each project directory; there is no root build.
```cmd
cd gigaAgent
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaAgent.vipprj /build
cd ..\mcpServer
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe mcpServer.vipprj /build
```
- Output goes to `<project>\exe` (Win32) or `<project>\exe64` (x64). `vipBuilder /build` without `/platform` builds both targets, Win32 first and then x64, and creates or updates the project's `.env`. `gigaAgent` is used as Win32 → `exe\gigaAgent.exe`, `mcpServer` as x64 → `exe64\mcpServer.exe`; pass `/platform x64` or `/platform Win32` to build one of them only. In Git Bash set `MSYS_NO_PATHCONV=1`, otherwise `/build` is rewritten into a path.
- `gigaAgent.exe` reads `config.json` from the working directory (`-config <path>` overrides). A copy therefore sits in `gigaAgent\exe\`; editing `GigaChat-App\config.json` does not reach it. `gigaChat.mcpServer` is the server's full command line; the server inherits the agent's working directory.
- `config.json` also has three top-level keys: `diagnostic` (`true`: the agent logs every tool call and result to stderr, passwords masked), `logFile` (name of the agent's log file, relative to the working directory; `gigaAgent.log` when it is missing, its folder must exist) and the optional `onec` object `connectionString`/`usr`/`pwd` (the agent calls `onec_connect` with it at session start when `connectionString` and `usr` are not empty). The tracked `GigaChat-App\config.json` carries them as an empty template.
- `mcp.json` is not read by any code here; it is a server definition for external MCP clients. `init.json` is a sample `initialize` request for manual tests.
- No test suite. Verify by building plus the smoke test below.

## Module wiring
- `.vipprj` lists PFC packs and the project's `main.pack`; it never lists `.pro` files.
- `main.pack` is the real module list (`pfc\...\*.ph` for PFC, `x.pro` for implementations). `mcpServer` lists every `.pro` there. `gigaAgent` has one package per subfolder: `main.pack` requires `gigaChatAgent` and `gigaChatApi`, which pull in `mcpClient`, `HttpUtility` and `utils` through their `.ph` files (dependency order `utils` ← `mcpClient` ← `gigaChatApi` ← `gigaChatAgent` ← `main`).
- Adding a class: create `.cl` (plus `.i` when it is an object type) and `.pro`; add the `.pro` to the owning `.pack`; export the `.cl`/`.i` from that package's `.ph` unless it is private. A new package also goes into the `.vipprj`. Editing only the `.vipprj` changes nothing.
- A class is visible only to the packs that include its `.ph` themselves, as a privately or publicly used package; including another package that uses it does not carry it further. `gigaChatAgent.pack` and `main.pack` include `utils\utils.ph` for `agentLog`.
- A PFC pack the project did not use before goes into the `.vipprj` by hand, together with the packs it needs (the log packs brought `pfc\async\queueAsync` and `pfc\multiThread\mutex`): the IDE adds them when it opens the project, vipBuilder does not, and the linker then reports `undefined name`.
- `*.env` files are tracked IDE state (breakpoints, open windows, current platform), not dotenv files. Never put secrets in them.

## mcpServer (x64 MCP stdio server)
- Framing is newline-delimited UTF-8 JSON, one message per line, not LSP `Content-Length` headers. A response must stay on one line.
- stdout is the protocol channel. Diagnostics go through `mcpSession::log`: one line on stderr, which the agent's console inherits, and the same line in `mcpServer.log`. A failed tool call with details goes to the log file only (`mcpSession::logDetails`); the agent shows the summary on its own console. Never add the `consoleAppender` of `pfc\log` here, it writes to stdout.
- Requests run serially: the loop blocks on `Future:getResult()`. Every request produces exactly one response line: an exception raised while handling one is caught in `processRequest`, written with its full dump to `mcpServer.log`, reported on stderr as `Error processing request: <exception message> (details in mcpServer.log)` and answered with the JSON-RPC error `Internal error, see mcpServer.log`. An exception that ends the server (`serve`) is logged the same way.
- Handlers are registered in `main.pro` (`initialize`, `server/discover`) and `mcpTools.pro` (`ping`, `tools/list`, `tools/call`; the two notifications are logged and ignored). Protocol version strings are hard-coded (`2024-11-05`).
- Tools: `echo`, `get_time`, `onec_connect`, `onec_query`. A new tool needs a descriptor in `onToolsList` and a clause in `callTool`.
- Error levels: a tool-level failure (bad arguments, 1C error) is a normal result with `isError: true`, so the model sees it; an unknown tool raises a JSON-RPC error through `jsonRpcApiMap{mcpSession}::raise_callError`.
- Smoke test from `GigaChat-App\` (the server exits on EOF):
```bash
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | mcpServer/exe64/mcpServer.exe
```

## onec tools and COM
- `onec_connect` (`onecConnection.cl/.pro`) connects through `V83.COMConnector` and keeps the connection for the life of the server process. Arguments: `connection_string` (e.g. `Srvr="server";Ref="erp";` or `File="C:\Bases\ERP"`), `usr`, `pwd`. Each may be omitted or empty, which reuses the value from the previous `onec_connect` call of the same process. A successful call replaces the cached connection; a failed one leaves none cached.
- `gigaAgent\main.pro` sends the `onec` section of `config.json` as one `onec_connect` call right after the handshake, so the credentials never pass through the model; `onec_query` answers "Not connected" until then. The connection ends with the session: the agent's `finally` calls `MCP:close()`, the server reads EOF and its `main.pro` calls `onecConnection::shutdown()` in a `finally`.
- COM objects belong to the thread that created them, and requests run on different `async::submit` pool threads (COM STA). So `onecConnection` owns one dedicated STA thread (`thread::start(..., exe_api::ole)`): it creates the connection, runs every job of `onec_connect` and `onec_query` on it, and releases it. A request thread hands a closure over through a `waitableQueue` and waits on an `event`; `onecConnection::run(Job)` passes the cached `comDispInterface` to `Job`. Never touch a COM object on a request thread.
- There is no timeout around 1C calls: a `Connect` that never returns blocks that request for good (the waiting thread only checks that the connection thread is still alive).
- The server is x64 and creates `V83.COMConnector` by CLSID; a 32-bit-only 1C install gives `REGDB_E_CLASSNOTREG`. `console::runUtf8` already initializes COM as STA; the `coInitializeEx` in `main.pro` is redundant.
- The result JSON of `onec_query` is `{columns, rows, rowCount, totalRows, truncated}`, also returned as `structuredContent`. Rows: default 100, hard cap 1000. `&Name` parameters take string, number, boolean or array, or `{type, value}` for typed values; references come back as `{type, value, presentation}` so the model can pass them on.
- `onecQuery::failed(Message, Details)`: `Message` is safe to show the model. For a failed query it is the 1C error with the fragment of the query it names, taken from the `COM Description` field of the dump (`onecQuery::errorText`), or a generic sentence when the dump has no such field. `Details` (the whole dump, may name the server and user) goes to `mcpServer.log` only (`mcpSession::logDetails`), and the agent prints the summary on its console. `mcpClient::callTool` delivers `Message` to the model with `IsError` set; it used to replace the text of every `isError` result by a generic sentence.

## gigaAgent (Win32 client)
- GigaChat is called with the legacy `functions` / `function_call` API, not `tools`. The MCP `inputSchema` is passed through as `parameters`.
- A tool result goes back as a `role: "function"` message whose `content` is the JSON string `{"result": ...}`. The assistant message that carried `function_call` is re-sent verbatim (it may contain `functions_state_id`).
- Tool errors are fed to the model as text (`Tool error: ...`) and never abort the run. Tool round-trips are capped at `maxSteps` = 8. An exception inside a tool call reaches the model as `Tool call failed: <exception message>`, nothing more.
- Every failed tool call is also written to the console as `<yyyy/MM/dd HH:mm:ss.qqq> error: <tool> failed: <text>` (`showFailure`, the stamp from `utils::logTimeStamp`): the shape of a log record, whether streaming is on or off. The line starts on a new line even after streamed text.
- `gigaChatAgent::diagnostic` (default `false`, set by `main.pro` from `"diagnostic"` in `config.json`) switches the `tool call: ...` / `tool result: ...` lines on stderr; arguments named `pwd` or `password` are logged as `***`. The server's own log lines are not affected by the flag.
- Every answer on the console starts with a timestamp `[yyyy/MM/dd HH:mm:ss]` (`utils::timeStamp`, the shape of the log files on any locale). In streaming mode `gigaChatAgent::writeToken`, the default `tokenHandler`, writes it in front of the first token of an answer, once per `run/1`; a replaced `tokenHandler` gets plain tokens. Otherwise `main.pro` writes it together with the printed answer. An answer made by the agent itself (`Too many tool calls, giving up.`, `Malformed response.`) is written like a streamed one in streaming mode (`shown/1`), so that it is not lost.
- `main.pro` calls `onec_connect` at session start when the config has an `onec` section (see "onec tools and COM"), printing `1C: ...` with the outcome; a failed connection does not stop the session.
- Conversation `history` persists across `run/1` calls; `reset()` clears it and has no caller.
- The access token is cached for 25 minutes. An HTTP 401 triggers one re-authentication and retry (`chat` and `chatStream`); any other non-2xx status raises a user exception, which `main.pro` reports per question and then keeps the session alive.
- `mcpClient:listTools` does not follow `nextCursor` pagination.
- The server's stderr is inherited, so `mcpSession::log` output shows in the agent's console. `close()` closes the server's stdin, waits 2 s, then terminates the process.

## Log files and errors
- Both programs log through `pfc\log` (a synchronous `fileAppender`; the classes live in the namespace `pfc\log`, so they are written `pfc\log\log::...`). The server starts its log in `mcpSession::initLog` (`mcpServer.log`), the agent in `agentLog::init` (class `agentLog` in the `utils` package), to the file named by `"logFile"` in `config.json`, `gigaAgent.log` by default. The files sit in the working directory, grow by appends across runs and are git-ignored (`*.log`).
- An exception is written to the log file with its full dump (`writeException`). The console gets one line with the message of the exception (`Error: ... (details in gigaAgent.log)` in the agent) and the model gets at most that message. A call stack must never reach the model: it starts analysing it instead of answering.

## Secrets and git
- `config.json` and `gigaAgent\test.ps1` are tracked and contain the OAuth `clientSecret` / `authorizationKey`. Do not print, copy or commit new credentials; these need rotation. Further copies of `config.json` sit in the git-ignored `gigaAgent\exe\` and `gigaAgent\exe64\`.
- The 1C password belongs in `onec.pwd` of the git-ignored `gigaAgent\exe\config.json` only; the tracked `GigaChat-App\config.json` keeps the empty template.
- `.gitignore` lives only here: `*.exe`, `*.obj`, `*.dll`, `*.scope`, `*.map`, `*.prjgrd`, `obj*`, `deb*`, `exe*`.

## Code conventions
- UTF-8 sources, English comments, a `% Copyright (c) 2026 BestProlog` header, `%---` rules between sections, camelCase identifiers in hand-written code.
- Network and pipe data is read as raw bytes (`string8`) and decoded once at the end (`string8::fromUtf8(utils::joinAll(...))`), so a multibyte UTF-8 character is never split. HTTP bodies must be `string8` bytes, not a UTF-16 `string`.

## Docs
- `GIGACODE.md` (English overview) and `ProjectReview.md` (Russian review) were brought in line with the connection and diagnostic changes; the review's code snippets are simplified and its findings list is historical (for example "`MCP:close()` is skipped on exception" is fixed, `main.pro` uses `try ... finally`). Prefer the source, and update both when you touch the area.
