% Copyright (c) PDC A/S

namespace wwPlatform

implement meta
    open core

constants
    metaRegEx = "<meta name=\\\"(.*?)\\\" content=\\\"(.*?)\\\">".

class predicates
    getMetaLoop : (string Data, string Pattern, tuple{string HttpEquiv, string Content}* Buff) -> tuple{string HttpEquiv, string Content}*.
clauses
    getMeta(Data) = getMetaLoop(Data, metaRegEx, []).

    getMetaLoop(Data, Pattern, Buff) = Result :-
        regEx::matchFirst(Pattern, Data, true, FoundPos, FoundLen, List),
        List = [_Whole, HttpEquiv, Content | _Rest],
        !,
        NextPos = FoundPos + FoundLen,
        string::front(Data, NextPos, _First, NextData),
        Result = getMetaLoop(NextData, Pattern, [tuple(HttpEquiv, Content) | Buff]).
    getMetaLoop(_Data, _Pattern, Buff) = Buff.

end implement meta
