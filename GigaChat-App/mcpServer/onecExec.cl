% Copyright (c) 2026 BestProlog

class onecExec
    open core

predicates
    execute : (string Code) -> onecQuery::outcome Outcome.
    % runs `Code`, a fragment of the 1C built-in language, over the cached connection
    % (see onecConnection::connect) and returns the JSON object {result}. The code runs
    % inside the executor module of the infobase (onecExecutor\README.md): the external
    % connection itself has no methods that execute code

end class onecExec
