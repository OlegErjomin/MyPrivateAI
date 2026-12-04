% Copyright (c) Prolog Development Center A/S

interface ilog
    open core

domains
    level =
        fatal;%The Fatal level designates very severe error events that will presumably lead the application to abort.
        error;%The Error level designates error events that might still allow the application to continue running.
        warning;%The Warn level designates potentially harmful situations.
        info; %The Info level designates informational messages that highlight the progress of the application at coarse-grained level.
        debug. %The Debug level designates fine-grained informational events that are most useful to debug an application.

predicates
    write : (level Level, ...).
    writef : (level Level, string Format, ...).
    writeList : (level Level, string* ListOfMessages).

properties
    level : level.

end interface ilog
