% Copyright (c) 2026 BestProlog

interface mcpSession
    open core, json

domains
    mcpMethod = (mcpSession Context, jsonObject ArgumentMap) -> jsonValue Result.

properties
    initialized : boolean.
    clientInfo : optional{json::jsonValue}.

%predicates
%    sendNotification : (string Method, json::jsonValue Params). % server -> client, writes to stdout
predicates
    log : (string Text).
    % a diagnostic line: to the log file and to stderr (the agent's console), never stdout
    logDetails : (string Summary, string Details).
    % a failed tool call: `Summary` and `Details` (may name the server and user) go to the log file only;
    % the agent shows the summary on its console itself
    logException : (string Context, exception::traceId TraceId).
    % an exception: `Context` and the message of the exception to stderr, the full dump only to the log file

end interface mcpSession
