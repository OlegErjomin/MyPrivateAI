# GigaChat-App

## Overview

**GigaChat-App** is a client application built in **Visual Prolog** (BestProlog/PDC) that acts as an AI agent connecting to the **GigaChat** LLM service via REST API and supporting **MCP (Model Context Protocol)** for external tool invocation.

The project consists of three Visual Prolog projects; the two clients share the core of the agent:

| Component | Architecture | Purpose |
|-----------|-------------|---------|
| `gigaAgent/` | 32-bit (Win32) | Console client: OAuth2 authentication, GigaChat API interaction, JSON-RPC MCP client |
| `gigaChatDesktop/` | Win32 and x64 | Window client on the same core: the conversation as an endless feed in a WebView2 (Edge) control, the answers rendered as Markdown |
| `mcpServer/` | 64-bit (x64) | MCP server: STDIO JSON-RPC server implementing tools (`echo`, `get_time`, `onec_connect`, `onec_query`, `onec_exec`) |

## Technologies

- **Language:** Visual Prolog (BestProlog / PDC)
- **Platform:** Windows (WinHTTP API, Win32 named pipes, CreateProcess)
- **Protocol:** MCP (Model Context Protocol `2024-11-05`), JSON-RPC 2.0
- **LLM API:** GigaChat REST API (`https://api.giga.chat/v1/chat/completions`)
- **Authentication:** OAuth2 via Sberbank NGW (`https://ngw.devices.sberbank.ru:9443/api/v2/oauth`)
- **Streaming:** SSE (Server-Sent Events)
- **Model:** GigaChat-3-Ultra
- **Desktop UI:** a page embedded in the exe, shown in WebView2; Markdown by markdown-it 14.1.0 (MIT)

## Project Structure

```
GigaChat-App/
+-- config.json              # Configuration: OAuth, API URL, model, MCP server path, diagnostics, 1C connection
+-- init.json                # Example JSON-RPC initialize request for MCP
+-- mcp.json                 # MCP server config (filesystem)
+-- .gitignore
|
+-- gigaAgent/               # AI Agent (32-bit)
|   +-- main.pro             # Entry point: args parsing, config reading, 1C connection, dialog loop
|   +-- gigaChatApi/         # GigaChat REST API wrapper
|   |   +-- gigaChatApi.i    # Interface: init, auth, chat, chatStream, mcpHandShake
|   |   +-- gigaChatApi.pro  # Implementation: OAuth2, winHttp, SSE streaming
|   +-- gigaChatAgent/       # AI agent logic, shared by both clients
|   |   +-- gigaChatAgent.i  # Interface: run, reset, maxSteps, streaming; tokenHandler, lineHandler, diagnosticHandler
|   |   +-- gigaChatAgent.pro # Dialog loop: send prompt, handle function_call, MCP calls, tool diagnostics
|   |   +-- agentSetup.cl/pro # Start-up steps of both clients: log file, diagnostic flag, the 1C connection, the system prompt
|   +-- mcpClient/           # MCP protocol client
|   |   +-- mcpClient.i/pro  # JSON-RPC 2.0: request, notify, listTools, callTool
|   |   +-- mcpProcessTransport.cl/pro  # Child process + named pipes (stdin/stdout)
|   |   +-- mcpPipe_native.cl  # Win32 API: CreatePipe, ReadFile, WriteFile
|   +-- HttpUtility/         # URL encoding and URI parsing
|   +-- utils/               # Utilities (joinAll, timeStamp for answer timestamps, agentLog for exception dumps)
|
+-- gigaChatDesktop/         # Window client (Win32 and x64), compiles the packages of gigaAgent
|   +-- main.pro             # Entry point: args, log file, the window, the message loop
|   +-- chatSession/         # One session: opening, questions, events of the run
|   +-- chatWindow/          # The window with the WebView2 control; the bridge to the page
|   +-- chatPage/            # The page: index.html, app.css, app.js, markdown-it, embedded into the exe
|
+-- mcpServer/               # MCP Server (64-bit)
    +-- main.pro             # Entry point: STDIO JSON-RPC loop, releases the 1C connection on exit
    +-- mcpSession.cl/i/pro  # Session state (initialized, clientInfo) and logging to mcpServer.log
    +-- mcpTools.cl/pro      # Tool registration and descriptors: ping, echo, get_time, onec_connect, onec_query, onec_exec
    +-- onecConnection.cl/pro # Cached 1C connection and the thread that owns it (onec_connect)
    +-- onecQuery.cl/pro     # 1C query language execution and JSON conversion (onec_query)
    +-- onecExec.cl/pro      # 1C built-in language execution through the executor module of the infobase (onec_exec)

+-- onecExecutor/           # Executor for onec_exec: the common module of a configuration extension (Module.bsl) and README.md with its installation
```

## Agent Architecture

1. **Launch** - `main.pro` reads `config.json`, acquires OAuth token via NGW.
2. **MCP handshake** - launches `mcpServer.exe`, performs JSON-RPC `initialize`.
3. **1C connection** (optional) - when `config.json` has an `onec` section, the agent calls `onec_connect` once with its values; the server keeps the connection until the agent stops it at the end of the session. The model does not see this call, so its outcome goes into the system prompt: with a connection the model is told to call `onec_query` and `onec_exec` directly and not to ask for connection parameters; after a failed connection, to report it; without an `onec` section, to ask the user for the parameters and call `onec_connect`.
4. **Dialog loop** - waits for user input (`>>` prompt), sends request to GigaChat. Each answer is printed with a timestamp in front of it (`[yyyy/MM/dd HH:mm:ss]`, `utils.timeStamp`).
5. **function_call handling** - if the model requests a tool call, the agent:
   - Parses `function_call` from response (supports streaming).
   - Calls the appropriate MCP tool via `mcpClient.callTool`. A failed call is noted on the console as one short line, `<yyyy/MM/dd HH:mm:ss.qqq> warn: <tool>: запрос неудачен, попробую по-другому`, and its text goes back to the model. When the run is over, the reasons are printed for every tool that did not succeed once in it (`error: <tool>: все попытки неудачны (N), причины:` and the `error: <tool> failed: <text>` lines); every failure is also written to `gigaAgent.log`.
   - Substitutes the result back into the GigaChat request.
   - Repeats up to `maxSteps` = 8 or until a final response is received.
6. **Streaming** - in streaming mode, tokens are output as they arrive via `tokenHandler`.

Every tool call and its result is printed to stderr only when `"diagnostic": true` is set in `config.json`.

The agent reports through three replaceable handlers: `tokenHandler` (the fragments of an answer), `lineHandler` (the service lines with their stamps) and `diagnosticHandler` (the tool calls and results). The console client installs the console output there; the window client forwards them to its page.

## Desktop Client (gigaChatDesktop)

The same agent in a window. One `formWindow` holds a single WebView2 control that shows an embedded page; everything the agent reports becomes messages for that page.

- **The page** (`gigaChatDesktop/chatPage/ui/`) is an endless feed: the question of the user as a bubble, a "typing" row while the model works, the service records (`1C: ...`, `warn`, `error`) and the diagnostic records (`tool call` / `tool result`, unfolded on demand) between them, the answer rendered as Markdown, with a copy icon (its meaning in the tooltip) on every code block and in the header of every finished answer; it puts the Markdown text of the answer on the clipboard. Opened in a plain browser the page shows a sample conversation, to work on the layout without the agent.
- **The bridge**: the page posts objects with `window.chrome.webview.postMessage({method: "ready" | "ask" | "clear", ...})`; the program sends the events of the session as objects with `postWebMessageAsJson` (`connected`, `user`, `token`, `answered`, `cleared`, `line`, `note`, `error`, `dead`, `rejected`). Messages that arrive before the page is ready are kept and sent when it reports `ready`.
- **Threads**: the session is driven from worker threads (one for opening, one per question), its state lives on the GUI thread behind `window::postAction`. The WebView2 control is used on the GUI thread only.
- **Links** of an answer open in the default browser.
- **Start-up**: the log file is opened first (a window program has no console), then the window, the session, and the message loop; closing the window ends the program. Without a configuration file, or when the session cannot be opened, the window shows the reason and stays.
- **Runtime**: needs the WebView2 Runtime (as Edge does); `WebView2Loader.dll` is copied next to the exe by the build.

## Configuration

### config.json

```json
{
  "gigaChat": {
    "auth": {
      "oauthUrl": "https://ngw.devices.sberbank.ru:9443/api/v2/oauth",
      "clientID": "01a18d6c-c77a-7027-b50c-89a0c6209ace",
      "scope": "GIGACHAT_API_PERS"
    },
    "apiUrl": "https://api.giga.chat/v1/chat/completions",
    "model": "GigaChat-3-Ultra",
    "stream": true,
    "mcpServer": "c:\\GITHUB\\MyPrivateAI\\GigaChat-App\\mcpServer\\exe64\\mcpServer.exe"
  },
  "diagnostic": false,
  "onec": {
    "connectionString": "Srvr=\"server\";Ref=\"erp\";",
    "usr": "mcp_reader",
    "pwd": "secret"
  }
}
```

> **Important:** `clientSecret` and `authorizationKey` are stored in `config.json`. Do not commit this file with secrets to public repositories. The same holds for `onec.pwd`: the tracked `config.json` keeps an empty `onec` template, real values belong in the git-ignored `gigaAgent\exe\config.json`.

| Key | Meaning |
|-----|---------|
| `diagnostic` | `true` prints every tool call and result of the MCP communication to stderr (arguments named `pwd`/`password` masked as `***`). Any other value or a missing key keeps the console quiet. |
| `logFile` | Name of the agent's log file, relative to the working directory (`gigaAgent.log` when the key is missing, `gigaChatDesktop.log` for the window client). The folder must exist; otherwise the agent reports that it cannot write the file. |
| `onec.connectionString` | 1C connection string without user and password: `Srvr="server";Ref="erp";` for a server infobase or `File="C:\Bases\ERP"` for a file one. |
| `onec.usr`, `onec.pwd` | 1C user and password. The agent calls `onec_connect` at startup when `connectionString` and `usr` are not empty. |

## Build and Run

### vipBuilder path

```
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe
```

### Build commands

```cmd
REM Build gigaAgent (32-bit)
cd C:\GITHUB\MyPrivateAI\GigaChat-App\gigaAgent
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaAgent.vipprj /build

REM Build mcpServer (64-bit)
cd C:\GITHUB\MyPrivateAI\GigaChat-App\mcpServer
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe mcpServer.vipprj /build

REM Build gigaChatDesktop (32-bit and 64-bit)
cd C:\GITHUB\MyPrivateAI\GigaChat-App\gigaChatDesktop
C:\VIP-12-7\node_modules\@pdc_vip\visual-prolog\bin64\vipBuilder.exe gigaChatDesktop.vipprj /build
```

| Project | Target in use | Output |
|---------|---------------|--------|
| `gigaAgent/` | Win32 | `gigaAgent/exe/gigaAgent.exe` |
| `gigaChatDesktop/` | Win32 or x64 | `gigaChatDesktop/exe/gigaChatDesktop.exe`, `gigaChatDesktop/exe64/gigaChatDesktop.exe` |
| `mcpServer/` | x64 | `mcpServer/exe64/mcpServer.exe` |

A build without `/platform` builds both targets of the project (Win32, then x64); `/platform Win32` or `/platform x64` restricts it to one. `vipBuilder /build` only recompiles a package whose `.pack` is newer than its object: touch the `.pack` after editing its sources, or build with `/rebuild`.

`.vipprj` files are Visual Prolog XML projects. Git ignores build artifacts (`*.obj`, `*.exe`, `*.dll`, `*.scope`).

### Run

```cmd
REM Run the agent (reads config.json from current directory by default)
cd gigaAgent\exe
gigaAgent.exe

REM Run with custom config
gigaAgent.exe -config C:\path\to\config.json

REM Run the window client: the same config.json in its working directory
cd gigaChatDesktop\exe
gigaChatDesktop.exe
```

The agent will launch the MCP server via `CreateProcess`, perform handshake, connect the 1C infobase when `onec` is configured, and enter interactive dialog mode. The window client does the same and shows the dialog in its window; questions are typed into the field at the bottom, Enter sends, "Новый диалог" starts the conversation over.

## MCP Server: Available Tools

| Tool | Arguments | Description |
|------|-----------|-------------|
| `echo` | `text: string` | Returns the provided text unchanged |
| `get_time` | none | Returns the current local date and time of the machine |
| `onec_connect` | `connection_string`, `usr`, `pwd` (all optional) | Connects to the 1C:ERP infobase and keeps the connection for the rest of the session. Call it only when `onec_query` or `onec_exec` answer that there is no connection. An omitted or empty argument reuses the value of the previous `onec_connect` call |
| `onec_query` | `query: string`, `parameters`, `max_rows` | Runs a read-only query in the 1C query language over the cached connection and returns `{columns, rows, rowCount, totalRows, truncated}` as JSON |
| `onec_exec` | `code: string` | Runs a code fragment in the 1C built-in language and returns `{result}` as JSON: to return a value the code assigns it to the variable `Результат`. The code runs with the rights of the connected 1C user and can change data. A result over 50000 characters is not returned |

A failing tool returns `isError: true` with a text the agent passes on to the model.

`onec_exec` needs the configuration extension from `onecExecutor/` (the common module `onecExecutor` with the flags Server and External connection): the external connection itself has no method that executes code. Without the extension the tool answers that the infobase has no such module.

## Development Conventions

- **Source code:** Visual Prolog (`*.pro`, `*.cl`, `*.i`, `*.ph`, `*.pack`)
- **Architecture:** modular, each subdirectory is a separate package
- **Threading:** `multiThread_native`, `windowsAPI`
- **Build system:** vipBuilder CLI (no CMake/Makefile)
- **Testing:** `test.ps1` - PowerShell script for OAuth authentication testing
- **Logging:** `pfc\log` file appenders: the server writes `mcpServer.log` (`mcpSession`), the agent writes to the file named by `logFile` in `config.json`, `gigaAgent.log` by default (`agentLog`), and the window client the same way (`gigaChatDesktop.log` by default). Diagnostics also go to stderr. A failed tool call is not printed by the server: the agent writes one line with a timestamp on its console instead. An exception is written to the log file with its full dump, while the console and the model get only its message. The agent's `tool call` / `tool result` lines appear only with `"diagnostic": true`

## Key Files

| File | Description |
|------|-------------|
| `config.json` | OAuth credentials, API URL, MCP server path, diagnostics flag, 1C connection template |
| `init.json` | Example JSON-RPC `initialize` request for MCP debugging |
| `mcp.json` | MCP server configuration (filesystem transport) |
| `test.ps1` | PowerShell script for OAuth verification |
| `.gitignore` | Ignores BestProlog build artifacts |