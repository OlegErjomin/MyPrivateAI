% Copyright PDC

namespace wwPlatform

implement common

constants
    maxNameLength = 100.

clauses
    checkNameLength(Name) :-
        if string::length(Name) > maxNameLength then
            serviceException::userErrorf("Name too long=\"%\", Max=%", Name, maxNameLength)
        end if.

end implement common
