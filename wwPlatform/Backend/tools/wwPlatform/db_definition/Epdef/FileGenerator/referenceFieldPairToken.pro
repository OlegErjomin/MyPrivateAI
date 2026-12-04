implement referenceFieldPairToken
    open core, val,   commonToken

 facts
    varSet : varSet := erroneous.
    name : string := erroneous.
    rpProperties : string* := erroneous.

clauses
    extentedProperties() = makeExtentedProperties(rpProperties, varSet).

clauses
    new(tuple(FieldName, ForeignFieldName, ValueType, PrologType)) :-
        name := FieldName,
        rpProperties := [],
        if I = list::tryGetIndex(ValueType, fieldToken::vtLIst) then
            V = list::nth(I, fieldToken::vList),
            PrologTypeName = list::nth(I, fieldToken::vTypenameList)
        else
            V = "",
            PrologTypeName = "<error TYPENAME>"
        end if,
        varSet := [
                tuple(vVALUEFUNCTOR, V),
                tuple(vPROPERTYTYPE, PrologType),
                tuple(vFOREIGNFIELDNAME, ForeignFieldName),
                tuple(vFIELDNAME, FieldName),
                tuple(vPROLOGTYPENAME, PrologTypeName),
                tuple(vVALUETYPE, toString(ValueType))].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement referenceFieldPairToken