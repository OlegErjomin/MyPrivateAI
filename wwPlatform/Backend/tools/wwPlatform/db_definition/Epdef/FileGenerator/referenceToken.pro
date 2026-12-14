implement referenceToken
    open core, commonToken

facts
    varSet : iToken::varSet := erroneous.
    foreignTableName: string := "".
    fields: referenceFieldPair*  := [].
    name : string  := erroneous.
    referenceProperties : string* := [].

clauses
    extentedProperties() = makeExtentedProperties(referenceProperties, varSet).

%    foreignkeylist(boolean WithNull, string* FieldList, string ForeignTable, string* ForeignFieldList, generateObject GenerateAsObject);
%    foreignkeylisttime(boolean WithNull, string* FieldList, string TimeField, string ForeignTable, string* ForeignFieldList, string TimeFieldFrom, string TimeFieldTo, generateObject GenerateAsObject).

clauses
    new(ObjectName, TableName, Reference) :-
        if Reference = dbtools::foreignkeylist(ForeignKeyPropertyList,FieldList, ForeignTable,ForeignFieldList, GenerateAsObject) then
            TimeField = "<error is not time reference>",
            TimeFieldFrom = "<error is not time reference>",
            TimeFieldTo = "<error is not time reference>",
            referenceProperties := [vNotWithTime | referenceProperties]
        elseif Reference = dbtools::foreignkeylisttime(ForeignKeyPropertyList,FieldList,TimeField, ForeignTable,ForeignFieldList,TimeFieldFrom,TimeFieldTo, GenerateAsObject) then
            referenceProperties := [vWithTime | referenceProperties]
        else
            exception::raise_error()
        end if,
        !,
        if dbtools::nullable in ForeignKeyPropertyList then
            referenceProperties := [vWithNull | referenceProperties]
        else
            referenceProperties := [vWithNull | referenceProperties]
        end if,
        if  GenerateAsObject = dbtools::objectName(FOREIGNOBJECTNAME,  FOREIGNPROLOGNAME) then
            referenceProperties := [vWithObject | referenceProperties]
        else
            referenceProperties := [vNotWithObject | referenceProperties],
            FOREIGNOBJECTNAME = string::concat("<missing objectname for reference from ", ObjectName, toString(Reference)),
            FOREIGNPROLOGNAME = string::concat("<missing classname for reference from ", ObjectName, toString(Reference))
        end if,
        name := toString(Reference),
        foreignTableName := ForeignTable,
        if parse::table_nd(TableName, _, _,_,_,_,_, _, _, FDL,VirtualFielddefList) then
        elseif parse::object_nd(ObjectName,_, _, _, _,_,_, FDL,VirtualFielddefList) then
        else
            exception::raise_error(tuple(ObjectName, TableName, Reference))
        end if,
        ZFieldList = list::zip(FieldList, ForeignFieldList),
        fields := [tuple(F, FF, ValueType, PrologType) ||
            tuple(F, FF) = list::getMember_nd(ZFieldList),
                FD = list::getMember_nd(list::append(FDL,VirtualFielddefList)),  % lookup field properties
                    F = dbtools::getFieldName(FD),
                    ValueType = dbtools::getValueType(FD),
                    PrologType = dbtools::getPrologTypeStr(FD)
                ],
        varSet := [tuple(vFOREIGNTABLENAME, foreignTableName), tuple(vFOREIGNOBJECTNAME, ForeignObjectName), tuple(vFOREIGNPROLOGNAME, FOREIGNPROLOGNAME), tuple(vTIMEFIELD, TimeField), tuple(vTIMEFIELDFROM, TimeFieldFrom), tuple(vTIMEFIELDTO, TimeFieldTo)].

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).
end implement referenceToken
