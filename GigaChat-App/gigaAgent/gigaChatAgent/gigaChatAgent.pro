% Copyright (c) 2026 BestProlog

implement gigaChatAgent
    open core, json

domains
    failedCall = failedCall(string Stamp, string Tool, string Text).
    % a tool call of the current run that failed: when, which tool, the reason

facts
    giga : gigaChatApi := erroneous.
    mcp : mcpClient := erroneous.
    systemPrompt : string := "".
    history : jsonValue* := []. % user/assistant text turns of earlier runs
    maxSteps : unsigned := 8.
    diagnostic : boolean := false.
    failedCalls : failedCall* := []. % of the current run, oldest first
    succeededTools : string* := []. % the tools of the current run that returned a result

clauses
    new(Giga, Mcp, SystemPrompt) :-
        tokenHandler := writeToken,
        lineHandler := writeLine,
        diagnosticHandler := writeDiagnostic,
        giga := Giga,
        mcp := Mcp,
        if some(true) = giga:stream then
            streaming := true
        end if,
        systemPrompt := SystemPrompt.

clauses
    reset() :-
        history := [].

    clauses
    run(UserPrompt) = Answer :-
        answerOpen := false,
        lineOpen := false,
        failedCalls := [],
        succeededTools := [],
        Functions = toGigaFunctions(mcp:listTools()),
        UserMsg = message("user", UserPrompt),
        Start = list::append(systemMessages(), list::append(history, [UserMsg])),
        try
            Answer = step(Functions, Start, 0)
        finally
            % also when the run ends with an exception: the reasons are complete at this point only
            showUnrecovered()
        end try,
        history := list::append(history, [UserMsg, message("assistant", Answer)]).

% One model round trip. If the model asks for a function, run it and recurse with the result appended.
% HTTP errors (including the one-time re-authentication after a 401) are handled in gigaChatApi;
% a request that still fails there raises a user exception.
predicates
    step : (jsonValue* Functions, jsonValue* Messages, unsigned Depth) -> string Answer.
clauses
    step(_Functions, _Messages, Depth) = shown("Too many tool calls, giving up.") :-
        Depth >= maxSteps,
        !.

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
        !,
        if some(FC) = Msg:get_object_optional("function_call") then
            Name = FC:get_string("name"),
            Args = argumentsOf(FC),
            log(string::format("tool call: % %", Name, json::asString(o(loggedArgs(Args))))),
            ToolText = runTool(Name, Args),
            log(string::format("tool result: %", ToolText)),
            % the assistant message is sent back verbatim (it may carry functions_state_id)
            Next = list::append(Messages, [o(Msg), functionMessage(Name, ToolText)]),
            Answer = step(Functions, Next, Depth + 1)
        else
            Answer = Msg:get_string("content")
        end if.

    step(_Functions, _Messages, _Depth) = shown("Malformed response.").

% Runs the tool; failures are reported to the model as text instead of aborting the whole run, and noted
% through the lineHandler: the answer of the model does not have to mention them.
predicates
    runTool : (string Name, jsonObject Args) -> string Text.
clauses
    runTool(Name, Args) = Text :-
        try
            Text0 = mcp:callTool(Name, Args, IsError),
            if true = IsError then
                Text = string::concat("Tool error: ", Text0),
                noteFailure(Name, Text0)
            else
                Text = Text0,
                noteSuccess(Name)
            end if
        catch TraceId do
            % the call stack goes to the log file; the model only gets the message of the exception
            Message = agentLog::messageOf(TraceId),
            agentLog::dump(string::format("Tool call failed: %", Name), TraceId),
            Text = string::format("Tool call failed: %", Message),
            noteFailure(Name, Message)
        end try.

% A failed call gets one short record at once. A model that corrects its query after an error is the
% normal case, and the reasons would then only distract from the answer. They are kept for
% showUnrecovered, which reports them after the run for every tool that did not return a result once.
predicates
    noteFailure : (string Tool, string Text).
clauses
    noteFailure(Tool, Text) :-
        failedCalls := list::append(failedCalls, [failedCall(utils::logTimeStamp(), Tool, Text)]),
        % the reason is always in the log file, also when nobody looks at the records
        agentLog::warn(string::format("% failed: %", Tool, Text)),
        showLine(string::format("warn: %: запрос неудачен, попробую по-другому", Tool)).

predicates
    noteSuccess : (string Tool).
clauses
    noteSuccess(Tool) :-
        if not(list::isMember(Tool, succeededTools)) then
            succeededTools := [Tool | succeededTools]
        end if.

predicates
    showUnrecovered : ().
    % after the run: the reasons of the failed calls of every tool without a single result
clauses
    showUnrecovered() :-
        foreach Tool = list::getMember_nd(failedTools(failedCalls)) do
            showUnrecovered(Tool)
        end foreach.

class predicates
    failedTools : (failedCall* Calls) -> string* Tools.
    % the tools of the failed calls, in the order of their first failure
clauses
    failedTools([]) = [].
    failedTools([failedCall(_Stamp, Tool, _Text) | Rest]) = Tools :-
        Others = failedTools(Rest),
        Tools = if list::isMember(Tool, Others) then Others else [Tool | Others] end if.

class predicates
    reasons : (string Tool, failedCall* Calls) -> failedCall* OfTool.
clauses
    reasons(_Tool, []) = [].
    reasons(Tool, [Call | Rest]) = OfTool :-
        failedCall(_Stamp, Name, _Text) = Call,
        Tail = reasons(Tool, Rest),
        OfTool = if Tool = Name then [Call | Tail] else Tail end if.

predicates
    showUnrecovered : (string Tool).
clauses
    showUnrecovered(Tool) :-
        if not(list::isMember(Tool, succeededTools)) then
            Unrecovered = reasons(Tool, failedCalls),
            showLine(string::format("error: %: все попытки неудачны (%), причины:", Tool, list::length(Unrecovered))),
            foreach Call = list::getMember_nd(Unrecovered) do
                failedCall(Stamp, _Name, Text) = Call,
                showLine(Stamp, string::format("error: % failed: %", Tool, Text))
            end foreach
        end if.

predicates
    showLine : (string Text).
    showLine : (string Stamp, string Text).
    % one service record, handed to the lineHandler
clauses
    showLine(Text) :-
        showLine(utils::logTimeStamp(), Text).
    showLine(Stamp, Text) :-
        lineHandler(Stamp, Text).

predicates
    writeLine : lineCallback.
    % the default lineHandler: the console, shaped like the record the server writes to its log;
    % it starts on a new line, also after streamed text
clauses
    writeLine(Stamp, Text) :-
        if true = lineOpen then
            console::write("\n")
        end if,
        console::writef("% %\n", Stamp, Text),
        lineOpen := false.

% ---------------------------------------------------------------- JSON helpers
class predicates
    toGigaFunctions : (jsonValue* McpTools) -> jsonValue* Functions.
clauses
    toGigaFunctions([]) = [].
    toGigaFunctions([o(T) | Rest]) = [o(F) | toGigaFunctions(Rest)] :-
        !,
        Description = if some(D) = T:get_string_optional("description") then D else "" end if,
        F = jsonObject::new(),
        F:set_string("name", T:get_string("name")),
        F:set_string("description", Description),
        F:set("parameters", T:get("inputSchema")). % MCP inputSchema is already JSON Schema
    toGigaFunctions([_ | Rest]) = toGigaFunctions(Rest).

class predicates
    argumentsOf : (jsonObject FunctionCall) -> jsonObject Args.
clauses
    argumentsOf(FC) = Args :-
        Value = FC:get("arguments"),
        if o(Obj) = Value then
            Args = Obj
        elseif s(Text) = Value and o(Obj2) = json::fromString(Text) then
            Args = Obj2 % some models/versions send the arguments as a JSON string
        else
            Args = jsonObject::new()
        end if.

class predicates
    message : (string Role, string Content) -> jsonValue Message.
clauses
    message(Role, Content) = o(M) :-
        M = jsonObject::new(),
        M:set_string("role", Role),
        M:set_string("content", Content).

% GigaChat expects the content of a function message to be a JSON string.
class predicates
    functionMessage : (string Name, string Text) -> jsonValue Message.
clauses
    functionMessage(Name, Text) = o(M) :-
        Payload = jsonObject::new(),
        Payload:set_string("result", Text),
        M = jsonObject::new(),
        M:set_string("role", "function"),
        M:set_string("name", Name),
        M:set_string("content", json::asString(o(Payload))).

predicates
    systemMessages : () -> jsonValue* Messages.
clauses
    systemMessages() = [] :-
        "" = systemPrompt,
        !.
    systemMessages() = [message("system", systemPrompt)].

/******************************************************************************************
    Streaming support
******************************************************************************************/
facts
    streaming : boolean := false.
    tokenHandler : tokenCallback := erroneous. % new installs the default
    lineHandler : lineCallback := erroneous. % new installs the default
    diagnosticHandler : tokenCallback := erroneous. % new installs the default
    answerOpen : boolean := false. % true once the timestamp of the current answer is on the console
    lineOpen : boolean := false. % true while text was written to the console line and it is not ended

facts
    accContent : string := "".
    accFcName : string := "".
    accArgsObj : optional{jsonObject} := none.
    accArgsText : string := "".
    accStateId : optional{string} := none.
    hasFc : boolean := false.

predicates
    writeToken : tokenCallback.
    % the default tokenHandler: the console, with one timestamp per answer
clauses
    writeToken(Token) :-
        if false = answerOpen then
            % one timestamp per answer, in front of its first token
            answerOpen := true,
            console::writef("[%] ", utils::timeStamp())
        end if,
        console::write(Token),
        lineOpen := if string::hasSuffix(Token, "\n") then false else true end if.

predicates
    shown : (string Text) -> string Text.
    % an answer that did not arrive as tokens is handed to the tokenHandler like one, so that it is not lost in streaming mode
clauses
    shown(Text) = Text :-
        if true = streaming then
            tokenHandler(Text)
        end if.

predicates
    complete : (jsonObject Req) -> jsonObject Msg determ.
clauses
    complete(Req) = Msg :-
        if true = streaming then
            accContent := "",
            accFcName := "",
            accArgsObj := none,
            accArgsText := "",
            accStateId := none,
            hasFc := false,
            giga:chatStream(o(Req), onChunk),
            Msg = accumulatedMessage()
        else
            o(Resp) = giga:chat(o(Req)),
            a([o(Choice) | _]) = Resp:get("choices"),
            Msg = Choice:get_object("message")
        end if.

predicates
    onChunk : (jsonObject Chunk).
clauses
    onChunk(Chunk) :-
        some(a([o(Choice) | _])) = Chunk:get_optional("choices"),
        some(Delta) = Choice:get_object_optional("delta"),
        !,
        if some(Text) = Delta:get_string_optional("content") and "" <> Text then
            accContent := string::concat(accContent, Text),
            tokenHandler(Text)
        end if,
        if some(FC) = Delta:get_object_optional("function_call") then
            hasFc := true,
            if some(N) = FC:get_string_optional("name") and "" <> N then
                accFcName := N
            end if,
            % arguments: either a complete object or JSON text arriving in pieces
            Args = FC:get_optional("arguments"),
            if some(o(O)) = Args then
                accArgsObj := some(O)
            elseif some(s(T)) = Args then
                accArgsText := string::concat(accArgsText, T)
            end if
        end if,
        if some(Id) = Delta:get_string_optional("functions_state_id") then
            accStateId := some(Id)
        end if.
    onChunk(_Chunk). % usage-only or unknown chunk

predicates
    accumulatedMessage : () -> jsonObject Msg.
clauses
    accumulatedMessage() = Msg :-
        Msg = jsonObject::new(),
        Msg:set_string("role", "assistant"),
        Msg:set_string("content", accContent),
        if true = hasFc then
            FC = jsonObject::new(),
            FC:set_string("name", accFcName),
            FC:set_object("arguments", streamedArgs()),
            Msg:set_object("function_call", FC)
        end if,
        if some(Id) = accStateId then
            Msg:set_string("functions_state_id", Id)
        end if.

predicates
    streamedArgs : () -> jsonObject Args.
clauses
    streamedArgs() = Obj :-
        some(Obj) = accArgsObj,
        !.
    streamedArgs() = Obj :-
        "" <> accArgsText,
        o(Obj) = json::fromString(accArgsText),
        !.
    streamedArgs() = jsonObject::new().

% Diagnostic output of the MCP communication, only when `diagnostic` is true.
predicates
    log : (string Text).
clauses
    log(Text) :-
        if true = diagnostic then
            diagnosticHandler(Text)
        end if.

predicates
    writeDiagnostic : tokenCallback.
    % the default diagnosticHandler: stderr, one line per record
clauses
    writeDiagnostic(Text) :-
        stdio::errorStream:write(Text),
        stdio::errorStream:nl().

class predicates
    loggedArgs : (jsonObject Args) -> jsonObject LoggedArgs.
    % a copy of `Args` for the log: the tool itself must keep receiving the real values
clauses
    loggedArgs(Args) = LoggedArgs :-
        LoggedArgs = Args:clone(false),
        maskSecret(LoggedArgs, "pwd"),
        maskSecret(LoggedArgs, "password").

class predicates
    maskSecret : (jsonObject Args, string Key).
clauses
    maskSecret(Args, Key) :-
        if some(_) = Args:get_string_optional(Key) then
            Args:set_string(Key, "***")
        end if.

end implement gigaChatAgent
