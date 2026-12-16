% Copyright (c) 2026 BestProlog

implement mcpSession
    open core, json

constants
    logFile : string = "mcpServer.log".
    % date, time, level and the message itself
    layout : string = "%date %time %msglevel: %msg".

facts
    initialized : boolean := false.
    clientInfo : optional{jsonValue} := none.

clauses
    new().

clauses
    log(Text) :-
        stdio::errorStream:write(Text),
        stdio::errorStream:nl(),
        pfc\log\log::write(pfc\log\log::info, Text).

clauses
    logDetails(Summary, Details) :-
        % the details may name the server and user or carry an exception dump. Only the log file gets the
        % record: the agent shows the summary on its console itself, with its own timestamp.
        pfc\log\log::writef(pfc\log\log::error, "%\n%", Summary, Details).

clauses
    logException(Context, TraceId) :-
        % the dump with the call stack goes to the log file only
        pfc\log\log::writeException(pfc\log\log::error, TraceId, Context),
        stdio::errorStream:writef("%: % (details in %)\n", Context, messageOf(TraceId), logFile).

class predicates
    messageOf : (exception::traceId TraceId) -> string Message.
    % the message of the exception, without the call stack; a message template gets its values filled in
clauses
    messageOf(TraceId) = Message :-
        Message = string::trim(exceptionDump::tryGetUserMessage(TraceId)),
        !.
    messageOf(TraceId) = Message :-
        Message = exception::tryGetExceptionDescription(TraceId),
        !.
    messageOf(_TraceId) = "Internal error".

clauses
    initLog() :-
        Appender = pfc\log\fileAppender::new(logFile),
        Appender:name := "file",
        Appender:patternlayout := layout,
        pfc\log\log::activateAppender(pfc\log\log::synchronous, Appender).

clauses
    closeLog() :-
        pfc\log\log::close().

end implement mcpSession
