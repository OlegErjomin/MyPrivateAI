implement dbtools
    open core, val

clauses
    fieldnamelist_fieldList([], _) = [] :-
        !.
    fieldnamelist_fieldList([FN|FNL], FDL) = [F0+1 | FL] :-
        list::memberIndex_nd(FD, F0, FDL),
            string::compareIgnoreCase(FN, getFieldName(FD)) = equal,
            !,
            FL = fieldnamelist_fieldList(FNL, FDL).
    fieldnamelist_fieldList([FN|_], FDL) = _ :-
        exception::raise_error(FN," doesnt not exist in ",  FDL).

clauses
    indexfieldist_fieldNameList(IFDL) = [IFN || indexfield(_, IFN,_,_) = list::getMember_nd(IFDL)].

clauses
    getFieldName(field(Fieldname, _,_, _,_,_, _,_,_, _,_,_, _)) = Fieldname.
    setFieldName(field(_, A,B,C,D,E,F,H,I,J,K,L,M), FieldName) = field(FieldName, A,B,C,D,E,F,H,I,J,K,L,M).

    getValueType(field(_, _, ValueType,_,_,_,_,_,_,_,_,_,_)) = ValueType.
    getIndexLength(field(_, _, _,IndexLength,_,_,_,_,_,_,_,_,_)) = IndexLength.

    getMandatory(field(_, _,_,_, _,_,MandatoryUI,_,_,_,_,_,_)) = false :-
        MandatoryUI in [free,null],
        !.
    getMandatory(_) = true.
    getMandatoryUI(field(_, _,_,_, _,_,MandatoryUI,_,_,_,_,_,_)) = MandatoryUI.
    getDefault(field(_, _,_,_,_,_,_, _,Default,_,_,_,_)) = Default.
    getReference(field(_, _,_,_,_,_,_, _,_,Reference,_,_,_)) = Reference.
    setReference(field(A,A1, B,C,D,D0,E,F,G,_,I,J,K), Reference) = field(A,A1,B,C,D,D0,E,F,G,Reference,I,J,K).
    getIsShown(field(_, _,_,_,_,_,_,ui(IsShown),_,_,_,_,_)) = OK :-
        if list::isMember(IsShown, [show, inputShow]) then
            OK = true
        else
            OK = false
        end if.
    getProperties(field(_, _,_,_,_,_,_,_,_,_,_,FieldProperties,_)) = [Property || fieldProperty(Property) = list::getMember_nd(FieldProperties)].
    getMissingProperties(FD) = list::difference(parse::fieldpropertyList, getProperties(FD)).
    getDefaultValue_dt(field(_, _,_,_,_,_,_,_, default(Value),_,_,_,_)) = Value.
    getSequence_dt(field(_, _,_,_,_,_,_,_,sequence(Name),_,_,_,_)) = Name.
    getFollows_dt(field(_, _,_,_,_,_,_,_,_,follows(Name),_,_,_)) = Name.
    getFieldConstraint_dt(field(_, _,_,_,_,_,_, _,fieldconstraint(Name),_,_,_,_)) = Name.

    getMetaValueType(field(_,_,_,_,MetaValueType,_,_,_,_,_,_,_,_)) =  MetaValueType.
    hasForeignKey(field(_,_,_,_,_,_,_,_,_,foreignkey(ForeignKeyPropertyList, ForeignTable, ForeignFieldName),_,_,_), ForeignKeyPropertyList, ForeignTable, ForeignFieldName).
    hasGenerateAsObject(field(_,_,_,_,_,_,_,_,_,foreignkey(_, _, _),objectName(ObjectName,_),_,_)) = ObjectName.
    hasGenerateAsObjectClassName(field(_,_,_,_,_,_,_,_,_,foreignkey(_, _, _), objectName(_,Classname),_,_)) = Classname.

    getComment(field(_, _,_, _,_,_, _,_,_, _,_,_, Comment)) = Comment.
    getCommentStr(field(_, _,_, _,_,_, _,_,_, _,_,_, none)) = "".
    getCommentStr(field(_, _,_, _,_,_, _,_,_, _,_,_, comment(Comment))) = Comment.
    getCommentStr(field(_, _,_, _,_,_, _,_,_, _,_,_, commentList(CommentList))) = Comment :-
        strings::delimlist(CommentList, "; ", Comment).

clauses
    stringList_comment([]) = dbtools::none :-
        !.
    stringList_comment([S]) = dbtools::none :-
        list::isMember(string::trim(S), ["", "-"]),
        !.
    stringList_comment([Comment]) = comment(Comment) :-
        !.
    stringList_comment(CommentList) = commentList(CommentList).

clauses
    isKeyField(FD, Table) = true :-
        parse::index_nd(Table,_, IsPrim, IndexFieldNames),
        IsPrim = true,
        FN = getFieldName(FD),
        KN = list::getMember_nd(IndexFieldNames),
            string::compareIgnoreCase(KN, FN) = equal,
            !.
    isKeyField(_,_) = false.

    isKeyFieldname(FN, Table) = true :-
        parse::index_nd(Table,_, IsPrim, IndexFieldNames),
        IsPrim = true,
        KN = list::getMember_nd(IndexFieldNames),
            string::compareIgnoreCase(KN, FN) = equal,
            !.
    isKeyFieldname(_,_) = false.

class predicates
    getPrologType_inner:(fieldDef) -> tuple{string PrologTypeStr,string PrologToDomainFunction, string PrologToValueFunction}.
clauses
    getPrologType_inner(FieldDef) = tuple(FullDomainName, PrologToDomainFunction, PrologToValueFunction) :-
        domain(DomainName) = getMetaValueType(FieldDef),
        !,
        if FullDomainName = parse::external_domain_dt(DomainName, _) then
            if ClassName = parse::external_domain_classname_dt(DomainName) then
            else
                ClassName = "<error >"
            end if,
            PrologToDomainFunction = string::concat(ClassName, "::toTerm", strings::initCap(DomainName)),
            PrologToValueFunction = "toString"  % string::concat(ClassName, "::toString", strings::initCap(DomainName))
        else
            FullDomainName = "<error>",
            PrologToDomainFunction = "<error>",
            PrologToValueFunction = "<error>"
        end if.
    getPrologType_inner(FieldDef) = tuple(string::format("staffrel::%s", EnumName), string::format("staffrel::to%s", strings::initCap(EnumName)), string::format("staffrel::%stoInteger", EnumName))  :-
        enum(EnumName) = getMetaValueType(FieldDef),
        !.
    getPrologType_inner(FieldDef) = tuple(string::format("%sObjRecord*", strings::lowerCap(LocalTableName)), string::concat(getFieldName(FieldDef), "toEmbeddedObject") , string::concat(getFieldName(FieldDef), "toValue"))  :-
        embeddedObjectList(LocalTableName) = getMetaValueType(FieldDef),
        !.
    getPrologType_inner(FieldDef) = tuple(string::format("%sObjRecord*", strings::lowerCap(LocalTableName)), "## ERROR ## ", "## ERROR ## ")  :-
        objectList(LocalTableName) = getMetaValueType(FieldDef),
        !.
    getPrologType_inner(FieldDef) = tuple(string::concat(parse::metavaluetype_prologtype(ListMetaType), "*"), PrologToDomainFunction, PrologToValueFunction)  :-
        list(ListMetaType) = getMetaValueType(FieldDef),
        !,
        if [ClassPrefix0, Typename] = string::split(parse::metavaluetype_prologtype(ListMetaType), "::") then
            PrologToDomainFunction = string::concat(ClassPrefix0, "::toTerm", strings::initCap(Typename))
        else
            Typename = parse::metavaluetype_prologtype(ListMetaType),
            PrologToDomainFunction = string::concat("dataModelDomains::toTerm", strings::initCap(Typename))
        end if,
        PrologToValueFunction = "strings::toStringNoEmptyParenthesis".
    getPrologType_inner(FieldDef) = tuple(string::concat(parse::metavaluetype_prologtype(ListMetaType), "*"), PrologToDomainFunction, PrologToValueFunction)  :-
        set(ListMetaType) = getMetaValueType(FieldDef),
        !,
        if [ClassPrefix0, Typename] = string::split(parse::metavaluetype_prologtype(ListMetaType), "::") then
            PrologToDomainFunction = string::concat(ClassPrefix0, "::toTerm", strings::initCap(Typename)),
            PrologToValueFunction =  string::concat(ClassPrefix0, "::toSetString", strings::initCap(Typename))
        else
            Typename = parse::metavaluetype_prologtype(ListMetaType),
            PrologToDomainFunction = string::concat("dataModelDomains::toTerm", strings::initCap(Typename)),
            PrologToValueFunction =  string::concat("dataModelDomains::toSetString", strings::initCap(Typename))
        end if.
    getPrologType_inner(FieldDef) = tuple("core::localTimeValue", "", "")  :-
        localTime = getMetaValueType(FieldDef),
        !.
    getPrologType_inner(FieldDef) = tuple(Type, "",  "")  :-
        offset(OffsetType) = getMetaValueType(FieldDef),
        if list::isMember(OffsetType, [dateoffset, dateoffset_end]) then
            Type = "dt::dateOffset"
        elseif list::isMember(OffsetType, [timeoffset, timeoffset_end]) then
            Type = "dt::timeOffset"
        else
            Type = "dt::minutOffset"
        end if,
        !.
    getPrologType_inner(FieldDef) = tuple("interval::intv", "",  "")  :-
        interval(_,_) = getMetaValueType(FieldDef),
        !.
    getPrologType_inner(field(_, _, strings, Index_field_length, _,_,_,_,_,_,_,_,_)) = tuple(string::format("string /*%d*/", Index_field_length), "","")  :-
        !.
    getPrologType_inner(field(_,_, _, _, boolean,_,_,_,_,_,_,_,_)) =  tuple("boolean", "boolean::fromBooleanInt", "boolean::toBooleanInt")  :-

        !.
    getPrologType_inner(field(_, _, integers, _, _,_,_,_,_,_,_,_,_)) = tuple("integer","","") :-
        !.
    getPrologType_inner(field(_, _, reals, _, _,_,_,_,_,_,_,_,_)) = tuple("real","","") :-
        !.
    getPrologType_inner(field(_, _, datetime, _, _,_,_,_,_,_,_,_,_)) = tuple("core::localTimeValue","","") :-
        !.
    getPrologType_inner(field(_, _, binaries, _, _,_,_,_,_,_,_,_,_)) = tuple("binary","","") :-
        !.
    getPrologType_inner(field(_, _, ValueType, _, _,_,_,_,_,_,_,_,_)) = tuple(string::replaceAll(toString(ValueType), "()", ""), "","").

clauses
    valueType_FieldType(integers) = "integer" :- !.
    valueType_FieldType(strings) = "string":- !.
    valueType_FieldType(ulongs) = "unsigned":- !.
    valueType_FieldType(binaries) = "binary":- !.
    valueType_FieldType(reals) = "real":- !.
    valueType_FieldType(datetime) = "core::localTimeValue":- !.
    valueType_FieldType(ValueType) = string::write("No fieldtype for ", ValueType, "###").

clauses
    getPrologTypeStr(Field) = PrologTypeStr :-
        tuple(PrologTypeStr,_,_) = getPrologType_inner(Field).
    getPrologToDomainFunction(Field) = PrologToDomainFunction :-
        tuple(_,PrologToDomainFunction,_) = getPrologType_inner(Field).
    getPrologToValueFunction(Field) = PrologToValueFunction :-
        tuple(_,_,PrologToValueFunction) = getPrologType_inner(Field).


    end implement dbtools
