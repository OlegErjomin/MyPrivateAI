implement commonToken
    open core

clauses
    makeExtentedProperties(Properties, VarSet) =
        list::append(Properties,  [string::concat(Name, "=", Value) || tuple(Name, Value) = list::getMember_nd(VarSet)]).


class facts
    src : string := erroneous.

clauses
    doReplaceString(PairList, Source) = src :-
        src := Source,
        foreach tuple(Name, Value) = list::getMember_nd(PairList) do
            src := string::replaceAll(src, string::concat("(", Name, dotInitCap, ")"),  string::concat(strings::initCap(VALUE), replaceTag)),
            src := string::replaceAll(src, string::concat("(", Name, dotLower, ")"), string::concat(string::toLowerCase(Value), replaceTag)),
            src := string::replaceAll(src, string::concat("(", Name, dotUpper, ")"), string::concat(string::toUpperCase(Value), replaceTag)),
            src := string::replaceAll(src, string::concat("(", Name, dotLowerCap, ")"), string::concat(strings::lowerCap(VALUE), replaceTag)),
            src := string::replaceAll(src, string::concat("(", Name, ")"), string::concat(Value, replaceTag))
    end foreach.

clauses
    doReplaceFilenameString(Name, Value, Source) = src :-
        src := Source,
        if VALUE <> ""  then
            src := string::replaceAll(src, Name, Value, string::caseSensitive)
        end if.
end implement commonToken
