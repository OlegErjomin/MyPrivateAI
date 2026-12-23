# Анализ проекта gigaAgent

## 📁 Общая архитектура

**gigaAgent** — консольное CLI-приложение на Visual Prolog (32-bit), которое работает как AI-агент, подключаясь к LLM-сервису GigaChat через REST API и поддерживая вызов внешних инструментов через MCP (Model Context Protocol).

С 2026-12-22 у того же ядра есть и оконный клиент — **gigaChatDesktop** (лента диалога в WebView2), см. раздел «Настольный клиент gigaChatDesktop» ниже.

### Модули проекта

| Модуль | Назначение | Файлы |
|--------|------------|-------|
| main.pro | Точка входа, CLI-парсинг, цикл диалога | 1 файл |
| gigaChatApi/ | Обёртка над GigaChat REST API, OAuth2 | 4 файла |
| gigaChatAgent/ | Логика AI-агента, обработка tool calls | 4 файла |
| mcpClient/ | MCP-протокол клиент, JSON-RPC, процесс-транспорт | 8 файлов |
| HttpUtility/ | URL encoding/decoding, URI parsing | 2 файла |
| utils/ | Утилиты (joinAll) | 2 файла |

---

## 🔄 Поток выполнения

`
main.pro
  ├── config.json → OAuth2 токен → gigaChatApi:auth()
  ├── MCP handshake → mcpServer.exe → gigaChatApi:mcpGetClient()
  ├── onec_connect (секция "onec" в config.json) → подключение к 1С на всю сессию
  └── Цикл диалога
        ├── Пользователь вводит текст
        ├── gigaChatAgent:run(prompt) → запрос к GigaChat
        ├── Если function_call → mcpClient:callTool() → результат обратно в LLM
        └── Возврат финального ответа пользователю
`

---

## 🔍 Детальный анализ по модулям

### 1. main.pro — Точка входа

**Функциональность:**
- CLI-парсер с опциями -config и -help
- Загрузка config.json с fallback на json::n
- Флаг `diagnostic` из config.json → свойство `gigaChatAgent:diagnostic`
- Подключение 1С: секция `onec` (connectionString, usr, pwd) → один вызов инструмента `onec_connect`; соединение живёт, пока работает сервер MCP. Этот вызов модель не видит, поэтому его результат попадает в системный промпт (`instructions`): при установленном соединении модель вызывает `onec_query` и `onec_exec` напрямую и не запрашивает у пользователя параметры подключения
- Инициализация агента и запуск цикла диалога

**Важные замечания:**
`prolog
conversationLoop(Agent) :-
    console::write(">> "),
    Question = console::readLine(),
    string::toLowerCase(Question) <> "quit",  % Exit condition
    !,
    Answer = Agent:run(Question),
    if false = Agent:streaming then
        console::write(Answer, "\n")
    end if,
    conversationLoop(Agent).
`

---

### 2. gigaChatApi/ — GigaChat REST API

**Ключевые особенности:**

- **OAuth2 аутентификация** через Sberbank NGW (
gw.devices.sberbank.ru:9443)
- **Кэширование токена** с проверкой срока действия (	ryGetAccessToken/1)
- **Два режима чата**:
  - chat/1 — синхронный запрос с полным ответом
  - chatStream/2 — SSE-стриминг с callback-обработчиком

**Реализация HTTP-вызовов:**
`prolog
postOAuth(AuthKey, Rquid, Scope) = Response :-
    Session = winHttp_api::winHttpOpen("VisualProlog"),
    Connection = winHttp_api::winHttpConnect(Session, ngwHost, ngwPort),
    Request = winHttp_api::winHttpOpenRequest(Connection, "POST", ngwPath, ...),
    % Отключение клиентского сертификата
    winHttp_native::winHttpSetOption(Request, winHttp_native::winhttp_option_client_cert_context, ...),
    % Отправка заголовков и тела запроса
    winHttp_api::winHttpSendRequest(Request, "", uncheckedConvert(pointer, Body), Len, Len),
    Response = readAll(Request)
`

---

### 3. gigaChatAgent/ — Логика AI-агента

**Основные концепции:**

- **Поддержка функции** — моделирует conversation history как список сообщений
- **Обработка tool calls** — рекурсивный вызов инструментов до получения текстового ответа
- **Стриминг** — accumulation токенов через callback onChunk/1
- **Диагностика** — строки `tool call:` / `tool result:` пишутся в stderr только при `diagnostic = true` (флаг `"diagnostic"` в config.json); значения аргументов `pwd` / `password` маскируются
- **Отметка времени** — каждый ответ на консоли начинается с `[yyyy/MM/dd HH:mm:ss]` (`utils::timeStamp`): в режиме стриминга отметка ставится перед первым токеном ответа (`writeToken`), без стриминга — вместе с напечатанным ответом (`main.pro`)
- **Ошибки** — при исключении полный дамп пишется в файл журнала, заданный параметром `logFile` в config.json (по умолчанию `gigaAgent.log`; реализация — `agentLog`, пакет `utils`); в консоль выводится одна строка с сообщением исключения, а модель получает только `Tool call failed: <сообщение>`, без стека вызовов
- **Сбой инструмента** — каждый неудачный вызов инструмента отмечается на консоль одной короткой строкой вида `yyyy/MM/dd HH:mm:ss.qqq warn: <инструмент>: запрос неудачен, попробую по-другому` (`noteFailure`), в любом режиме: модель часто исправляет запрос после ошибки, и причины только отвлекали бы от ответа. Причины печатаются, когда вопрос завершён (`showUnrecovered`), и только для инструментов, у которых за этот вопрос не было ни одного удачного вызова: строка `error: <инструмент>: все попытки неудачны (N), причины:` и строки `error: <инструмент> failed: <текст>` с временем каждой ошибки; каждая неудача записывается и в `gigaAgent.log` (`agentLog::warn`), полный дамп остаётся в `mcpServer.log`. Ответ, сформированный самим агентом (`Too many tool calls, giving up.`), в режиме стриминга тоже выводится на консоль. При ошибке запроса или кода модель получает текст ошибки 1С из поля `COM Description` дампа (`onecQuery::errorText`), а без него — первую строку сообщения исключения (`onecQuery::safely`)
- **Выполнение кода 1С** — инструмент `onec_exec` сервера MCP (`mcpServer\onecExec`) передаёт код на встроенном языке функции `ВыполнитьКод` общего модуля `onecExecutor` — расширения конфигурации из папки `onecExecutor\`; само внешнее соединение методов `Выполнить` и `Вычислить` не имеет. Результат возвращается как `{"result": …}`, код выполняется с правами пользователя 1С и может менять данные, результат длиннее 50 000 символов не возвращается
- **Вывод через обработчики** — агент ничего не пишет в консоль сам: фрагменты ответа идут через `tokenHandler`, служебные строки со штампами — через `lineHandler`, диагностические записи — через `diagnosticHandler`; `new/3` ставит туда консольный вывод, оконный клиент — пересылку на свою страницу. Общие для обоих клиентов шаги запуска (имя журнала, флаг `diagnostic`, подключение 1С, системный промпт по его состоянию) вынесены в класс `agentSetup` того же пакета

**Критическая логика step/3:**
`prolog
step(Functions, Messages, Depth) = Answer :-
    Req = jsonObject::new(),
    Req:set_string("model", giga:model),
    Req:set("messages", a(Messages)),
    Req:set_boolean("stream", streaming),
    if [] <> Functions then
        Req:set("functions", a(Functions)),
        Req:set_string("function_call", "auto")
    end if,
    Msg = complete(Req),
    if some(FC) = Msg:get_object_optional("function_call") then
        Name = FC:get_string("name"),
        Args = argumentsOf(FC),
        log(string::format("tool call: % %", Name, json::asString(o(loggedArgs(Args))))),
        ToolText = runTool(Name, Args),
        log(string::format("tool result: %", ToolText)),
        Next = list::append(Messages, [o(Msg), functionMessage(Name, ToolText)]),
        Answer = step(Functions, Next, Depth + 1)  % Рекурсия
    else
        Answer = Msg:get_string("content")
    end if.
`

**Стриминг-логика:**
`prolog
onChunk(Chunk) :-
    some(a([o(Choice) | _])) = Chunk:get_optional("choices"),
    some(Delta) = Choice:get_object_optional("delta"),
    if some(Text) = Delta:get_string_optional("content") and "" <> Text then
        accContent := string::concat(accContent, Text),
        tokenHandler(Text)
    end if,
    if some(FC) = Delta:get_object_optional("function_call") then
        hasFc := true,
        Args = FC:get_optional("arguments"),
        if some(o(O)) = Args then
            accArgsObj := some(O)
        elseif some(s(T)) = Args then
            accArgsText := string::concat(accArgsText, T)
        end if
    end if.
`

---

### 4. mcpClient/ — MCP-протокол клиент

**Компоненты:**

- mcpClient.pro — JSON-RPC 2.0 клиент
- mcpProcessTransport.pro — запуск дочернего процесса через Win32 pipes
- mcpPipe_native.cl — обёртки над Win32 API (CreatePipe, ReadFile, WriteFile)

**JSON-RPC обработка:**
`prolog
readResponse(Id) = Result :-
    Line = transport:readLine(),
    if "" = string::trim(Line) then
        Result = readResponse(Id)
    else
        Value = json::fromString(Line),
        if o(Obj) = Value then
            Result = handleMessage(Id, Obj)
        else
            Result = readResponse(Id)
        end if
    end if.
`

**Обработка входящих запросов от сервера:**
`prolog
handleMessage(Id, Msg) = Result :-
    some(M) = Msg:get_optional("method"),
    answerServerRequest(Method, ServerId),
    Result = readResponse(Id).

answerServerRequest(Method, ServerId) :-
    if "ping" = Method then
        Resp:set_object("result", jsonObject::new())
    else
        Err:set_integer("code", jsonRpcError::methodNotFound),
        Resp:set_object("error", Err)
    end if.
`

---

## 🖥️ Настольный клиент gigaChatDesktop

Тот же агент в окне: `gigaChatDesktop.exe` (Win32 и x64) открывает одно окно, единственный элемент управления которого — WebView2 (Edge); в нём показана встроенная в exe страница с бесконечной лентой диалога. Ядро `gigaAgent` (`gigaChatApi`, `gigaChatAgent`, `mcpClient`, `HttpUtility`, `utils`) не копируется: проект `gigaChatDesktop` компилирует те же пакеты, их `.pack` перечислены в его `.vipprj`.

| Пакет | Назначение |
|--------|------------|
| `chatSession` | Одна сессия: состояния `opening`, `ready`, `answering`, `dead`; `start`, `ask`, `clear`, `shutdown`; события `connected`, `user`, `token`, `answered`, `cleared`, `line`, `note`, `error`, `dead` |
| `chatWindow` | Окно с WebView2: превращает события сессии в JSON-сообщения для страницы, а запросы страницы (`ready`, `ask`, `clear`) — в вызовы сессии |
| `chatPage` | Страница `chatPage\ui\` (`index.html`, `app.css`, `app.js`, `markdown-it.min.js`), встроенная через `#bininclude` и собранная в один документ функцией `chatPage::html()` |
| `main.pro` | Командная строка (`-config`), файл журнала, окно, цикл сообщений |

**Как это работает:**

- **Потоки** — состояние сессии живёт только на потоке GUI: окно передаёт сессии диспетчер на основе `window::postAction`. Открытие сессии и каждый вопрос выполняются в своём потоке (`thread::start`); обработчики агента (`tokenHandler`, `lineHandler`, `diagnosticHandler`) вызываются в рабочем потоке и пересылаются на поток GUI через диспетчер.
- **Мост страница ↔ программа** — страница отправляет объекты: `window.chrome.webview.postMessage({method: "ready" | "ask" | "clear", ...})`; программа шлёт события объектами через `postWebMessageAsJson`. Строка вместо объекта дошла бы как JSON-литерал строки, поэтому такие сообщения показываются в ленте записью `error: unexpected message from the page`, а не отбрасываются молча. Сообщения, отправленные до готовности страницы, копятся и отдаются по её `ready`.
- **Лента** — вопрос пользователя «пузырём» справа, пока модель работает — строка с тремя точками, служебные строки агента (`1C: …`, `warn`, `error`) и диагностические записи (`tool call` / `tool result`, раскрываются по щелчку) между ними, ответ — Markdown (заголовки, таблицы, блоки кода, списки, ссылки); у блока кода и в шапке готового ответа стоит иконка копирования с тултипом («Копировать», «Скопировать ответ») — она кладёт в буфер текст в Markdown, каким его вернула модель, и на полторы секунды превращается в галочку. Ссылки открываются в браузере по умолчанию. Enter отправляет вопрос, Shift+Enter переносит строку, «Новый диалог» начинает разговор заново (`reset()` агента).
- **Запуск** (`main::runWindow`) — сначала открывается журнал (`gigaChatDesktop.log` или `logFile` из config.json): у оконной программы нет консоли, куда вывести исключение. Затем читается `config.json` (тот же файл, что у консольного агента), создаётся окно, `show()`, `start()`, цикл сообщений; `shutdown()` и закрытие журнала — в `finally`. Без конфигурации окно всё равно открывается и показывает причину.
- **Окно** — `window::center()` и `setClientRect` требуют созданного окна (иначе `noWindow_exception`), поэтому `chatWindow::show()` вызывает их после `formWindow::show()`: размер задаётся в пикселях от размера экрана, затем окно центрируется. При закрытии во время ответа программа спрашивает подтверждение: прервать выполнение нельзя, `shutdown()` даёт рабочему потоку три секунды.
- **Исключения** — необработанное исключение в событии окна попадает в `chatWindow::unhandled`: дамп — в файл журнала, одна строка (`agentLog::report`) — в ленту. Модель, как и раньше, получает не больше сообщения исключения.
- **Ограничение WebView2** — `executeScript` и `capturePreview` приостанавливающие: в обработчике события окна они возвращают `erroneous`, из другого потока COM-объект недоступен. Программа их не использует.

**Что проверено:** сборка Win32 и x64; в копии исходников с заглушками клиентов GigaChat и MCP — четыре вопроса, записи инструментов и ошибки, «Новый диалог», ответ с таблицей, кодом, списком и ссылкой (пробы состояния страницы и снимки окна); настоящими бинарниками — запуск без конфигурации. Реальная сессия с GigaChat из оконного клиента не запускалась.

---

## ⚠️ Найденные проблемы и замечания

### Критические 🔴

#### 1. **Отсутствие таймаута на HTTP-вызовы OAuth2**

**Файл:** gigaChatApi.pro

**Проблема:** В postApi/2 настроены таймауты:
`prolog
_ = winHttp_native::winHttpSetTimeouts(Session, 10000, 10000, 30000, 120000),
`
Но в postOAuth/3 они **не устанавливаются**. Если сервер NGW не отвечает, OAuth-запрос может зависнуть навсегда.

**Рекомендация:** Добавить winHttpSetTimeouts в postOAuth/3 для консистентности.

---

#### 2. **OAuth2 токен может истечь во время стриминга**

**Файл:** gigaChatAgent.pro

`prolog
chatStream(JsonRequest, OnChunk) :-
    Token = tryGetAccessToken(),  % <- Проверка только в начале
    ...
`

**Проблема:** Если стриминг длится дольше срока жизни токена (обычно ~15 минут), запрос может завершиться с ошибкой 401.

**Рекомендация:** Периодически проверять срок действия токена во время стриминга.

---

#### 3. **Необработанное исключение при парсинге function_call аргументов**

**Файл:** gigaChatAgent.pro

`prolog
argumentsOf(FC) = Args :-
    Value = FC:get("arguments"),
    if o(Obj) = Value then
        Args = Obj
    elseif s(Text) = Value then
        Args = json::fromString(Text)  % <- Может выбросить исключение при невалидном JSON
    else
        Args = jsonObject::new()
    end if.
`

**Риск:** Если модель вернёт невалидный JSON в rguments, исключение поднимется наверх и прервёт step/3.

**Рекомендация:**
`prolog
argumentsOf(FC) = Args :-
    Value = FC:get("arguments"),
    if o(Obj) = Value then
        Args = Obj
    elseif s(Text) = Value then
        Args = try json::fromString(Text) catch _ -> jsonObject::new() end try
    else
        Args = jsonObject::new()
    end if.
`

---

### Предложения 🟡

#### 4. **Нет валидации ответа MCP-сервера**

**Файл:** mcpClient.pro

`prolog
callTool(Name, Arguments, IsError) = Text :-
    if o(R) = request("tools/call", o(Params)) then
        ...
        if a(Content) = R:get("content") then
            Text = string::concatWithDelimiter(textParts(Content), "\n")
        else
            Text = ""  % <- Если content пустой, агента ничего не получает
        end if
    else
        Text = "",  % <- Если request вернул none, также ничего не сообщаем
        IsError = false
    end if.
`

**Риск:** Если MCP-сервер вернёт пустой ответ или equest вернёт 
one, агента получит пустую строку и передаст её в LLM как результат инструмента, что может запутать модель.

**Рекомендация:**
`prolog
callTool(Name, Arguments, IsError) = Text :-
    if o(R) = request("tools/call", o(Params)) then
        ...
        if a(Content) = R:get("content") then
            Text = string::concatWithDelimiter(textParts(Content), "\n")
        else
            Text = "No content returned by tool"  % <- Более информативно
        end if
    else
        Text = string::format("MCP request failed for tool: %", Name),
        IsError = true
    end if.
`

---

#### 5. **Потенциальная утечка ресурсов при ошибке инициализации**

**Файл:** main.pro

`prolog
conversationLoop(Agent),
MCP:close()  % <- Закрывается в конце
`

**Риск:** Если conversationLoop/1 выбросит исключение, MCP:close() не вызовется.

**Рекомендация:**
`prolog
try
    conversationLoop(Agent)
finally
    MCP:close()
end try
`

---

#### 6. **Отсутствие пагинации в listTools/1**

**Файл:** mcpClient.pro

`prolog
listTools() = Tools :-
    % NOTE: does not follow "nextCursor" pagination
    if o(R) = request("tools/list", o(jsonObject::new())) and a(L) = R:get("tools") then
        Tools = L
    else
        Tools = []
    end if.
`

**Замечание:** В комментарии указано, что пагинация не реализована. Это может быть проблемой, если сервер вернёт >100 инструментов.

**Рекомендация:** Реализовать поддержку 
extCursor для серверов с большим количеством инструментов.

---

#### 7. **Нет обработки 401/422 от GigaChat API**

**Файл:** gigaChatAgent.pro

`prolog
step(Functions, Messages, Depth) = Answer :-
    ...
    Msg = complete(Req),
`

Если API вернёт 401 (токен истёк) или 422 (невалидный запрос), ответ будет содержать поле error, но код не проверяет это явно.

**Рекомендация:** Проверять поле error в ответе API и повторять аутентификацию при 401.

---

#### 8. **mcpHandShake/1 закрывает соединение после проверки**

**Файл:** gigaChatApi.pro

`prolog
mcpHandShake() :-
    if some(MCPServerCommand) = mcpServer then
        Transport = mcpProcessTransport::new(MCPServerCommand),
        Mcp = mcpClient::new(Transport),
        Mcp:initialize(),
        console::write("handshake ok\n"),
        Mcp:close()  % <- Закрывает сразу после проверки
    end if.
`

**Замечание:** Это намеренное поведение — проверка работоспособности сервера. Однако если сервер упадёт после handshake, ошибка обнаружится только при первом вызове callTool.

**Рекомендация:** Добавить ping-проверку после handshake:
`prolog
mcpHandShake() :-
    ...
    Mcp:initialize(),
    % Ping для проверки
    Mcp:request("ping", o(jsonObject::new())),
    console::write("handshake ok\n"),
    Mcp:close()
`

---

### Небольшие замечания 🟢

#### 9. **Жёстко закодированные значения**

**Файл:** gigaChatAgent.pro

`prolog
systemPrompt : string := "".  % <- Пустой системный промпт по умолчанию
maxSteps : unsigned := 8.     % <- Хардкод
`

**Рекомендация:** Вынести maxSteps в конфиг или сделать константой с описанием.

---

#### 10. **Console::write без проверки кодировки**

**Файл:** main.pro

`prolog
console::write(">> "),
Question = console::readLine(),
`

**Замечание:** В main.pro вызывается console::initUtf8(), но console::write/1 и console::readLine() могут некорректно работать с русским текстом в некоторых терминалах Windows.

---

## ✅ Сильные стороны

1. **Хорошая модульность** — чёткое разделение ответственности между модулями
2. **Поддержка стриминга** — правильная реализация SSE с callback-обработчиками
3. **Обработка ошибок** — try-catch на всех критических участках
4. **MCP-протокол** — корректная реализация JSON-RPC 2.0 с поддержкой server-initiated запросов
5. **Управление ресурсами** — 	ry...finally для закрытия WinHTTP-соединений
6. **Кэширование токенов** — проверка срока действия перед каждым запросом
7. **Безопасность** — отключение клиентских сертификатов, use of uncheckedConvert только для синхронных операций

---

## 📊 Статистика

| Метрика | Значение |
|---------|----------|
| Исходных файлов (.pro, .cl, .i) | 15 |
| Строк кода (примерно) | ~1500 |
| Модулей | 6 |
| API-вызовов WinHTTP | 3 (postOAuth, postApi, chatStream) |
| MCP-методов | 4 (initialize, 	ools/list, 	ools/call, ping) |
| Инструментов сервера | 5 (echo, get_time, onec_connect, onec_query, onec_exec) |