% Copyright (c) 2026 BestProlog

implement mcpTools
    open core, json

constants
    defaultMaxRows : integer = 100.
    hardMaxRows : integer = 1000.

domains
    % what the model reads for a successful call
    textOf = (jsonObject Data) -> string Text.

clauses
    register(Api) :-
        Api:setProc_name("ping", onPing),
        Api:setProc_name("tools/list", onToolsList),
        Api:setProc_name("tools/call", onToolsCall),
        Api:setListener_name("notifications/initialized", onInitialized),
        Api:setListener_name("notifications/cancelled", onCancelled).

% ---------------------------------------------------------------- protocol handlers
class predicates
    onPing : mcpSession::mcpMethod.
clauses
    onPing(_Session, _Args) = o(jsonObject::new()).

class predicates
    onInitialized : (mcpSession Session, jsonObject Args).
clauses
    onInitialized(Session, _Args) :-
        Session:log("client initialized").

class predicates
    onCancelled : (mcpSession Session, jsonObject Args).
clauses
    onCancelled(Session, _Args) :-
        Session:log("cancel notification ignored").

class predicates
    onToolsList : mcpSession::mcpMethod.
clauses
    onToolsList(_Session, _Args) = o(Result) :-
        Result = jsonObject::new(),
        Result:set("tools", a([echoTool(), getTimeTool(), onecConnectTool(), onecQueryTool(), onecExecTool()])).

class predicates
    onToolsCall : mcpSession::mcpMethod.
clauses
    onToolsCall(Session, Args) = Result :-
        Name = Args:get_string("name"),
        ToolArgs = if some(A) = Args:get_object_optional("arguments") then A else jsonObject::new() end if,
        Result = callTool(Session, Name, ToolArgs).

% ---------------------------------------------------------------- tool descriptors
class predicates
    echoTool : () -> jsonValue Tool.
clauses
    echoTool() = o(Tool) :-
        TextProp = jsonObject::new(),
        TextProp:set_string("type", "string"),
        TextProp:set_string("description", "The text to echo back"),
        Props = jsonObject::new(),
        Props:set_object("text", TextProp),
        Schema = jsonObject::new(),
        Schema:set_string("type", "object"),
        Schema:set_object("properties", Props),
        Schema:set("required", a([s("text")])),
        Tool = jsonObject::new(),
        Tool:set_string("name", "echo"),
        Tool:set_string("description", "Returns the given text unchanged"),
        Tool:set_object("inputSchema", Schema).

class predicates
    getTimeTool : () -> jsonValue Tool.
clauses
    getTimeTool() = o(Tool) :-
        Schema = jsonObject::new(),
        Schema:set_string("type", "object"),
        Schema:set_object("properties", jsonObject::new()),
        Tool = jsonObject::new(),
        Tool:set_string("name", "get_time"),
        Tool:set_string("description", "Returns the current local date and time of the machine the server runs on"),
        Tool:set_object("inputSchema", Schema).

class predicates
    onecConnectTool : () -> jsonValue Tool.
clauses
    onecConnectTool() = o(Tool) :-
        Props = jsonObject::new(),
        Props:set_object("connection_string",
            schemaProperty("string",
                "1C connection string without user and password, for example Srvr=\"server\";Ref=\"erp\";"
                " for a server infobase or File=\"C:\\Bases\\ERP\" for a file infobase")),
        Props:set_object("usr", schemaProperty("string", "Name of the 1C infobase user")),
        Props:set_object("pwd", schemaProperty("string", "Password of the user, empty when it has none")),
        Schema = jsonObject::new(),
        Schema:set_string("type", "object"),
        Schema:set_object("properties", Props),
        Tool = jsonObject::new(),
        Tool:set_string("name", "onec_connect"),
        Tool:set_string("description",
            "Connects to the 1C:ERP infobase and keeps the connection for the rest of the session,"
            " so that onec_query reuses it instead of connecting on every call."
            " Call it only when onec_query or onec_exec answer that there is no connection:"
            " the connection is usually opened before the conversation starts, and then this tool is not needed."
            " Take the parameters from the user when no connection was made before."
            " An omitted or empty parameter reuses the value of the previous onec_connect call."),
        Tool:set_object("inputSchema", Schema).

class predicates
    onecQueryTool : () -> jsonValue Tool.
clauses
    onecQueryTool() = o(Tool) :-
        ParametersProp =
            schemaProperty("object",
                "Values of &Name parameters, keyed by name without &. A value is a string, number, boolean,"
                " array (for IN), or an object with fields type and value, for example type Date and value"
                " 2026-01-31T00:00:00, or type CatalogRef.Name and value GUID"),
        %ParametersProp:set_object("properties", jsonObject::new()),
        ParametersProp:set_string("description",
            "Query parameters. Key is parameter name without &. " "Value is string, number, or boolean. " "Example: {\"Номер\": \"834594590\"}"),
        Props = jsonObject::new(),
        Props:set_object("query", schemaProperty("string", "Query text in the 1C query language")),
        Props:set_object("parameters", ParametersProp),
        Props:set_object("max_rows", schemaProperty("integer", "Maximum rows to return, default 100, at most 1000")),
        Schema = jsonObject::new(),
        Schema:set_string("type", "object"),
        Schema:set_object("properties", Props),
        Schema:set("required", a([s("query"), s("parameters")])),
        Tool = jsonObject::new(),
        Tool:set_string("name", "onec_query"),
        Tool:set_string("description",
            "Runs a query in the 1C:ERP infobase using the 1C query language (read only)"
            " and returns columns and rows as JSON. Use SELECT TOP N to limit large selections."
            " Parameters are referenced in the query text as &Name."
            " It uses the connection that is already open, so call it directly;"
            " only when it answers that there is no connection, call onec_connect first."),
        Tool:set_object("inputSchema", Schema).

class predicates
    onecExecTool : () -> jsonValue Tool.
clauses
    onecExecTool() = o(Tool) :-
        Props = jsonObject::new(),
        Props:set_object("code",
            schemaProperty("string",
                "Code in the 1C built-in language: a fragment that runs without procedure and function headers."
                " To return a value assign it to the variable Результат (or Result); do not use Возврат/Return")),
        Schema = jsonObject::new(),
        Schema:set_string("type", "object"),
        Schema:set_object("properties", Props),
        Schema:set("required", a([s("code")])),
        Tool = jsonObject::new(),
        Tool:set_string("name", "onec_exec"),
        Tool:set_string("description",
            "Runs code written in the 1C built-in language in the 1C infobase and returns {result} as JSON."
            " The code runs in the server context of the cached connection, so forms, messages and other"
            " interactive features are not available."
            " It runs with the rights of the connected 1C user and can change data: write, post or delete only what the user asked for."
            " References come back as {type, value, presentation}, arrays as arrays, structures as objects,"
            " value tables as {columns, rows}, other objects as their string representation."
            " Prefer onec_query for tabular data. A result over 50000 characters is not returned."
            " Like onec_query, it uses the connection that is already open, so call it directly."
            " It also needs the executor extension in the infobase."),
        Tool:set_object("inputSchema", Schema).

class predicates
    schemaProperty : (string Type, string Description) -> jsonObject Property.
clauses
    schemaProperty(Type, Description) = Property :-
        Property = jsonObject::new(),
        Property:set_string("type", Type),
        Property:set_string("description", Description).

% ---------------------------------------------------------------- tool implementations
class predicates
    callTool : (mcpSession Session, string Name, jsonObject Args) -> jsonValue Result.
clauses
    callTool(_Session, "echo", Args) = Result :-
        !,
        if some(Text) = Args:get_string_optional("text") then
            Result = textResult(Text, false)
        else
            % tool-level failure: reported inside the result so the model can see it
            Result = textResult("Missing required argument: text", true)
        end if.

    callTool(_Session, "get_time", _Args) = textResult(string::format("% %", Now:formatLongDate(), Now:formatTime()), false) :-
        Now = time::now(),
        !.

    callTool(Session, "onec_connect", Args) = Result :-
        !,
        Outcome =
            onecConnection::connect(Args:get_string_default("connection_string"), Args:get_string_default("usr"), Args:get_string_default("pwd")),
        Result = onecResult(Session, "onec_connect", connectedText, Outcome).

    callTool(Session, "onec_query", Args) = Result :-
        !,
        if some(QueryText) = Args:get_string_optional("query") then
            Parameters = if some(P) = Args:get_object_optional("parameters") then P else jsonObject::new() end if,
            if some(MaxRows) = maxRows(Args) then
                Outcome = onecQuery::execute(QueryText, Parameters, MaxRows),
                Result = onecResult(Session, "onec_query", dataText, Outcome)
            else
                Result = textResult("max_rows must be a positive integer (at most 1000)", true)
            end if
        else
            Result = textResult("Missing required argument: query", true)
        end if.

    callTool(Session, "onec_exec", Args) = Result :-
        !,
        if some(Code) = Args:get_string_optional("code") and "" <> string::trim(Code) then
            Result = onecResult(Session, "onec_exec", dataText, onecExec::execute(Code))
        else
            Result = textResult("Missing required argument: code", true)
        end if.

    callTool(_Session, Name, _Args) = _Result :-
        % protocol-level failure: becomes a JSON-RPC error response
        jsonRpcApiMap{mcpSession}::raise_callError(jsonRpcError::invalidParams, string::format("Unknown tool: %", Name)).

class predicates
    maxRows : (jsonObject Args) -> optional{integer} MaxRows.
clauses
    maxRows(Args) = MaxRows :-
        if none = Args:get_optional("max_rows") then
            MaxRows = some(defaultMaxRows)
        elseif some(r(N)) = Args:get_optional("max_rows") and N >= 1 then
            if N > hardMaxRows then
                MaxRows = some(hardMaxRows)
            else
                MaxRows = some(math::trunc(N))
            end if
        else
            % present but not a positive number: report instead of silently using the default
            MaxRows = none
        end if.

class predicates
    onecResult : (mcpSession Session, string Tool, textOf TextOf, onecQuery::outcome Outcome) -> jsonValue Result.
clauses
    onecResult(_Session, _Tool, TextOf, onecQuery::ok(Data)) = Result :-
        Result = textResult(TextOf(Data), false),
        if o(Json) = Result then
            Json:set_object("structuredContent", Data)
        end if.
    onecResult(Session, Tool, _TextOf, onecQuery::failed(Message, Details)) = textResult(Message, true) :-
        % a wrong argument has no details and gets no log line; the details of a 1C failure
        % may name the server and user: log file only
        if "" <> Details then
            Session:logDetails(string::format("% failed: %", Tool, Message), Details)
        end if.

class predicates
    dataText : (jsonObject Data) -> string Text.
    % what the model reads for the 1C tools: the JSON of the result itself
clauses
    dataText(Data) = json::asString(o(Data)).

class predicates
    connectedText : (jsonObject Data) -> string Text.
clauses
    connectedText(Data) = string::format("Connected to the 1C infobase as user %", Data:get_string("user")).

class predicates
    textResult : (string Text, boolean IsError) -> jsonValue Result.
clauses
    textResult(Text, IsError) = o(Result) :-
        Item = jsonObject::new(),
        Item:set_string("type", "text"),
        Item:set_string("text", Text),
        Result = jsonObject::new(),
        Result:set("content", a([o(Item)])),
        if true = IsError then
            Result:set("isError", t)
        else
            Result:set("isError", f)
        end if.

end implement mcpTools
