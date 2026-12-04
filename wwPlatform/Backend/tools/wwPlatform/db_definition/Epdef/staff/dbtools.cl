/********************************************************
                   DBTOOLS DOMAINS & INTERFACES
 ********************************************************/
class dbtools


domains % from staffrel
    showUI =
        show;            /* 1  @show */
        hide;            /* 2  @hide */
    /* these: only in epdef */ inputShow;inputHide.

domains
    mandatoryUI =
        mandatory;             /* 1 "@mandatory"  */
        free            ;      /* 2 "@mandatory.free"  */
        null              ;    /* 3 "@mandatory.null" hide  only used in system tables */
        systemUnique;          /* 4 "@mandatory.systemUnique"  caseinsensitive - field value is unique in the entire system */
        orgunitUnique;         /* 5 "@mandatory.orgunitUnique"  caseinsensitive - field value is unique at the orgunit - table must have orgunit field */
        orgunitTreeUnique;     /* 6 "@mandatory.orgunitTreeUnique"  caseinsensitive - field value is unique at the orgunit and it's decenders and predecessors - table must have orgunit field */
        orgunitValidityUnique; /* 7 "@mandatory.orgunitValidityUnique"  caseinsensitive - must be unique within orgunit modulo validity, ie same name can be reused as long as validity intervals doesn't intersect - table must have orgunit field */
        orgunitTreeValidityUnique; /* 8 "@mandatory.orgunitTreeUnique"  caseinsensitive - field value is unique at the orgunit and it's decenders and predecessors -  modulo validity, ie same name can be reused as long as validity intervals doesn't intersect - table must have orgunit field */
        fatherUnique;         /*9 "@mandatory.fatherUnique"  caseinsensitive - field value is unique at the father node - table must have field with father property */
        fatherTreeUnique;     /*10 "@mandatory.fatherTreeUnique"  caseinsensitive - field value is unique at the father node and it's decenders and predecessors  - table must have field with father property */
        fatherValidityUnique; /*11 "@mandatory.fatherValidityUnique"  caseinsensitive - must be unique within father node modulo validity, ie same name can be reused as long as validity intervals doesn't intersect  - table must have field with father property */
        fatherTreeValidityUnique. /* 12 "@mandatory.fatherTreeValidityUnique"  caseinsensitive - field value is unique at the father node and it's decenders and predecessors -  modulo validity, ie same name can be reused as long as validity intervals doesn't intersect  - table must have field with father property */


constants
    crypt_property = "crypt".

domains
  table               =  string.
  table_list          =  table*.
    index               =  string.
    indexEntry          =  val::value*. % Key is IndexEntry for primary index

    indexFieldDef       =  indexfield(field, string FieldName, integer Key_length, boolean Full_information).
    indexFieldDefStaff   =  indexfield(integer Field, integer Key_length, core::booleanInt Full_information).
    foreignKeyProperty = withAll ; nullable ; withTime; noValidate.

    commonProperty = fieldProperty(string); objectProperty(string);tableGroupProperty(string).
    commonProperty_List = commonProperty*.
    % DATABASE DEFINITION
     fieldInfo = fieldInfo(boolean IsKeyField, boolean IsNotText, boolean IsSlice).
     fieldDef            =  field(fieldName, string SerializeName, val::valueType, integer Index_field_length, metaValueType,  fieldInfo,  mandatoryUI OptMandatory, uiBehaviour UI, field_default, fieldreference, generateObject, commonProperty_List FieldProperties, comment).
     fieldreference = none;
            embeddedReferences(fieldreference* EmbeddedReferences);
            father(string FieldName);
            follows(string Tablename);
            foreignkey(foreignKeyProperty*, string ForeignTable, string ForeignField).
     tablereference =
            foreignkeylist(foreignKeyProperty*, string* FieldList, string ForeignTable, string* ForeignFieldList, generateObject GenerateAsObject);
            foreignkeylisttime(foreignKeyProperty*, string* FieldList, string TimeField, string ForeignTable, string* ForeignFieldList, string TimeFieldFrom, string TimeFieldTo, generateObject GenerateAsObject).
     timeDimension = missing;none; complex(string Description); unknown;  simple(string Fieldname); validity(string FromFieldname, string ToFieldname);period(string FromFieldname, string ToFieldname,  optPeriodLength OptMaxLengthInOffset); table(string Tablename).
     optPeriodLength = noLength ; maxLength(integer Length).

     relevance = missing;none; complex(string Description); unknown; simple(string Fieldname); table(string Tablename).
     snapshot = unknown; snapshotFull; complex(string Description); simple(string* Fieldname); table(string Tablename).
     eraseModule =
        eraseNone; /* no Erase*/
        unknown;  /* temp*/
        eraseLog;
        eraseTiming;
        eraseNoReference;
        eraseNoReferenceTime(string FieldName); /* nonused filter by fieldname*/
        eraseNoReferenceBoolean(string FieldName, boolean Value); /* nonused filter by boolean value */
        eraseComplex(string Description); /* manuel implementation */
        eraseSimpleBoolean(string FieldName, boolean Value); /* filter by boolean value */
        eraseSimpleDateTime(string Field); /* this field  decides - respect eraseModuleKeepOne */
        eraseSimpleCascade(string Field);  /* this field decides - respect eraseModuleKeepOne*/
        eraseErrorInEpDef(string Where).
     uiBehaviour = ui(showUI ShowInUI).
     generateObject = none;objectName(string GenerateAsObjectName, string PrologObjectName).

      /* these 2 differs here and in staff  */
     virtual = none; readonly; readwrite.
    field_default =  none; default(val::value);function(string Name); identity(string Name); manual /* key is manual */; sequence(string Name);manualsequence(string Name) /* used when part of key is gotten by a sequence, the other part is usually validity */;fieldconstraint(string Constraintname).
    scope = staffScope; staffadmScope; wwScope; /* this: only in epdef */ admDBInStaffDBScope  /* staffadm_only : staffadm, but not staff tables  */.

    floatType= currency; quantity ; fraction; custom(integer DigitsPrecision).  % fraction is used as default
    metaValueType = none;  color; sortkey; number; float(floatType); duration /* minutes */;enum(string EnumName); code; codetext(integer); domain(string DomainName); set(metaValueType SimpleTypes);list(metaValueType SimpleTypes); embeddedObjectList(string EmbedddedObjectName); objectList(string ObjectName); boolean; localTime;text(integer Length); offset(metaValueOffsetType); interval(string Field1, string Field2); fieldreference(string Tablename); basefieldreference(string Basetablename); formula(string PIEGoal) /* has ValueType */.
    metaValueOffsetType = dateoffset;dateoffset_end; minutoffset;minutoffset_end; minutoffset_startdate; minutoffset_enddate;timeoffset;timeoffset_end.

    enumElement = ee(string Functor, integer DiscreteValue, string LanguageKey,  boolean Hide, string Comment, string* FieldValues).
    domainDef = optional(string ENumName) ; external(string QualifiedDomaiName, string PrologCoding).


    comment =  none; comment(string); commentlist(string*).

    order               =  unsigned.
    keyLength           =  unsigned.
    field               =  integer.
    fieldName           =  string.

    tableFields         = tablefields(table, field*).
    tableFieldNames     = tablefieldnames(table,fieldname*).

    fieldIntv           =
        fieldeq(field);
        fieldintv(field,field).

    dBConstraint        =
        foreign_key(string Constraint_name, table,field*, table, field*);
        foreign_intv(dBConstraintforeignType,string Constraint_name, table, fieldIntv*, table,fieldIntv*).

    dBConstraintforeignType =
        key;
        relation1n;
        relation101.

    fieldDef_list = fieldDef*.
    field_list = field*.
    fieldIntv_list = fieldIntv*.

predicates
    fieldnamelist_fieldList : (string* FieldNameList,  fieldDef_list) -> field_list.
    indexfieldist_fieldNameList : (indexFieldDef*) -> string* FieldNameList.

predicates
    valueType_FieldType:(val::valueType) -> string.
predicates
    getFieldName:(fieldDef) -> fieldName.
    setFieldName:(fieldDef, fieldName) -> fieldDef.
    getValueType:(fieldDef) -> val::valueType.
    getIndexLength:(fieldDef) -> integer.
    getMandatory:(fieldDef) -> boolean.
    getMandatoryUI:(fieldDef) -> mandatoryUI.
    getDefault:(fieldDef) -> field_default.
    getReference:(fieldDef) -> fieldreference.
    setReference:(fieldDef, fieldreference) -> fieldDef.
    getIsShown:(fieldDef) -> boolean.
    getProperties:(fieldDef) -> string*.
    getMissingProperties:(fieldDef) -> string*.
    getDefaultValue_dt:(fieldDef) -> val::value determ.
    getSequence_dt:(fieldDef) -> string Sequencename determ.
    getFollows_dt:(fieldDef) -> string Tablename determ.
    getFieldConstraint_dt:(fieldDef) -> string Constraintname determ.
    getMetaValueType:(fieldDef) ->  metaValueType.
    hasForeignKey:(fieldDef, foreignKeyProperty* [out], string ForeignTable [out], string ForeignFieldName [out]) determ.
    hasGenerateAsObject:(fieldDef) -> string ObjectName determ.
    hasGenerateAsObjectClassName:(fieldDef) -> string ClassName determ.
    isKeyField:(fieldDef, string Table) -> boolean.
    isKeyFieldname:(string FieldName, string Table) -> boolean.
    getCommentStr:(fieldDef) -> string Comment.
    getComment:(fieldDef) -> comment.
    stringList_comment:(string* COmmentLIst) -> comment.

predicates
    getPrologTypeStr:(fieldDef) -> string.
    getPrologToDomainFunction:(fieldDef) -> string.
    getPrologToValueFunction:(fieldDef) -> string.

end class dbtools
