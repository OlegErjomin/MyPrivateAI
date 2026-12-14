% Copyright (c) Prolog Development Center A/S

implement logManager
    open core


clauses
    getEventLogger(Name) = Logger :-
        Appender = eventlogAppender::new(Name),
        Logger=iLog::new(Appender).

    getConsoleLogger() = Logger :-
        Appender = consoleAppender::new(),
        Logger=iLog::new(Appender).


end implement logManager
