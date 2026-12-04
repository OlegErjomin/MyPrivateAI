implement systemToken
    open core, commonToken


facts
    varSet : iToken::varSet := erroneous.
    name : string := "staff".

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new() :-
        parse::version(Version, Comment),
        varSet := [tuple(vDBVERSION, Version), tuple(vDBCOMMENT, Comment)].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement systemToken
