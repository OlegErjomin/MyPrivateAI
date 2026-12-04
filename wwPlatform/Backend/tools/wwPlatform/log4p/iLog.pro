% Copyright (c) Prolog Development Center A/S

implement iLog
    open core

facts
    appender : iAppend.
    level : level := debug.

clauses
    new(Appender) :-
        appender := Appender.

clauses
    write(Level,...):-
        if levelincluded(Level,level) then
            appender:write(Level, ...)
        end if.

    writeF(Level, Format, ...):-
        if levelincluded(Level,level) then
            appender:writef(Level, Format, ...)
        end if.

    writeList(Level,List):-
        if levelincluded(Level,level) then
            appender:writeList(Level, List)
        end if.

predicates
    levelincluded : (level LevelAsParm,level SetLevel) determ.
clauses
    levelincluded(fatal,_):-!.
    levelincluded(_,fatal):-!, fail.
    levelincluded(error,_):-!.
    levelincluded(_,error):-!, fail.
    levelincluded(warning,_):-!.
    levelincluded(_,warning):-!, fail.
    levelincluded(info,_):-!.
    levelincluded(_,info):-!, fail.
    levelincluded(_,_).


end implement iLog
