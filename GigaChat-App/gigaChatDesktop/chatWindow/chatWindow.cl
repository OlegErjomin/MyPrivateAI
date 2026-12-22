% Copyright (c) 2026 BestProlog

class chatWindow : chatWindow
    open core

constructors
    new : (window Parent).
    % @short The main window of the program: the transcript of the conversation fills it.
    % It owns the chatSession.
    % @end

predicates
    readConfig : (string FileName) -> configResult Result.
    % @short The parsed configuration file `FileName`; noConfig says why there is none.
    % @end

predicates
    logFileOf : (configResult Result, string Default) -> string LogFile.
    % @short The "logFile" of the configuration; `Default` when there is no configuration or none is named.
    % @end

predicates
    unhandled : (exception::traceId TraceId).
    % @short The exception dumper of the program (mainExe::exceptionDumper) for an exception that
    % escaped: the dump goes to the log file, and the transcript gets the one line of agentLog::report.
    % @end

end class chatWindow
