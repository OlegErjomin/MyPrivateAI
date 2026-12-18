% Copyright (c) 2026 BestProlog

implement onecExec
    open core, json

constants
    % the common module of the configuration extension that executes the code, and its
    % export function. Both are described in onecExecutor\README.md
    executorModule : string = "onecExecutor".
    executorFunction : string = "ВыполнитьКод".
    % the result goes into the context of the model: a larger one is reported, not returned
    maxResultLength : charCount = 50000.

clauses
    execute(Code) = Outcome :-
        % the code runs on the thread that owns the cached connection
        Outcome = onecConnection::run({ (Ib) = run(Ib, Code) }).

class predicates
    run : (comDispInterface Ib, string Code) -> onecQuery::outcome Outcome.
    % connection thread
clauses
    run(Ib, Code) = Outcome :-
        try
            % like every COM failure, an unknown name raises
            Executor = onecQuery::objectOf(Ib:getProperty(executorModule)),
            Outcome = onecQuery::safely({ () = resultOf(onecQuery::callMethod(Executor, executorFunction, [comDomains::string(Code)])) })
        catch Trace do
            % no such module for external connections, or it is not an object; the dump goes to the log
            Outcome = onecQuery::failed(string::format(
                "The infobase has no common module % available to external connections."
                " Install the executor extension and check that the module has the flags Server and External connection (onecExecutor/README.md).",
                executorModule), exceptionDump::dumpToString(Trace))
        end try.

class predicates
    resultOf : (comDomains::variant Value) -> jsonObject Data.
clauses
    resultOf(Value) = withResult(Json) :-
        % the executor returns JSON text (see onecExecutor\Module.bsl); anything else
        % is a text of an executor that was not written for this server
        Text = onecQuery::textOf(Value),
        if some(Parsed) = parseJson(Text) then
            Json = Parsed
        else
            Json = s(Text)
        end if.

class predicates
    parseJson : (string Text) -> optional{jsonValue} Json.
clauses
    parseJson(Text) = Json :-
        try
            Json = some(json::fromString(Text))
        catch _ do
            Json = none
        end try.

class predicates
    withResult : (jsonValue Json) -> jsonObject Data.
clauses
    withResult(Json) = Data :-
        FullText = json::asString(Json),
        if string::length(FullText) > maxResultLength then
            Value = o(tooLarge(string::length(FullText)))
        else
            Value = Json
        end if,
        Data = jsonObject::new(),
        Data:set("result", Value).

class predicates
    tooLarge : (charCount Length) -> jsonObject Note.
    % replaces a result that would crowd the model's context
clauses
    tooLarge(Length) = Note :-
        Note = jsonObject::new(),
        Note:set_boolean("truncated", true),
        Note:set_string("message", string::format(
            "The result has % characters, which is too large: it was not returned. Ask for less data:"
            " select fewer rows or columns, or read tabular data with onec_query and max_rows.", Length)).

end implement onecExec
