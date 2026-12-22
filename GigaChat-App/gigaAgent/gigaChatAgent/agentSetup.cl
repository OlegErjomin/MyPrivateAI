% Copyright (c) 2026 BestProlog

class agentSetup
    open core, json

domains
    onecState = connected; failed; notConfigured.
    % the outcome of the 1C connection at session start; instructions/1 tells it to the model

domains
    reporter = (string Text).
    % receives the records about the 1C connection as they come: the console agent prints them,
    % the desktop agent shows them in its window

predicates
    logFileOf : (jsonValue Config, string Default) -> string LogFile.
    % @short The "logFile" value of the configuration; `Default` when it is missing, empty or not a string.
    % @end

predicates
    diagnosticEnabled : (jsonValue Config) -> boolean Enabled.
    % @short true when the configuration has "diagnostic": true.
    % @end

predicates
    connectOnec : (mcpClient Mcp, jsonValue Config, reporter Reporter) -> onecState State.
    % @short Connects the MCP server to the 1C infobase when the configuration has an "onec" section
    % with a connection string and a user, and tells `Reporter` what happens.
    % The server keeps the connection until it is stopped by the caller.
    % A failure is reported and the session goes on: onec_query then answers with an error.
    % The model does not see this call (it is no part of the conversation), so the state returns
    % to the caller and goes into the instructions.
    % @end

predicates
    instructions : (onecState State) -> string Instructions.
    % @short The system prompt for `State`.
    % @detail The model does not see connectOnec, and the descriptions of the 1C tools
    % only say that they need a connection: unless the prompt tells the model that the connection
    % is already open, it asks the user for the connection parameters on every question.
    % @end

end class agentSetup
