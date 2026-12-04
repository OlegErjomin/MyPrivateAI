implement indexToken
    open core,  commonToken

 facts
    varSet : varSet := erroneous.
    name : string := erroneous.
    fields: string* := erroneous.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(Table, Index) :-
        name := Index,
        parse::index_nd(Table, Index, _, IndexFieldNames),
        !,
        fields := IndexFieldNames,
        varSet := [
                tuple(vINDEXNAME, Index),
                tuple(vINDEXTABLENAME,Table)].
    new(Table, Index) :-
        exception::raise_error("cant create object: ", Table, "; ", Index).

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement indexToken
