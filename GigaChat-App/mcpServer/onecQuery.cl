% Copyright (c) 2026 BestProlog

class onecQuery
    open core

domains
    outcome =
        ok(jsonObject Data);
        failed(string Message, string Details).
    % Message is safe to show to the model, Details is for the server log

predicates
    execute : (string QueryText, jsonObject Parameters, integer MaxRows) -> outcome Outcome.
    % runs the query over the cached connection (see onecConnection::connect) and converts the result to JSON

predicates
    safely : (function{jsonObject} Work) -> outcome Outcome.
    % is called on the connection thread with `Work`; an exception of `Work` becomes a
    % failure whose message is the 1C error text, so the model can correct its query or code

predicates
    callMethod : (comDispInterface Object, string Method, comDomains::variant* Args) -> comDomains::variant Result.
    objectOf : (comDomains::variant Value) -> comDispInterface Object.
    textOf : (comDomains::variant Value) -> string Text.
    % COM helpers, also used by onecConnection and onecExec

end class onecQuery
