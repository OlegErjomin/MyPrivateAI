% Copyright (c) 2026 BestProlog

class onecConnection
    open core

domains
    job = (comDispInterface Ib) -> onecQuery::outcome Job.
    % runs on the connection thread with the cached connection `Ib`

predicates
    connect : (string ConnectionString, string Usr, string Pwd) -> onecQuery::outcome Outcome.
    % connects to the 1C infobase through V83.COMConnector and keeps the connection for the
    % rest of the process lifetime. An empty parameter reuses the value of an earlier call.
    % A successful call replaces the cached connection.

predicates
    run : (job Job) -> onecQuery::outcome Outcome.
    % runs `Job` on the connection thread; without a connection the outcome is a failure
    % that says to call `connect` first

predicates
    shutdown : ().
    % releases the cached connection and stops the connection thread

end class onecConnection
