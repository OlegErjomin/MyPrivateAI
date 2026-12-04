implement ppToken
    open core,   dbtools, commonToken

 facts
    varSet : varSet.
    name : string.

clauses
    extentedProperties() = makeExtentedProperties([], varSet).

clauses
    new(Name, PrologType, TableList, Comment, CommonPropertyList) :-
        name := Name,
        PropertyListStr = string::concat("[", string::concatWithDelimiter([string::concat(P, "Property") || fieldProperty(P) in CommonPropertyList], ","),"]"),
        if "dataGuardExtraTable" in TableList and TableListStr0 = toString(list::difference(TableList,["dataGuardExtraTable"])) and string::hasSuffix(TableListStr0, "]", Front) then
            TableListStr = string::write(Front, "| dataGuardExtraTables_", strings::initcap(Name), "]")
        else
            TableListStr = toString(TableList)
        end if,
        varSet := [
                tuple(vPPNAME, Name),
                tuple(vPPTYPE, PrologType),
                tuple(vPPTABLELIST, string::toLowerCase(TableListStr)),
                tuple(vPPCOMMENT, Comment),
                tuple(vPPPROPERTYLIST, PropertyListStr)].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement ppToken
