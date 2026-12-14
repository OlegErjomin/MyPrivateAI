implement indexFieldToken
    open core, commonToken


 facts
    varSet : varSet := erroneous.
    name : string := erroneous.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(OptDbFormat, Field) :-
        name := dbtools::getFieldName(Field),
        varSet := [
                tuple( vINDEXFIELDNAME, name)],
        if OptDbFormat = some(Format) then
            DbName = parse::fieldname_map(Format, name),
            addVarSet([tuple(vDBINDEXFIELDNAME, DbName)])
        end if.

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement indexFieldToken
