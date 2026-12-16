% Copyright (c) 2026 BestProlog

implement main
    open core, json, async\async

constants
    internalError : string = "Internal error, see mcpServer.log".

class facts
    api : jsonRpcApiMap{mcpSession} := erroneous.
    session : mcpSession := erroneous.

clauses
    run() :-
        CP = commandLineParser::new(),
        CP:acceptEmpty := true,
        CP:addOption_help("-help"),
        % define command line options here
        if ErrorMessage = CP:parse():isSome() then
            stdio::errorStream:write(ErrorMessage),
            programControl::setApplicationExitCode(2)
        else
            % place your own code here
            _Result = exe_native::coInitializeEx(null, 0),
            initApi(),
            mcpSession::initLog(),
            try
                serve()
            finally
                % stdin is closed, the client is gone or the server failed: release the 1C connection and stop its thread
                onecConnection::shutdown(),
                mcpSession::closeLog()
            end try,
            exe_native::coUninitialize()
        end if.

class predicates
    initApi : ().
clauses
    initApi() :-
        session := mcpSession::new(),
        Api = jsonRpcApiMap{mcpSession}::new(),
        Api:setProc_name("initialize", onInitialize),
        Api:setProc_name("server/discover", onServerDiscover),
        mcpTools::register(Api),
        api := Api.
% Framing: MCP stdio uses newline-delimited JSON, one message per line, UTF-8.
% It does not use Content-Length headers like LSP does.
% Messages must not contain raw newlines, so serialize compactly.

class predicates
    serve : ().
clauses
    serve() :-
        % processRequest catches the exception of a single request. What escapes from there ends the
        % server; it goes to the log file instead of the default dump on stderr.
        try
            runStdio()
        catch TraceId do
            session:logException("Fatal error, the server stops", TraceId),
            programControl::setApplicationExitCode(1)
        end try.

class predicates
    runStdio : ().
clauses
    runStdio() :-
        stdio::inputStream:setMode(stream::utf8_mode),
        stdio::outputStream:setMode(stream::utf8_mode),
        loop(stdio::inputStream).

class predicates
    loop : (inputStream Stream).
    processLine : (string Input).
    processRequest : (jsonValue Request).
    parseRequest : (string Line) -> jsonValue Request.
    writeResponse : (jsonValue Response).
    writeRequestError : (jsonValue Request, integer Code, string Message).
    writeError : (jsonValue Id, integer Code, string Message).

clauses
    loop(Stream) :-
        if Stream:endOfStream() then
            % stdin closed: the client is gone, exit cleanly
            succeed()
        else
            Line = Stream:readLine(),
            if Line <> "" then
                processLine(Line)
            end if,
            loop(Stream)
        end if.

    processLine(Line) :-
        Request = parseRequest(Line),
        if n = Request then
            writeError(n, -32700, "Parse error")
        elseif o(_) = Request then
            processRequest(Request)
        else
            writeError(n, -32600, "Invalid Request")
        end if.

    processRequest(Request) :-
        try
            addMissingParams(Request),
            Future = submit({  = api:callApi_async(session, Request) }),
            Result = Future:getResult(),
            if async\futureDomains::success_(Response) = Result then
                writeResponse(Response)
            else
                writeRequestError(Request, -32603, internalError)
            end if
        catch TraceId do
            session:logException("Error processing request", TraceId),
            writeRequestError(Request, -32603, internalError)
        end try.

    parseRequest(Line) = Request :-
        try
            Request = json::fromString(Line)
        catch TraceId do
            session:logException("Error parsing request", TraceId),
            Request = n
        end try.

    writeResponse(Response) :-
        if n <> Response then
            Output = stdio::outputStream,
            Output:write(json::asString(Response), "\n"),
            Output:flush()
        end if.

    writeRequestError(Request, Code, Message) :-
        % notifications carry no id and must not receive a response
        if o(Obj) = Request, some(Id) = Obj:get_optional("id") then
            writeError(Id, Code, Message)
        end if.

    writeError(Id, Code, Message) :-
        Error = jsonObject::new(),
        Error:set_integer("code", Code),
        Error:set_string("message", Message),
        Response = jsonObject::new(),
        Response:set_string("jsonrpc", "2.0"),
        Response:set("id", Id),
        Response:set_object("error", Error),
        writeResponse(o(Response)).

class predicates
    addMissingParams : (jsonValue Request).
clauses
    addMissingParams(o(Obj)) :-
        none = Obj:get_optional("params"),
        !,
        Obj:set_object("params", jsonObject::new()).
    addMissingParams(_).

class predicates
    onInitialize : mcpSession::mcpMethod.
clauses
    onInitialize(Session, _Args) = o(Result) :-
        Session:initialized := true,
        Result = jsonObject::new(),
        Result:set_string("protocolVersion", "2024-11-05"),
        Caps = jsonObject::new(),
        Caps:set_object("tools", jsonObject::new()),
        Result:set_object("capabilities", Caps),
        Info = jsonObject::new(),
        Info:set_string("name", "mcpServer"),
        Info:set_string("version", "0.1"),
        Result:set_object("serverInfo", Info).

% class predicates
%     onInitialized : (mcpSession Session, jsonObject Args).
% clauses
%     onInitialized(_Session, _Args) :-
%         session:log("client initialized").
class predicates
    onServerDiscover : mcpSession::mcpMethod.
clauses
    onServerDiscover(_Session, _ArgumentMap) = o(Result) :-
        Result = jsonObject::new(),
        Result:set_string("resultType", "complete"),
        Result:set_array("supportedVersions", [s("2026-07-28")]),
        Caps = jsonObject::new(),
        Caps:set_object("tools", jsonObject::new()),
        Result:set_object("capabilities", Caps),
        Meta = jsonObject::new(),
        Info = jsonObject::new(),
        Info:set_string("name", "mcpServer"),
        Info:set_string("version", "0.1"),
        Meta:set_object("io.modelcontextprotocol/serverInfo", Info),
        Result:set_object("_meta", Meta),
        Result:set_string("instructions", "This is sample BestProlog MCP server").

end implement main

goal
    %mainExe::run(main::run, exe_api::multiThread).
    console::runUtf8(main::run).
