implement sliceToken
    open core,  commonToken

 facts
    varSet : varSet := erroneous.
    table : string := erroneous.
    name : string := erroneous.
    fields: string* := erroneous.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(Table, Index, parse::perspective(Name, _, SliceFieldList)) :-
        name := string::write(Table, "_slice_", strings::initCap(Name)),
        table := Table,
        fields := SliceFieldList,
        varSet := [
                tuple(vSLICEINDEX,  toString(Index+1))].
%    new(Table, Index, SliceFieldList) :-
%        exception::raise_error("cant create object: ", Table, "; ", SliceFieldList, "/", Index).

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement sliceToken
