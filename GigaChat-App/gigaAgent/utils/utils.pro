% Copyright (c) 2026 BestProlog

implement utils
    open core

% Pairwise merge: O(n log n) instead of O(n^2) for repeated concatenation.
clauses
    joinAll([]) = "".
    joinAll([P]) = P.
    joinAll([A, B | Rest]) = joinAll(pairUp([A, B | Rest])).

class predicates
    pairUp : (string8* Parts) -> string8* Merged.
clauses
    pairUp([A, B | Rest]) = [string8::concat(A, B) | pairUp(Rest)] :-
        !.
    pairUp(Parts) = Parts.

% The separators are quoted: Windows would replace them by the ones of the locale.
clauses
    timeStamp() = string::format("% %", datePart(), timePart("HH':'mm':'ss")).

clauses
    logTimeStamp() = string::format("% %", datePart(), timePart("HH':'mm':'ss.qqq")).

class predicates
    datePart : () -> string Date.
clauses
    datePart() = time::now():formatDate("yyyy'/'MM'/'dd").

class predicates
    timePart : (string Format) -> string Time.
clauses
    timePart(Format) = time::now():formatTime(Format).

end implement utils
