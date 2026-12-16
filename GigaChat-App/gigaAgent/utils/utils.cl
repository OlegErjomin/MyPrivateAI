% Copyright (c) 2026 BestProlog

class utils
    open core

% Pairwise merge: O(n log n) instead of O(n^2) for repeated concatenation.
predicates
    joinAll : (string8* Parts) -> string8 Result.

predicates
    timeStamp : () -> string Stamp.
    % the local date and time as yyyy/MM/dd HH:mm:ss, the shape the log files use, whatever the locale

predicates
    logTimeStamp : () -> string Stamp.
    % the same with milliseconds: the stamp of a record in the log files

end class utils
