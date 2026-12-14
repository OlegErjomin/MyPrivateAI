implement fieldToken
    open core, val, dbtools, commonToken


 facts
    varSet : varSet := erroneous.
    name : string := erroneous.
    fieldProperties: string* := erroneous.

class predicates
    prologFieldName:(string FIeldName) -> string FieldNameX.
clauses
    prologFieldName(FIeldName) =string::concat(FIeldName, "_") :-
        FIeldName in prologTokenList,
        !.
    prologFieldName(FieldName) = FieldName.

clauses
    extentedProperties() = makeExtentedProperties(fieldProperties, varSet).

clauses
    new(OptDbFormat, TableName, ObjectName, Field) :-
        name := getFieldName(Field),
        TODOMAINFUNCTION = varm{string}::new(getPrologToDomainFunction(Field)),
        TOVALUEFUNCTION = varm{string}::new(getPrologToValueFunction(Field)),
        FULLPROPERTYTYPE = varm{string}::new(getPrologTypeStr(Field)),
        FULLPROPERTYTYPEComment = varm{string}::new(""),
        fieldProperties := getExtendedProperties(Field, TableName),
        MetaValueType = getMetaValueType(Field),
        if DefaultValue = getDefaultValue_dt(Field) then
        else
            DefaultValue  = null_value
        end if,
        if MetaValueType = dbtools::embeddedObjectList(ListObjectName) or MetaValueType = dbtools::objectList(ListObjectName)  then
            FULLPROPERTYTYPE:value := string::concat(strings::lowerCap(ListObjectName), "ObjRecord*"),
            FULLPROPERTYTYPEComment:value := " /* virtual object list */"
        else
            ListObjectName=""
        end if,
        FieldLocalTableName = ListObjectName,
        if MetaValueType = dbtools::embeddedObjectList(ObjectNameX) or MetaValueType = dbtools::objectList(ObjectNameX) then
            ListElemPrologType = string::concat(strings::lowerCap(ObjectNameX), "ObjRecord"),
            ListPrologType = ""
        elseif MetaValueType = dbtools::list(ListMetaType) then
            ListPrologType = parse::metavaluetype_prologtype(ListMetaType),
            if ListMetaType = enum(ListElemPrologType) then
            elseif ListMetaType = domain(ListElemPrologType) then
            else
                ListElemPrologType = parse::metavaluetype_prologtype(ListMetaType)
            end if,
            FULLPROPERTYTYPE:value := string::concat(ListElemPrologType, "*")
        else
            ListPrologType = "",
            ListElemPrologType =""
        end if,
        if MetaValueType = dbtools::interval(IField1,IFIeld2) then
            IntervalStartField = prologFieldName(IFIeld1),
            IntervalEndField = prologFieldName(IFIeld2)
        else
            IntervalStartField = "not interval",
            IntervalEndField = "not interval"
        end if,
        if MetaValueType = dbtools::set(SetMetaType) then
            SetPrologType = parse::metavaluetype_prologtype(SetMetaType),
            if SetMetaType = enum(SetElemPrologType) then
            elseif SetMetaType = embeddedObjectList(ObjectNameY) or SetMetaType = objectList(ObjectNameY)   then
                SetElemPrologType = string::concat(strings::lowerCap(ObjectNameY), "ObjRecord")
            elseif SetMetaType = domain(SetElemPrologType) then
            else
                SetElemPrologType = parse::metavaluetype_prologtype(SetMetaType)
            end if,
            FULLPROPERTYTYPE:value := string::concat(SetElemPrologType, "*")
        else
            SetPrologType = "",
            SetElemPrologType =""
        end if,
        if MetaValueType = dbtools::domain(FieldDomainName) then
            if QualifiedFieldDomainName =  parse::external_domain_dt(FieldDomainName, Manual)  then
                if FieldDomainNameClassname = parse::external_domain_classname_dt(FieldDomainName)  then
                else
                    FieldDomainNameClassname = "staffrel"
                end if
            else
                Manual = false,
                FieldDomainNameClassname = "staffrel",
                QualifiedFieldDomainName = string::concat("staffrel::", FieldDomainName)
            end if,
            TermName = list::nth(0, list::reverse(string::split(QualifiedFieldDomainName, "::"))),
            TODOMAINFUNCTION:value := string::concat(FieldDomainNameClassname, "::toTerm", strings::initCap(TermName)),
            TOVALUEFUNCTION:value :=  if Manual = false then "toString" else string::concat(FieldDomainNameClassname, "::toString", strings::initCap(TermName)) end if,
            FULLPROPERTYTYPE:value := QualifiedFieldDomainName
        else
            FieldDomainNameClassname="",
            QualifiedFieldDomainName = "",
            FieldDomainName = ""
        end if,
        if MetaValueType = dbtools::enum(FieldEnumName) then
        else
            FieldEnumName = ""
        end if,
        if getDefault(Field) = dbtools::sequence(FieldSequencename) then
        else
            FieldSequencename = ""
        end if,
        if getDefault(Field) = dbtools::function(FieldFunctionname) then
        else
            FieldFunctionname = ""
        end if,
        ValueType = getValueType(Field),
        if I = list::tryGetIndex(ValueType, vtLIst) then
            V = list::nth(I, vList),
            PrologTypeName = list::nth(I, fieldToken::vTypenameList)
        else
            V = "",
            PrologTypeName = "<error TYPENAME>"
        end if,
        PrologName = prologFieldName(name),
        FieldCommentListExtra = varm{string*}::new([]),
        if FieldDefault = getDefault(Field) and not(dbtools::none = FieldDefault) then
            FieldCommentListExtra:value := [if FieldDefault = dbtools::default(DefaultValue) then string::write("default: ", tools::tool_value_str(DefaultValue, dblquotes)) else toString(FieldDefault) end if |FieldCommentListExtra:value]
        end if,
        if foreignkey(_, FOREIGNTABLENAME, FOREIGNFIELDNAME) = getReference(Field) then
            if FOREIGNOBJECTNAME = hasGenerateAsObject(Field) and FOREIGNPROLOGNAME = hasGenerateAsObjectClassName(Field) then
                fieldProperties := [vWithObject | fieldProperties]
            else
                fieldProperties := [vNotWithObject | fieldProperties],
                FOREIGNOBJECTNAME = string::concat("<missing objectname for reference from ", TableName, ".", name),
                FOREIGNPROLOGNAME = string::concat("<missing objectclassname for reference from ", TableName, ".", name)
            end if
        else
            fieldProperties := [vNotWithObject | fieldProperties],
            FOREIGNOBJECTNAME = string::concat("<missing objectname for reference from ", TableName, ".", name),
            FOREIGNPROLOGNAME = string::concat("<missing objectclassname for reference from ", TableName, ".", name),
            FOREIGNFIELDNAME = string::concat("<missing foreign field for reference from ", TableName, ".", name),
            FOREIGNTABLENAME = string::concat("<missing foreign table for reference from ", TableName, ".", name)
        end if,
        FieldCommentList = varm{string*}::new(parse::fieldComment(TableName, Field)),
        if FieldCommentList:value = [] then
            FieldCommentList:value := parse::fieldComment(ObjectName, Field)
        end if,
        strings::delimlist(list::append(FieldCommentListExtra:value, FieldCommentList:value), "; ", FieldCommentStr),
        FIELDCOMMENT = if FieldCommentStr = "" then "" else string::concat("/* ",FieldCommentStr , " */") end if,
        if MetaValueType = dbtools::offset(_) or getValueType(Field) = val::datetime then
            SLICEFieldTYPE = "interval::intv",
            SLICETYPE = "interval::intv",
            SLICESUFFIX = "Intv"
        else
            SLICEFIeldTYPE = getPrologTypeStr(Field),
            SLICETYPE = string::concat(getPrologTypeStr(Field),"*"),
            SLICESUFFIX = "List"
        end if,
        varSet := [
                tuple(vFOREIGNTABLENAME, FOREIGNTABLENAME),
                tuple(vFOREIGNOBJECTNAME, FOREIGNOBJECTNAME),
                tuple(vFOREIGNPROLOGNAME, FOREIGNPROLOGNAME),
                tuple(vFOREIGNFIELDNAME, FOREIGNFIELDNAME),
                tuple(vFIELDNAME, name),
                tuple(vPROLOGFIELDNAME, PrologName),
                tuple(vFIELDCOMMENT, FIELDCOMMENT),
                tuple(vVALUETYPE, toString(ValueType)),
                tuple(vMETATYPE, toString(MetaValueType)),
                tuple(vVALUEFUNCTOR, V),
                tuple(vTODOMAINFUNCTION, TODOMAINFUNCTION:value),
                tuple(vTOVALUEFUNCTION, TOVALUEFUNCTION:value),

                tuple(vDEFAULT, toString(DefaultValue)),
                tuple(vFIELDENUMNAME, FieldEnumName),
                tuple(vFIELDLOCALTABLENAME, FieldLocalTableName),
                tuple(vLISTPROLOGTYPE, ListPrologType),
                tuple(vLISTELEMPROLOGTYPE, ListElemPrologType),
                tuple(vListObjectName, ListObjectName),
                tuple(vSETPROLOGTYPE, SetPrologType),
                tuple(vSETELEMPROLOGTYPE, SetElemPrologType),
                tuple(vFIELDDOMAINNAME, FieldDomainName),
                tuple(vFIELDDOMAINNAMECLASSNAME, FieldDomainNameClassname),
                tuple(vQUALIFIEDFIELDDOMAINNAME, QualifiedFieldDomainName),
                tuple(vFIELDSEQUENCENAME, FieldSequencename),
                tuple(vFIELDFUNCTIONNAME, FieldFunctionname),
                tuple(vIntervalStartField, IntervalStartField),
                tuple(vIntervalEndField, IntervalEndField),
                tuple(vPROLOGTYPENAME, PrologTypeName),
                tuple(vPROPERTYTYPE, getPrologTypeStr(Field)),
                tuple(vSLICETYPE, SLICETYPE),
                tuple(vSLICEFIELDTYPE, SLICEFIELDTYPE),
                tuple(vSLICESUFFIX, SLICESUFFIX),
                tuple(vFULLPROPERTYTYPE, FULLPROPERTYTYPE:value),
                tuple(vFULLPROPERTYTYPECOMMENT, FULLPROPERTYTYPEComment:value),
                tuple(vFIELDTYPE, valueType_FieldType(getValueType(Field)))],
        if OptDbFormat = some(Format) then
            DbName = parse::fieldname_map(Format, name),
            addVarSet([tuple(vDBNAME, DbName)])
        end if,
        succeed.

clauses
    getExtendedProperties(Field, Table) =
            [WithNullProperty, WithReferenceProperty, KeyProperty , IsEnumProperty, IsListProperty, IsSetProperty, SequenceProperty, FunctionProperty, AutomaticProperty, FollowProperty, ForeignKeyProperty, ForeignKeyWithNullProperty, LocalTableProperty, ObjectListProperty, AnyListProperty, DomainProperty, IsDomainConvertProperty, DefaultProperty, DefaultExProperty, MandatoryProperty, StringProperty, StringEncodedProperty, DateProperty, DateFieldProperty, IntervalProperty
            | list::append(getProperties(Field), list::map(getMissingProperties(Field), {(P) = string::concat("missing_", P)}))] :-
        if foreignkey(ForeignKeyPropertyList, _,_) = getReference(Field) then
            if nullable in ForeignKeyPropertyList then
                WithNullProperty = vWithNull
            else
                WithNullProperty = vNotWithNull
            end if,
            WithReferenceProperty = vIsForeignKey
        else
            WithNullProperty = "dummy1dummy2",
            WithReferenceProperty = vIsNotForeignKey
        end if,
        if isKeyField(Field, Table) = true then
            KeyProperty = vIsKey
        else
            KeyProperty = vIsNotKey
        end if,
        if getMetaValueType(Field) = dbtools::enum(_) then
            IsEnumProperty = vIsEnum
        else
            IsEnumProperty = vIsNotEnum
        end if,
        if getMetaValueType(Field) = dbtools::list(_) then
            IsListProperty = vIsListField
        else
            IsListProperty = vIsNotListField
        end if,
        if getMetaValueType(Field) = dbtools::set(_) then
            IsSetProperty = vIsSetField
        else
            IsSetProperty = vIsNotSetField
        end if,
        if getDefault(Field) = sequence(_) then
            SequenceProperty = vIsSequence
        else
            SequenceProperty = vIsNotSequence
        end if,
        if getDefault(Field) = function(_) then
            FunctionProperty = vIsFunction
        else
            FunctionProperty = vIsNotFunction
        end if,
        if (getDefault(Field) = sequence(_) or getDefault(Field) = function(_)), ! then
            AutomaticProperty = vIsAutomatic
        else
            AutomaticProperty = vIsNotAutomatic
        end if,
        if getReference(Field) = follows(_) then
            FollowProperty = vIsFollow
        else
            FollowProperty = vIsNotFollow
        end if,
        if getReference(Field) = foreignkey(ForeignKeyPropertyListX,_,_) then
            ForeignKeyProperty = vIsForeignKey,
            ForeignKeyWithNullProperty = if nullable in ForeignKeyPropertyListX then vIsForeignKeyWithNull else vIsNotForeignKeyWithNull end if
        else
            ForeignKeyProperty = vIsNotForeignKey,
            ForeignKeyWithNullProperty = vIsNotForeignKeyWithNull
        end if,

        if getDefault(Field) = default(_) or getDefault(Field) = function(_) then
            DefaultExProperty = vHasDefaultEx
        else
            DefaultExProperty = vHasNotDefaultEx
        end if,
        if getDefault(Field) = default(_)  then
            DefaultProperty = vHasDefault
        else
            DefaultProperty = vHasNotDefault
        end if,
        if getMetaValueType(Field) = embeddedObjectList(_) then
            LocalTableProperty = vIsLocalTable
        else
            LocalTableProperty = vIsNotLocalTable
        end if,
        if getMetaValueType(Field) = objectList(_) then
            ObjectListProperty = vIsObjectList
        else
            ObjectListProperty = vIsNotObjectList
        end if,
        if getMetaValueType(Field) = embeddedObjectList(_) or getMetaValueType(Field) = objectList(_) then
            AnyListProperty = vIsAnyObjectList
        else
            AnyListProperty = vIsNotAnyObjectList
        end if,
        if getMetaValueType(Field) = domain(DomainName) then
            DomainProperty = vIsDomain,
            IsDomainConvertProperty = if _ = parse::external_domain_dt(DomainName, Manual) and Manual = true then vIsDomainConvert else vIsNotDomainConvert end if
        else
            DomainProperty = vIsNotDomain,
            IsDomainConvertProperty = vIsNotDomainConvert
        end if,
        if true = getMandatory(Field) then
            MandatoryProperty = vIsMandatory
        else
            MandatoryProperty = vIsNotMandatory
        end if,
        if getValueType(Field) = strings then
            StringProperty = vIsString
        else
            StringProperty = vIsNotString
        end if,
        if getValueType(Field) = strings and not(text(_) = getMetaValueType(Field)) then % string field, but not tetx
            StringEncodedProperty = vIsStringEncoded
        else
            StringEncodedProperty = vIsNotStringEncoded
        end if,
        if getValueType(Field) = datetime then
            DateProperty = vIsDate
        else
            DateProperty = vIsNotDate
        end if,
        if (offset(_) = getMetaValueType(Field) or  getValueType(Field) = datetime), ! then
            DateFieldProperty = vIsDateTimeField
        else
            DateFieldProperty = vIsNotDateTimeField
        end if,
        if interval(_,_) = getMetaValueType(Field)then
            IntervalProperty = vIsInterval
        else
            IntervalProperty = vIsNotInterval
        end if,
        succeed.

clauses
    replace(S) = doReplaceString(varSet, S).
    replaceFilename(S) = S.
    addVarSet(Set) :-
        varSet := list::append(varSet, Set).
end implement fieldToken
