implement objectToken
    open core, commonToken

facts
    varSet : iToken::varSet := erroneous.
    tableProperties: string* := erroneous.
    references : dbtools::tablereference* := [].
    fdl: dbtools::fieldDef_list := erroneous.
    realSliceList : parse::perspectiveSlice* := [].
    virtualFdl: dbtools::fieldDef_list := erroneous.
    ppl: parse::prologProperty* := erroneous.
    name : string  := erroneous.
    tableName : string  := erroneous.
    objectMask: string  := erroneous.

clauses
    extentedProperties() = makeExtentedProperties(tableProperties, varSet).

clauses
    new(ObjectName, Responsible, TableName, ReferenceList, TableProperties, Validity, SliceFieldList, PPL, FDL, VirtualFDL) :-
        name := ObjectName,
        fdl := FDL,
        realSliceList := SliceFieldList,
        virtualFdl := VirtualFDL,
        ppl := PPL,
        references := ReferenceList,
        objectMask := fObject,
         if [] = [1 || FD = list::getMember_nd(FDL), FDN = dbtools::getFieldName(FD), string::compareIgnoreCase(FDN, "EXTRAFIELDS") = equal] then
             VariantFieldProperty = vHasNotVariantField
         else
             VariantFieldProperty = vHasVariantField
         end if,
         HASPPLISTPropertyList = if PPL = [] then [] else [vHASPPLIST] end if,
         if (Validity = dbtools::validity(FromFieldname,  ToFieldname)  or Validity = dbtools::period(FromFieldname,  ToFieldname, _) ), ! then
             if Validity = dbtools::period(_,_, MaxLength) then
                HasIntervalLengthProperty = vHasIntervalLength,
                MaxLengthStr = toString(MaxLength)
             else
                HasIntervalLengthProperty = vHasNotIntervalLength,
                MaxLengthStr = "<no maxlength on interval>"
             end if,
             if list::isMember(FromFieldname, prologTokenList) then
                 PrologFromFieldname = string::concat(FromFieldname, "_")
            else
                PrologFromFieldname = FromFieldname
            end if,
             if list::isMember(ToFieldname, prologTokenList) then
                 PrologToFieldname = string::concat(ToFieldname, "_")
            else
                PrologToFieldname = ToFieldname
            end if,

            HasIntervalProperty = vHasInterval,
            if (true = dbtools::isKeyFieldName(FromFieldname, TableName) or true = dbtools::isKeyFieldName(ToFieldname, TableName)), ! then
                IntervalIsReadOnlyProperty = vIntervalIsReadOnly
            else
                IntervalIsReadOnlyProperty = vIntervalIsNotReadOnly
            end if,
            if OFD = list::getMember_nd(FDL), string::compareIgnoreCase(FromFieldname, dbtools::getFieldName(OFD)) = equal, dbtools::offset(MetaValueOffsetType) = dbtools::getMetaValueType(OFD),
               OFD1 = list::getMember_nd(FDL), string::compareIgnoreCase(ToFieldname, dbtools::getFieldName(OFD1)) = equal, dbtools::offset(ToFieldMetaValueOffsetType) = dbtools::getMetaValueType(OFD1),  ! then
                FromFieldOffsetTypeStr = toString(MetaValueOffsetType),
                ToFieldOffsetTypeStr = toString(ToFieldMetaValueOffsetType),
                if list::isMember(MetaValueOffsetType, [dbtools::dateoffset, dbtools::dateoffset_end]) then
                    IntervalOffsetType = "dateOffset"
                elseif list::isMember(MetaValueOffsetType, [dbtools::minutoffset, dbtools::minutoffset_end, dbtools::minutoffset_startdate, dbtools::minutoffset_enddate]) then
                    IntervalOffsetType = "minutOffset"
                else
                    IntervalOffsetType = "<no offset type>"
                end if
            else
                FromFieldOffsetTypeStr = "<no offset type>",
                ToFieldOffsetTypeStr = "<no offset type>",
                IntervalOffsetType = "<no offset type>"
            end if
        else
            HasIntervalProperty = vHasNotInterval,
            HasIntervalLengthProperty = vHasNotIntervalLength,
            MaxLengthStr = "<no maxlength on interval>",
            IntervalIsReadOnlyProperty =vIntervalIsNotReadOnly,
            FromFieldname = "<no from field>",
            ToFieldname = "<no to field>",
            PrologFromFieldname = "<no from field>",
            PrologToFieldname = "<no to field>",
            FromFieldOffsetTypeStr = "<no offset type>",
            ToFieldOffsetTypeStr = "<no offset type>",
            IntervalOffsetType = "<no offset type>"
        end if,

        FunctorPropertyList = [vIsNotLocalTable],
        tableName := TableName,
        tableProperties := list::append(HASPPLISTPropertyList, FunctorPropertyList, [VariantFieldProperty, HasIntervalProperty, HasIntervalLengthProperty, IntervalIsReadOnlyProperty |TableProperties]),
        varSet := [tuple(vLOCALTABLENAME, "<errorLocalTableName>"), tuple(vFUNCTORNAME, "<errorFunctorName>"),
                tuple(vOBJECTNAME, ObjectName), tuple(vTABLENAME, TableName), tuple(vMetaTABLENAME, TableName),
                tuple(vRESPONSIBLE, Responsible),
                tuple(vIntervalFromField, FromFieldname), tuple(vIntervalToField, ToFieldname),
                tuple(vIntervalFromOffsetType, FromFieldOffsetTypeStr), tuple(vIntervalToOffsetType, ToFieldOffsetTypeStr),
                tuple(vPrologIntervalFromField, PrologFromFieldname), tuple(vPrologIntervalToField, PrologToFieldname), tuple(vIntervalMaxLength, MaxLengthStr),
                tuple(vIntervalOffsetType, IntervalOffsetType), tuple(vFIELDCOUNT, toString(list::length(FDL)))],
        addComment().

clauses
    newVirtualObject(ObjectName, Responsible, ReferenceList, ObjectProperties, Validity, PPL, FDL, VFDL) :-
        new(ObjectName, Responsible, ObjectName, ReferenceList, ObjectProperties, Validity, [], PPL, FDL, VFDL),
        objectMask := commonToken::fVirtualObject,
        FunctorPropertyList = [vHasNotVariantField, vIsVirtualObject],
        tableProperties := list::append(FunctorPropertyList, tableProperties),
        varSet := [tuple(vVIRTUALOBJECTNAME, ObjectName) |varSet],
        addComment().

predicates
    addComment:().
clauses
    addComment() :-
        if parse::table_comment_dt(name, CommentList) then
        else
            CommentList = []
        end if,
        OBJECTCOMMENTLINES = string::concatList([string::concat("    % ",  string::trim(C) ,"\n") || C = list::getMember_nd(CommentList)]),
        addVarSet([tuple(vOBJECTCOMMENT, string::trim(string::concatWithDelimiter(CommentList, "; "))), tuple(vOBJECTCOMMENTLINES, OBJECTCOMMENTLINES)]).
clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) =  doReplaceFilenameString(fTableName, strings::initCap(tableName), doReplaceFilenameString(objectMask, strings::initCap(name), S)).
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).
end implement objectToken
