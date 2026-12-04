implement groupToken
    open core, commonToken

constants
    objectGenerate : string = "generateObject".

facts
    varSet : iToken::varSet := erroneous.
    name : string := erroneous.
    groupProperties : string* := erroneous.

clauses
    extentedProperties() = makeExtentedProperties(groupProperties, varSet).

clauses
    new(GroupName, GroupDescription, GroupProperties) :-
        name := GroupName,
        groupProperties := GroupProperties,
        OPListList = [ObjectProperties ||parse::table_nd(_,_,_,GroupName,_,ObjectProperties,_, _,_,_,_)],
        OPList = list::appendList(OPListList),
        if OPname = list::getMember_nd(OPList), string::compareIgnoreCase(OPname, objectGenerate) = equal, ! then
            groupProperties := ["generate" | groupProperties]
        end if,
        varSet :=
                [tuple(vGROUPNAME, GroupName),
                tuple(vGROUPDESCRIPTION, GroupDescription)].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = doReplaceFilenameString("GROUP", strings::initCap(name), S).

    addVarSet(Set) :-
        varSet := list::append(varSet, Set).

end implement groupToken
