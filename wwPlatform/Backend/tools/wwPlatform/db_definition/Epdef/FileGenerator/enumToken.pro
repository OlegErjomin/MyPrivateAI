implement enumToken
    open core,  commonToken


 facts
    varSet : varSet := erroneous.
    name : string := erroneous.


clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(Name, CommentList) :-
        name := Name,
        varSet := [
                tuple(vENUMNAME, Name),
                tuple(vENUMCOMMENT, string::concatWithDelimiter(CommentList, "/"))].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).
end implement enumToken
