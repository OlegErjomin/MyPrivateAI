% Copyright (c) 2026 BestProlog

implement agentLog
    open core

constants
    % date, time, level and the message itself
    layout : string = "%date %time %msglevel: %msg".

class facts
    logFile : string := defaultLogFile.

clauses
    init(LogFile) :-
        logFile := LogFile,
        Appender = pfc\log\fileAppender::new(LogFile),
        Appender:name := "file",
        Appender:patternlayout := layout,
        pfc\log\log::activateAppender(pfc\log\log::synchronous, Appender),
        % the first record creates the file, and it separates the runs in a log that only grows
        pfc\log\log::write(pfc\log\log::info, "Log started"),
        % a file appender that cannot open its file removes itself without a word
        if [] = pfc\log\log::getAcivatedAppenders() then
            console::writef("Can't write the log file %\n", LogFile)
        end if.

clauses
    close() :-
        pfc\log\log::close().

clauses
    dump(Context, TraceId) :-
        pfc\log\log::writeException(pfc\log\log::error, TraceId, Context).

clauses
    warn(Message) :-
        pfc\log\log::write(pfc\log\log::warn, Message).

clauses
    messageOf(TraceId) = Message :-
        Message = string::trim(exceptionDump::tryGetUserMessage(TraceId)),
        !.
    messageOf(TraceId) = Message :-
        Message = exception::tryGetExceptionDescription(TraceId),
        !.
    messageOf(_TraceId) = "Internal error".

clauses
    report(Context, TraceId) = Line :-
        dump(Context, TraceId),
        Line = string::format("%: % (details in %)", Context, messageOf(TraceId), logFile).

end implement agentLog
