% Copyright (c) 2026 BestProlog

class agentLog
    open core

constants
    defaultLogFile : string = "gigaAgent.log".
    % used when the configuration has no "logFile"

predicates
    init : (string LogFile).
    % starts the log file `LogFile` in the working directory (pfc\log) and writes the first record

predicates
    close : ().

predicates
    dump : (string Context, exception::traceId TraceId).
    % writes the full information about the exception, with the call stack, to the log file

predicates
    messageOf : (exception::traceId TraceId) -> string Message.
    % the message of the exception, without the call stack; a message template gets its values filled in

predicates
    warn : (string Message).
    % writes one record of the level warn to the log file

predicates
    report : (string Context, exception::traceId TraceId) -> string Line.
    % dump/2; `Line` is what to show: `Context`, the message of the exception and where the dump is

end class agentLog
