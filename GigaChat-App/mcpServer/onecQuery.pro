% Copyright (c) 2026 BestProlog

implement onecQuery
    open core, json

constants
    maxMessageLength : charCount = 1500.
    % the field of a failed COM call in the dump; the 1C error description follows it
    comDescription : string = "COM Description = ".

clauses
    execute(QueryText, Parameters, MaxRows) = Outcome :-
        % the query runs on the thread that owns the cached connection
        Outcome = onecConnection::run({ (Ib) = safely({ () = runQuery(Ib, QueryText, Parameters, MaxRows) }) }).

clauses
    safely(Work) = Outcome :-
        try
            Outcome = ok(Work())
        catch Trace do
            Dump = exceptionDump::dumpToString(Trace),
            Outcome = failed(errorText(Trace, Dump), Dump)
        end try.

class predicates
    errorText : (exception::traceId Trace, string Dump) -> string Text.
    % what the model may read: the 1C error description from the dump, or the message
    % of an exception raised by this server itself
clauses
    errorText(Trace, Dump0) = Text :-
        Dump = string::replaceAll(Dump0, "\r", ""),
        if Start = string::search(Dump, comDescription) then
            % the description is the 1C message and the fragment of the query it names, up to the empty line
            Rest = string::fromPosition(Dump, Start + string::length(comDescription)),
            Description = if End = string::search(Rest, "\n\n") then string::subString(Rest, 0, End) else Rest end if,
            if string::length(Description) > maxMessageLength then
                Text = string::subString(Description, 0, maxMessageLength)
            else
                Text = Description
            end if
        elseif Line = firstLine(exceptionDump::tryGetUserMessage(Trace)), "" <> Line then
            % no 1C description: what this server or COM says about the call
            Text = Line
        else
            % without either the dump may contain the server and user: log it only
            Text = "The 1C call failed. See the server log for details."
        end if.

class predicates
    firstLine : (string Text) -> string Line.
clauses
    % the message of a COM failure is followed by the descriptors of the call: the model needs the message only
    firstLine(Text) = string::trim(list::nth(0, string::split(Text, "\n"))).

% ---------------------------------------------------------------------------
% 1C query. Runs on the connection thread with the cached connection `Ib`.
class predicates
    runQuery : (comDispInterface Ib, string QueryText, jsonObject Parameters, integer MaxRows) -> jsonObject Data.
clauses
    runQuery(Ib, QueryText, Parameters, MaxRows) = Data :-
        Query = objectOf(callMethod(Ib, "NewObject", [comDomains::string("Query")])),
        Query:setProperty("Text", comDomains::string(QueryText)),
        foreach tuple(ParameterName, ParameterValue) = Parameters:getAll_nd() do
            runMethod(Query, "SetParameter", [comDomains::string(ParameterName), toVariant(Ib, ParameterValue)])
        end foreach,
        QueryResult = objectOf(callMethod(Query, "Execute", [])),
        Table = objectOf(callMethod(QueryResult, "Unload", [])),
        Columns = objectOf(Table:getProperty("Columns")),
        ColumnCount = integerOf(Ib, callMethod(Columns, "Count", [])),
        Names = [ columnName(Columns, I) || I = std::fromTo(0, ColumnCount - 1) ],
        TotalRows = integerOf(Ib, callMethod(Table, "Count", [])),
        if TotalRows > MaxRows then
            RowCount = MaxRows,
            Truncated = t
        else
            RowCount = TotalRows,
            Truncated = f
        end if,
        Rows = [ rowToJson(Ib, Table, Names, J) || J = std::fromTo(0, RowCount - 1) ],
        ColumnList = [ s(Name) || Name = list::getMember_nd(Names) ],
        Data = jsonObject::new(),
        Data:set_array("columns", ColumnList),
        Data:set_array("rows", Rows),
        Data:set("rowCount", r(RowCount)),
        Data:set("totalRows", r(TotalRows)),
        Data:set("truncated", Truncated).

class predicates
    columnName : (comDispInterface Columns, integer Index) -> string Name.
clauses
    columnName(Columns, Index) = textOf(Column:getProperty("Name")) :-
        Column = objectOf(callMethod(Columns, "Get", [comDomains::integer(Index)])).

class predicates
    rowToJson : (comDispInterface Ib, comDispInterface Table, string* Names, integer Index) -> jsonValue Row.
clauses
    rowToJson(Ib, Table, Names, Index) = o(Json) :-
        Row = objectOf(callMethod(Table, "Get", [comDomains::integer(Index)])),
        Json = jsonObject::new(),
        fillRow(Ib, Row, Names, 0, Json).

class predicates
    fillRow : (comDispInterface Ib, comDispInterface Row, string* Names, integer Column, jsonObject Json).
clauses
    fillRow(_, _, [], _, _).
    fillRow(Ib, Row, [Name | Names], Column, Json) :-
        Value = callMethod(Row, "Get", [comDomains::integer(Column)]),
        Json:set(Name, toJson(Ib, Value)),
        fillRow(Ib, Row, Names, Column + 1, Json).

% ---------------------------------------------------------------------------
% 1C value -> JSON
class predicates
    toJson : (comDispInterface Ib, comDomains::variant Value) -> jsonValue Json.
clauses
    toJson(_, Value) = s(Text) :-
        comDomains::string(Text) = Value,
        !.
    toJson(_, Value) = t :-
        comDomains::boolean(true) = Value,
        !.
    toJson(_, Value) = f :-
        comDomains::boolean(false) = Value,
        !.
    toJson(_, Value) = r(Number) :-
        comDomains::integer(Number) = Value,
        !.
    toJson(Ib, Value) = referenceToJson(Ib, Value) :-
        comDomains::iDispatch(_) = Value,
        !.
    toJson(Ib, Value) = Json :-
        % remaining cases: NULL, Undefined, dates, non-integer numbers
        if "" = textOf(callMethod(Ib, "String", [Value])) then
            % NULL, Undefined and the empty date
            Json = n
        else
            Xml = textOf(callMethod(Ib, "XMLString", [Value])),
            if Number = tryToTerm(real, Xml) then
                Json = r(Number)
            else
                % dates arrive as yyyy-mm-ddThh:mm:ss
                Json = s(Xml)
            end if
        end if.

class predicates
    referenceToJson : (comDispInterface Ib, comDomains::variant Value) -> jsonValue Json.
clauses
    referenceToJson(Ib, Value) = o(Json) :-
        Json = jsonObject::new(),
        Json:set_string("presentation", textOf(callMethod(Ib, "String", [Value]))),
        try
            % references and enumerations: can be passed back as a parameter
            TypeInfo = objectOf(callMethod(Ib, "XMLTypeOf", [Value])),
            TypeName = textOf(TypeInfo:getProperty("TypeName")),
            Id = textOf(callMethod(Ib, "XMLString", [Value])),
            Json:set_string("type", TypeName),
            Json:set_string("value", Id)
        catch _ do
            % other objects (e.g. nested tables) keep the presentation only
            succeed
        end try.

% ---------------------------------------------------------------------------
% JSON -> 1C parameter value
class predicates
    toVariant : (comDispInterface Ib, jsonValue Json) -> comDomains::variant Value.
clauses
    toVariant(_, s(Text)) = comDomains::string(Text) :-
        !.
    toVariant(_, t) = comDomains::boolean(true) :-
        !.
    toVariant(_, f) = comDomains::boolean(false) :-
        !.
    toVariant(Ib, r(Number)) = xmlValue(Ib, "Number", toString(Number)) :-
        !.
    toVariant(Ib, a(Items)) = ArrayValue :-
        !,
        ArrayValue = callMethod(Ib, "NewObject", [comDomains::string("Array")]),
        Array = objectOf(ArrayValue),
        foreach Item = list::getMember_nd(Items) do
            runMethod(Array, "Add", [toVariant(Ib, Item)])
        end foreach.
    toVariant(Ib, o(Json)) = xmlValue(Ib, TypeName, Text) :-
        some(s(TypeName)) = Json:get_optional("type"),
        some(s(Text)) = Json:get_optional("value"),
        !.
    toVariant(_, _) = _ :-
        exception::raise_user("Unsupported query parameter value", []).

class predicates
    xmlValue : (comDispInterface Ib, string TypeName, string Text) -> comDomains::variant Value.
clauses
    xmlValue(Ib, TypeName, Text) = callMethod(Ib, "XMLValue", [Type, comDomains::string(Text)]) :-
        Type = callMethod(Ib, "Type", [comDomains::string(TypeName)]).

% ---------------------------------------------------------------------------
% COM helpers. callMethod, objectOf and textOf are declared in onecQuery.cl: onecConnection and onecExec use them too.
clauses
    callMethod(Object, Method, Args) = list::nth(0, Outputs) :-
        Outputs = Object:invokeMethodWithOutput(Method, list::map(Args, { (A) = comDomains::in(A) })).

class predicates
    runMethod : (comDispInterface Object, string Method, comDomains::variant* Args).
clauses
    runMethod(Object, Method, Args) :-
        _ = Object:invokeMethodWithOutput(Method, list::map(Args, { (A) = comDomains::in(A) })).

clauses
    objectOf(Value) = comDispInterface::new(Dispatch) :-
        comDomains::iDispatch(Dispatch) = Value,
        !.
    objectOf(_) = _ :-
        exception::raise_user("1C returned a value where an object was expected", []).

clauses
    textOf(Value) = Text :-
        comDomains::string(Text) = Value,
        !.
    textOf(_) = _ :-
        exception::raise_user("1C returned a value where a string was expected", []).

class predicates
    integerOf : (comDispInterface Ib, comDomains::variant Value) -> integer Number.
clauses
    integerOf(_, Value) = Number :-
        comDomains::integer(Number) = Value,
        !.
    integerOf(Ib, Value) = toTerm(integer, textOf(callMethod(Ib, "XMLString", [Value]))).

end implement onecQuery
