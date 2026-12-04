implement parse
    open core, val, dbtools, strings, tools

constants
    staffForAdmDbScope_name : string = "staffforadmdb".
    tableIsIndexOrganizedProperty : string = "tableIsIndexOrganized".

class facts
    generatorScope : scope := staffScope.
    generatorScopeSimpleAdm : scope := staffScope.
    staffdb_name : string := "staffdb".
    varcharLengthUnitProperty : string := "".
    sqlTerminator : string := ";".
    filenameSuffix: string := "".
    simulation : boolean := false.

    useNULLforNULL : boolean := false.
    noSortSystemtableDef : boolean := false.
    generateSqlForeignConstraints : boolean := false.
    useOldFieldnameMap : boolean := false.
    useStar1 : string := "*1" [used].
    useStar2 : string := "*2".

class predicates
    extraFirstFieldCreate : (string TableName) -> string. /* with , */
    extraFirstFieldName : (string TableName) -> string. /* with , */
    extraFirstFieldName : (string TableName, boolean IsSystemTable) -> string. /* with , */
    tableNameWithPrefix : (string TableName) -> string.

clauses
    extraFirstFieldCreate(_) = "" :-
            simulation = false,
        !.
    extraFirstFieldCreate("sysversion") = "" :-
        !.
    extraFirstFieldCreate(_) = "  simulation integer not null,\n".

clauses
    tableNameWithPrefix(TableName) = TableName :-
        simulation = false,
        !.
    tableNameWithPrefix(TableName) = TableName :-
        "sysversion" = TableName,
        !.
    tableNameWithPrefix(TableName) = TableName :-
        system_table_def(TableNameX,_,_,_,_,_),
        string::equalIgnoreCase(TableNameX,TableName),
        !.
    tableNameWithPrefix(TableName) = string::concat("s_", TableName).

clauses
    extraFirstFieldName(_, true) = "" :-
        !.
    extraFirstFieldName(TableName, _) = extraFirstFieldName(TableName).

clauses
    extraFirstFieldName(_) = "" :-
        simulation = false,
        !.
    extraFirstFieldName("sysversion") = "" :-
        !.
    extraFirstFieldName(_) = "simulation ,".

class predicates
    isAnyStaffAdmScope : () determ.
clauses
    isAnyStaffAdmScope()   :-
        generatorScope in [admDBInStaffDBScope, staffadmScope].

domains
    lsrw = lsrw(string * LockList, string* FullSliceList, perspectiveSlice*, string** WebSlices).
    validity_relevance_tablereference{T1, T2, T3,T4,T5} = validity_relevance_tablereference(T1, T2, T3,T4,T5).
    shortLabel_Label_DefaultFields{T1, T2, T3} = shortLabel_Label_DefaultFields(T1, T2, T3).


class facts - last_parse_succes_database
  last_parse_succes_fact : (string Succes) single.
  logStream : outputStream := erroneous.

class predicates
  initCap : (string) -> string   procedure(i).
clauses
  initCap(String) = StringIC :-
    strings::frontstring(String, 1, FirstC, StringRest),
    UFirstC = string::toUpperCase(FirstC),
    StringIC = string::concat(UFirstC, StringRest).

class predicates
    hasObjectProperty:(string Property, commonProperty_List ObjectProperties) determ.
clauses
    hasObjectProperty(Property, ObjectProperties) :-
        objectproperty_def(TokenDef, _),
        string::equalIgnoreCase(TokenDef, Property),
        !,
        list::isMember(objectProperty(TokenDef), ObjectProperties).

class predicates
  last_parse_succes : (string*, ...).

clauses
  last_parse_succes(L, ...) :-
    SOut = string::concat(string::write(...), ":", string::concatWithDelimiter(list::take(9,L), " ")),
    assert(last_parse_succes_fact(SOut)).

 class predicates
  tryGetFieldByName : (fieldName,fieldDef_List, field, string Name)
  determ (i,i,o,o).
  getFieldInfo : (fieldName,valueType, integer, fieldDef_List,field)
  procedure(o,o,o,i,i).
  fieldname_member_nd : (fieldName, fieldDef_List)
  nondeterm(o,i).
  fieldnametrim_member_nd : (database_output_format, table ChangedTable, string FieldorFunction, fieldDef_List)
  nondeterm(i,i,o,i).

  formatField_WithDefault : (database_output_format, table ChangedTable, fieldDef) -> string .

class predicates
    member_nd : (Elem Value [out], Elem* List) nondeterm.

clauses
    member_nd(E,L) :-
        E = list::getMember_nd(L).

clauses
  fieldname_member_nd(FieldName, FieldDef_List) :-
    member_nd(FieldDef, FieldDef_List),
      Fieldname = getFieldname(FieldDef).

clauses
    fieldnametrim_member_nd(DatabaseFormat, ChangedTable, FieldOrFunction, FieldDef_List) :-
        FieldDef in  FieldDef_List,
        FieldOrFunction = formatField_WithDefault(DatabaseFormat, ChangedTable, FieldDef).

class predicates
    fieldname_map_all_dt : (string, string)
    determ(i,o).

clauses
    fieldname_map_all_dt("start", "pdcstart") :- !.
    fieldname_map_all_dt("row",   "pdcrow") :- !.
    fieldname_map_all_dt("rows",  "pdcrows") :- !.
    fieldname_map_all_dt("group", "pdcgroup") :- !.
    fieldname_map_all_dt("index", "pdcindex") :- !.

class predicates
    fieldname_map_sql_dt : (string, string)
    determ (i,o).
clauses
      /* ms sql touched_table anvender "pdcname" i ms sql server */
      fieldname_map_sql_dt("end", "pdcend").
      fieldname_map_sql_dt("value", "pdcvalue").
      fieldname_map_sql_dt("text", "pdctext").
      fieldname_map_sql_dt("id", "pdcid").
      fieldname_map_sql_dt("min", "pdcmin").
      fieldname_map_sql_dt("work", "pdcwork").
      fieldname_map_sql_dt("rule", "pdcrule").

clauses
    fieldname_map(_, Fieldname) = NewFieldName :-
        useOldFieldnameMap=true,
        fieldname_map_all_dt(string::toLowerCase(Fieldname), NewFieldName),
        !.
    fieldname_map(ms_sql_format, Fieldname) = NewFieldName :-
        useOldFieldnameMap=true,
        fieldname_map_sql_dt(string::toLowerCase(Fieldname), NewFieldName),
        !.
    fieldname_map(_, Fieldname) = string::concat("pdc", Fieldname) :-
        useOldFieldnameMap=false,
        fieldnamemap_db(Fieldname),
        !.
    fieldname_map(_, Fieldname) = Fieldname.

class predicates
      fieldname_map_list: (database_output_format, string* Fieldname_list /* Tablename */) -> string*.

clauses
    fieldname_map_list(Format, NameList) = [fieldname_map(Format, Name) || Name = list::getMember_nd(NameList)].


constants
    pseudoTableList : string* = ["procedure", "function", "index"].

domains
    changed_dom = dbnew; dbchanged; dbdeleted; dbrenamed.

class facts
    dataModelComment: boolean := true.
    tableComment: boolean := true.
    columnComment: boolean := true.

class facts -  util_db
  old_version_def : (scope, string OldVersion).
  generic_interface_txt : (string).
  changed_table_field : (table Table, fieldname TableField, changed_dom, string  InitialValue_Or_Old_Name).
  deletedProcedures : string* := [].
  deletedFunctions : string* := [].
  deletesetting_db:(string SettingName).
  addsetting_db:(string SettingName, string Value, string Comment).
  updateDefault_db:(string Table, string Fieldname).
  fieldnamemap_db:(string FieldnameMap).
  varchar_db:(database_output_format, string Varchar) determ.
  integer_db:(database_output_format, string Integer) determ.
  sysversion_table_name_fact:(string SysversionTable) determ.
  identity_trigger : (string Table, string Field, string Name).
  initialField:(string Table, string Fieldname, val::value InitialValue).
  warning_Line:(string Line).

class predicates
  expr_table_fieldname : (string TableFieldname, string Table, string FieldOrEmpty) /* person1 -> person1, "" eller person1.name -> person1, name*/
  procedure(i,o,o).

strVal : (string,string [out]).
strVal : (string) ->string.

clauses
  expr_table_fieldname(TableFieldname, Table, Fieldname) :-
    strVal(TableFieldname,TableFieldname1),
    string5x::searchchar(TableFieldname1, '.', Pos),
    Pos1 = Pos -1,
    frontstring(TableFieldname1, Pos1, Table, DotAndFieldname),
    string::frontChar(DotAndFieldname, _Dot, Fieldname),
    !.
  expr_table_fieldname(Table, Table1, "") :-
    strVal(Table, Table1).

class predicates
    defaultValueStr : (database_output_format, valueType, field_default OptDefault, string Fieldname, mandatoryUI) -> string .
    defaultValueStr_dt : (database_output_format, valueType, field_default OptDefault, string Fieldname, mandatoryUI) -> string determ.

clauses
   defaultValueStr_dt(_, _, default(val::null_value), _, _) = _:-
        !,
        fail.
   defaultValueStr_dt(_, _, default(Value), _, _) = tool_value_str(Value,quotes):-
        !.
   defaultValueStr_dt(DBFM, val::datetime, function(Function), _, _) = Default:-
        _ = string::search(Function, "now"),
        !,
        Default = if DBFM= oracle_format then "sysdate" else "GETDATE()" end if.
    defaultValueStr_dt(_, val::strings, dbtools::none, _, free) = tool_value_str(str(""),quotes).

clauses
   defaultValueStr(Format, ValueType, FieldDefault, FieldName, Mandatory) = DefaultValueStr :-
        DefaultValueStr = defaultValueStr_dt(Format, ValueType, FieldDefault, FieldName, Mandatory),
        !.
   defaultValueStr(_, ValueType, _, FieldName, _) = DefaultValueStr :-
        ValueTypeStr = toString(ValueType),
        DefaultValueStr = string::format("/* insert  default for %s:%s */", FieldName, ValueTypeStr).

clauses
    formatField_WithDefault(DBFM, ChangedTable, FieldDef) = DefaultValueStr :-
        FieldDef = dbtools::field(FieldName, _, ValueType,_,_, _, Mandatory, _, OptDefault, _,_,_,_),
        changed_table_field(ChangedTableX, FieldNameX, Op, InitialStr),
        list::isMember(Op, [dbnew, dbrenamed]),
        string::equalIgnoreCase(ChangedTable, ChangedTableX),
        string::equalIgnoreCase(FieldName, FieldNameX),
        if Op = dbrenamed then
            DefaultValueStr = InitialStr
        else
            if OptDefault = dbtools::none then
                if initialField(ChangedTable, Fieldname, InitialValue), ! then
                    DefaultValueStr = defaultValueStr(DBFM, ValueType, default(InitialValue), FieldName, Mandatory)
                else
                    if not(InitialStr="") then
                        if  string::frontToken(InitialStr, Colon, InitialFieldName) and Colon = ":" then
                            DefaultValueStr = InitialFieldName
                        else
                            tool_str_value(InitialStr, ValueType, InitialValue1),
                            DefaultValueStr = defaultValueStr(DBFM, ValueType, default(InitialValue1), FieldName, Mandatory)
                        end if
                    else
                        fail
                    end if
                end if
            else
                DefaultValueStr = defaultValueStr(DBFM, ValueType,OptDefault, FieldName, Mandatory)
            end if
        end if,
        !.
    formatField_WithDefault(ms_sql_format, _, FieldDef) = FieldOrFunction :-
        strings = dbtools::getValueType(FieldDef),
        FieldName = dbtools::getFieldName(FieldDef),
        ILen = dbtools::getIndexLength(FieldDef),
        ILen >= 20,
        !,
        FieldOrFunction = string::format("rtrim(cast(% as %(%)))", fieldname_map(ms_sql_format, FieldName), varchar(ms_sql_format), ILen).
    formatField_WithDefault(Format,  _, FieldDef) = FieldName :-
        FieldName = fieldname_map(Format, getFIeldname(FieldDef)).


class predicates
    parseForeignKeyPropertyList:(string* TOkenList, foreignKeyProperty* [out]) -> string * RestLIst.
clauses
    parseForeignKeyPropertyList(["(", ForeignKeyPropertyStr |L1], [ForeignKeyProperty |ForeignKeyPropertyList]) = parseForeignKeyPropertyList(["(" | L1],  ForeignKeyPropertyList) :-
        ForeignKeyProperty = tryToTerm(ForeignKeyPropertyStr),
        !.
    parseForeignKeyPropertyList(["(", ")"| L], []) = L :-
        !.
    parseForeignKeyPropertyList(L, []) = L.


clauses
    getFieldInfo( FN,FT,IL,FDL,F) :-
        FD = list::nth(convert(positive, F-1), FDL),
        FD = dbtools::field(FN,_, FT,IL,_,_,_,_,_,_,_,_,_).

class predicates
    parse_fieldexpr_or_fieldexprlist_dt:(string* TOkenList, string* FieldExprList [out]) -> string * RestLIst determ.
clauses
    parse_fieldexpr_or_fieldexprlist_dt(["(", ")" | Rest ],  []) = Rest :-
        !.
    parse_fieldexpr_or_fieldexprlist_dt(["(", FN,  ")" | Rest ],  [strVal(FN)]) = Rest :-
        !.
    parse_fieldexpr_or_fieldexprlist_dt(["(", FN,"," | Rest1],  [strVal(FN)|FNRest]) = Rest :-
        !,
        Rest = parse_fieldexpr_or_fieldexprlist_dt(["(" | Rest1],  FNRest).
    parse_fieldexpr_or_fieldexprlist_dt([FN | Rest ], [strVal(FN)]) = Rest :-
        !.

clauses
    parse_fieldnamelist_dt([")" | Rest ], _, []) = Rest :-  /* ) is stop token */
        !.
    parse_fieldnamelist_dt([FN, Comma | Rest ], FDL,  FNL) = NewRest :-  /* ) is stop token */
        !,
        NewFN = tryValidateFieldname(FN, FDL),
        if not(Comma = ",") then
            NewRest = [Comma | Rest],
            FNL = [NewFN]
        else
            NewRest = parse_fieldnamelist_dt(Rest, FDL, NewFNL),
            FNL = [NewFN | NewFNL]
        end if.
clauses
    tryValidateFieldname(FN,_) = strVal(FN) :-
        [Table, Fieldname] = string::split_delimiter(strVal(FN), "."),
        !,
        FDL = fielddef_dt(Table, _),
        _ = tryValidateFieldname(Fieldname, FDL).
    tryValidateFieldname(FN, FDL) = strVal(FN):-
        FD = list::getMember_nd(FDL),
            string::equalIgnoreCase(strVal(FN), dbtools::getFieldName(FD)),
            !.


clauses
    tryGetFieldByName(FNIn,FDL, F, FN):-
        list::memberIndex_nd(FD, I, FDL),
            FN = dbtools::getFieldName(FD),
            string::equalIgnoreCase(FN, strVal(FNIn)),
            !,
            F = convert(dbtools::field, I+1).

clauses
    fieldpropertyList() =  [P || fieldproperty_def(P,_)].

class facts - temp_db
    fieldfunction_def : (string Function, string Description).
    objectproperty_def : (string PropertyName, string Comment).
    groupproperty_def : (string PropertyName, string Comment).
    fieldproperty_def : (string PropertyName, string Comment).
    temp_slice_def_List : tuple{string Table, string SliceType, string Name, string*}* := [].
    temp_lock_def : tuple{string Table, string*} := tuple("", []).
    temp_label : tuple{string Table, string*} := tuple("", []).
    temp_shortlabel : tuple{string Table, string*} := tuple("", []).
    temp_defaultfields : tuple{string Table, string*} := tuple("", []).

    version_comment_def : (scope, string Version, string Misc).
    field_type : (string DatabaseType, /* oracle ; mssql */ valueType PDCType, integer PDCLength, string DBType /* -1 = no length */).

domains
    triggerType = insert().

class facts - comment_db
  table_comment : (string Table, string* Comment).
  interface_comment : (string Table, boolean Read, string InterfaceNumber, string* Comment).
  procedure_def : (string DatabaseType, string ProcedureName, string ProcedureDef).
  trigger_def : (string DatabaseType, string TriggerName, string Table, triggerType, string ProcedureDef).

  dbtype_def : (string DatabaseType, string DbTypeName, string DbTypeDef).
  initialize_def : (string DatabaseType, string InitializeName, string InitializeDef).
  databaseindex_def : (string Table, string Index, string* IndexComment, boolean PrimaryIndex,  boolean UniqueIndex,  string* FieldNames).
  interface_def : (string Table, boolean Read, string InterfaceNumber, string* FieldNames).

domains
    sequenceValueType=
        oldStyle; stringType; integerType.

class facts - parse_database
    version_def : (scope, string Version, string Misc).
    group_def : (string Group, string Description, commonProperty_List GroupProperties).
    fieldconstraint_def : (string Fieldconstraint, string Description).
    perspective_def: (string Perspective, string Description).
    table_def : (table, tuple{integer TableNumber, string TableVersion, string Responsible} TableNumber__TableVersion__TableVersionChecksum__Responsible,  string ObjectName, string Group, scope*, validity_relevance_tablereference{timeDimension, relevance, snapshot SnapShot, eraseModule Erase, tablereference*}, lsrw, commonProperty_List ObjectPropertyList, shortLabel_Label_DefaultFields{string* ShortLabel, string* Label, string* DefaultFields}, prologProperty*, fieldDef_List, fieldDef_List VirtualFields).
    object_def : (string ObjectName, string Responsible, string Group, tablereference*, commonProperty_List ObjectPropertyList, timeDimension, shortLabel_Label_DefaultFields{string* ShortLabel, string* Label, string* DefaultFields}, prologProperty*, fieldDef_List, fieldDef_List VirtualFields).
    index_def : (table, index, boolean Primary_index,dbtools::indexFieldDef*).
    enum_def : (string Enumname, tuple{string FieldName, string MetaType}* TableFIelds, enumElement*, string* Comment).
    domain_def : (string DomainName, integer DatabaseFieldSize, boolean ManuelConversion,  domainDef, optional{string Default} OptDefault, string* Comment).
    constraint_def : (dbconstraint).
    sequence_def : (string Name, scope*, sequenceValueType, integer StartWith, integer Factor, integer Cache).
    system_table_def : (table, string Group, scope*, eraseModule, commonProperty_List ObjectPropertyList, fieldDef_List).

    identity_def : (string Name).

class predicates
  fielddef_dt : (table, fieldDef_List VirtualFDL [out]) -> fieldDef_List determ.
  getFielddef: (table) -> fieldDef_List [programPoint].
  hasGeneratorScope : (table) determ.
  properties_dt: (table) -> commonProperty_List determ.
  tablename_dt : (table) -> string Tablename determ.
  tablename_nd : () -> string Tablename nondeterm.
  scopeList : (table) -> scope*.

clauses
  scopeList(Table) = ScopeList :-
    table_def(TableDefname, _,_,_,ScopeList,_,_,_,_,_,_,_),
        string::equalIgnoreCase(TableDefname, Table),
        !.
  scopeList(_) = [].

clauses
  tablename_nd() = TableDefname :-
    table_def(TableDefname, _,_,_,_,_,_,_,_,_,_,_).

clauses
  tablename_dt(Table) = TableDefname :-
    TableDefname= tablename_nd(),
    string::equalIgnoreCase(Table, TableDefname),
    !.
  tablename_dt(Table) = TableDefname :-
    system_table_def(TableDefname,_,_,_,_,_),
    string::equalIgnoreCase(Table, TableDefname),
    !.

clauses
  properties_dt(Table) = Properties :-
    table_def(TableDefname, _, _,_,_,_,_,Properties,_, _,_,_),
    string::equalIgnoreCase(Table, TableDefname),
    !.
  properties_dt(Table) = Properties :-
    system_table_def(TableDefname, _,_,_, Properties,_),
    string::equalIgnoreCase(Table, TableDefname),
    !.

clauses
    fielddef_dt(Table, VFDL) = FieldDef_List :-
        table_def(TableDefname, _,_,_,_,_,_,_,_, _,FieldDef_List,VFDL),
        string::equalIgnoreCase(Table, TableDefname),
        !.
    fielddef_dt(Table, []) = FieldDef_List :-
        system_table_def(TableDefname, _,_,_,_,FieldDef_List),
        string::equalIgnoreCase(Table, TableDefname),
        !.
clauses
    getFielddef_explicit(_,Table) = FDL :-
        FDL = fielddef_dt(Table, _),
        !.
    getFielddef_explicit(programPoint(_, PredicateName,  _),Table) = _ :-
        exception::raise_error("no fielddef for ", Table, " at ", PredicateName).

clauses
    hasGeneratorScope(Table) :-
        table_def(TableDefname, _, _,_,ScopeList,_,_,_,_, _,_,_),
        string::equalIgnoreCase(Table, TableDefname),
        (list::isMember(generatorScope, ScopeList) or (generatorScope = dbtools::admDBInStaffDBScope and ScopeList =[staffadmScope])),
        !.
    hasGeneratorScope(Table) :-
        system_table_def(TableDefname, _,ScopeList,_,_,_),
        string::equalIgnoreCase(Table, TableDefname),
        (list::isMember(generatorScope, ScopeList) or (generatorScope = dbtools::admDBInStaffDBScope and ScopeList =[staffadmScope])),
        !.

clauses
    verify_tablegroup_dt(Group, _) = GroupCorrectCase :-
        group_def(GroupCorrectCase, _, _),
          string::equalIgnoreCase(Group, GroupCorrectCase),
          !.
    verify_tablegroup_dt(Group, Table) = _ :-
        stdio::write("\nGroup not found: ", Group, " for table ", Table, "\n\n"),
        fail.

domains
    tableType = table; systemTable; objectNoTable.

class predicates

write_tokenlist : (string* Tokens).

parse_decls : (string*,string*) determ (i,o).
parse_propertydefs : (string*, string*) determ  (i,o).
parse_tablegroupdefs : (string*, string*) determ  (i,o).
parse_fieldConstraintdefs : (string*, string*) determ  (i,o).
parse_perspectives : (string*) -> string* determ.
parse_fieldfunctions : (string*, string*) determ  (i,o).
parse_table : (string*) -> string* determ.
parse_systemtable : (string*) -> string* determ.
parse_object : (string*) -> string* determ.
parse_interface : (string*,string*) determ (i,o).
parse_procedure : (string*,string*)  determ (i,o).
parse_dbtype : (string*,string*)  determ (i,o).
parse_initialize : (string*,string*)  determ (i,o).
parse_sequence : (string*,string*)  determ(i,o).
parse_any_def : (string Token, optional{string* ParsedTokenList} OptParsedTokenList, string* TokenListIn, string Def [out]) -> string* RestTokenList determ.
parse_constraint : (string*,string*) determ (i,o).
parse_version_dt : (string*) -> string*determ.
parse_Fielddefs_dt : (tableType, string*, table, fielddef_list [out], fielddef_list VirtuelFields [out])  -> string* RestList determ.
%parse_stampfield(string*,string*,Table,FieldDef_List,Field)
%parse_lockfields(string*,string*,Table,FieldDef_List,Field_List)
%parse_lockfields1(string*,string*,Table,FieldDef_List,Field_List)
parse_properties : (propertyType, string* T1, string* T2 [out], commonProperty_List ObjectPropertyList [out]) determ.
verify_tablegroup_dt : (string Group, string Table) -> string GroupCorrectCase determ.

parse_object_comments : (string* L20,  string StopToken /* just in the next 20 tokens */, string* CommentList [out]) -> string*.
parse_comments : (string* L20,  string StopToken, string* CommentList [out]) -> string*.
comment_field_type : (string Table, string Name1, valueType FType, integer FILen)
 procedure (i,i,i,i).
comment_field_type : (string Table, string Name1, valueType FType)
 procedure (i,i,i).
parse_table_constraints : (tableType, string*,table,fieldDef_list, dbtools::timeDimension [out], dbtools::relevance [out], dbtools::snapshot Snapshot [out], dbtools::eraseModule Erase [out], dbtools::tablereference* [out]) -> string*  RestList determ.
parse_table_constraint : (tableType, string* ,string* ,table, fieldDef_list) determ (i,i,o,i,i).
parse_table_extendedinfos_dt : (string*, table,fieldDef_list FDL,  fielddef_list VirtuelFieldList) -> string* determ.
parse_table_extendedinfo_dt : (string* ,table,fieldDef_list FDL,  fielddef_list VirtuelFieldList) -> string* determ.
parse_type_dt : (string Type, valueType)   determ(i,o).
parse_fieldattributes_dt : (string*,table, fieldName,valueType, integer Length, metaValueType [out], mandatoryUI Mandatory [out],  showUI ShowInUiDefault, showUI ShowInUi [out], field_default OptDefault [out], fieldreference [out], virtual IsVirtual [out])  -> string* Rest determ.
parse_metaValueType : (string* ,string*[out],table,fieldName,valueType, integer Length) -> metaValueType.
parse_prologMandatory : (string*,string*,table,fieldName,valueType, mandatoryUI Mandatory)
 determ(i,o,i,i,i,o).
parse_prologDefault : (string*,string*,table,fieldName,valueType, field_default OptDefault)
 determ(i,o,i,i,i,o).
parse_prologInitial : (string*, table, fieldName, valueType) -> string*.

parse_index : (string*,string*) determ (i,o).
parse_enum_dt : (string*,string*)  determ (i,o).
parse_domain_dt : (string*,string*)  determ (i,o).
parse_indexfields_dt : (string Table, string* TokenListIn,string* TokenListOut [out], fieldDef_List, indexFieldDef* [out]) determ.
parse_fieldnamelist_dt : (string*, fieldDef_List, string* FieldNames [out]) -> string* determ. /* ) is stop token */
tryValidateFieldname : (fieldName,fieldDef_List) -> string determ. /* table.fieldname is allowed */
parse_interfacefields : (string*,string*, fieldDef_List,string* FieldNames)
 procedure(i,o,i,o).

substitute_decls : (string* , string* )
procedure (i,o).


constants
    line_length : integer = 120.

class predicates
    replace_char_string:(char, string, string, string[out]).

clauses
replace_char_string(FromChar,ToStr,InStr,OutStr):-
  FoundPos = string::searchchar(InStr,FromChar),
  string5x::frontstr(FoundPos,InStr,FrontStr,RestString1),
  string5x::frontchar(RestString1,_,RestString2),	% Fjern tegn
  !,
  replace_char_string(FromChar,ToStr,RestString2, RestString3),
  OutStr = string::concatlist([FrontStr, ToStr, RestString3]).
replace_char_string(_,_,InStr,InStr).

class predicates
    l_format_field_comment : (database_output_format, string Table, fieldDef, string Comment [out], string LineComment [out]).
    write_table_comment : (database_output_format, string Table, string* ColComments).

    write_simulation_view:(database_output_format, string Table, fieldDef*, boolean DirectOnly).

clauses
    write_simulation_view(_,_,_, _) :- % http://docs.oracle.com/cd/B28359_01/network.111/b28531/app_context.htm
        simulation = false,
        !.
    write_simulation_view(_, "sysversion", _,_) :-
        !.
    write_simulation_view(DBFM, Table, FDL, DirectOnly) :-
        ExtraFields = ", pdcdeleted, pdclasttrans, pdcsession ",
        FNL = list::map(FDL, dbtools::getFieldName),
        FNL2 = list::map(FNL,  {(F) = string::concat("t.", fieldname_map(DBFM, F))}),
        TriggerName = string::concat("i_", Table),
        FullFieldListStr2 = string::write(string::concatWithDelimiter(FNL2, ", "), ExtraFields),
        if DBFM = oracle_format then
            SimulationWhere = "sys_context('staff','simulation')",
            VIewStr2 = string::write("\ncreate or replace trigger ", TriggerName,"\nBEFORE insert ON ", tableNameWithPrefix(Table), "\nfor each row\nBEGIN\n  :new.simulation := coalesce(sys_context('staff', 'simulation'),:new.simulation);\nEND;\n/\n")
        else
            SimulationWhere =  "(SELECT convert(integer, context_info) FROM sys.dm_exec_requests WHERE session_id = @@SPID AND request_id = CURRENT_REQUEST_ID())",
            VIewStr2 = string::write(
                    "go\nif exists (select * from dbo.sysobjects where id = object_id('",TriggerName,"'))\n",
                    "drop trigger ", TriggerName,";\n",
                    "go\n\ncreate  trigger ", TriggerName," on ", tableNameWithPrefix(Table)," instead of insert\n",
                    "as  \n  SET NOCOUNT ON\nbegin\n",
                    "    insert into ",tableNameWithPrefix(Table)," select convert(integer, context_info), ", FullFieldListStr2, " from inserted t, sys.dm_exec_requests WHERE session_id = @@SPID AND request_id = CURRENT_REQUEST_ID()\n",
                    "end;\ngo\n\n")
        end if,
        VIewStr =string::write("\n", if DBFM = oracle_format then "create or replace view " else "go\n\ncreate  view " end if, Table, " as select ", FullFieldListStr2, " from ", tableNameWithPrefix(Table),  " t\nwhere simulation = ", SimulationWhere, ";\n\n"),
        if DirectOnly= false then
            simulationViewStream:write(ViewStr, ViewStr2)
        end if,
        file5x::write(ViewStr, ViewStr2).

class predicates
    write_simpleview: (database_output_format, table, fieldDef*, boolean WithEnumJoin).
clauses
    write_simpleview(DBFM, Table, FDL, WithEnumJoin) :-
        if WithEnumJoin = true then
            Prefix = "v__"
        else
            Prefix = "v_"
        end if,
        if DBFM = ms_sql_format then
            DBOPrefix = "dbo.",
            simpleViewStream:write("if exists (select * from sys.views where object_id = object_id(N'[dbo].[", Prefix, Table, "]'))\n  drop view [dbo].[", Prefix, Table, "]\nGO\n"),
            simpleViewStream:write("if not exists (select * from sys.views where object_id = object_id(N'[dbo].[", Prefix, Table, "]'))\n  create view [dbo].[", Prefix, Table, "] as select\n    ")
        else
            DBOPrefix = "",
            simpleViewStream:write("create or replace view ", Prefix, Table, " as select \n    ")
        end if,
        From = varM{string}::new(Table),
        EnumIndex = varM_integer::new(0),
        foreach FD in FDL do
            FieldName = dbtools::getFieldName(FD),
            ViewFieldName = fieldname_map(DBFM, FieldName),
            TableFieldName = fieldname_map(DBFM, FieldName),
            MetaValueType = dbtools::getMetaValueType(FD),
            if MetaValueType = offset(MetaValueOffsetType) then
                if MetaValueOffsetType in [dateoffset, dateoffset_end] then
                    ViewFieldNameExpr = string::concat(DBOPrefix, "do_date(", TableFieldName, ")"),
                    ExtraValueField = true
                elseif MetaValueOffsetType in [minutoffset, minutoffset_end, minutoffset_startdate, minutoffset_enddate] then
                    ViewFieldNameExpr = string::concat(DBOPrefix, "mo_date(", TableFieldName, ")"),
                    ExtraValueField = true
                elseif MetaValueOffsetType in [timeoffset, timeoffset_end] then
                    ViewFieldNameExpr = TableFieldName,
                    ExtraValueField = false
                else
                    exception::raise_error(MetaValueOffsetType," is not handled")
                end if,
                simpleViewStream:write(ViewFieldNameExpr, " as ", ViewFieldName, ",")
            elseif MetaValueType = enum(EnumName) then
                if WithEnumJoin = true then
                    EnumIndex:add(1),
                    simpleViewStream:write("enumTable", EnumIndex:value,".enumText as ", ViewFieldName, ","),
                    From:value := string::write("(", From:value, " right outer join (select enumValue, enumText from enumTable where enumName = '", EnumName,"') enumTable", EnumIndex:value, " on enumValue = ", TableFieldName, ")")
                else
                    EnumValueList = [string::write("when ", DiscreteValue, " then '", LanguageKey,"' ") || enum_def(EnumName, _, EnumElementList, _), ee(_,  DiscreteValue, LanguageKey, _, _, _) in EnumElementList],
                    simpleViewStream:write("case ", TableFieldName, " ", string::concatList(EnumValueList), " else null end as ", ViewFieldName, ",")
                end if,
                ExtraValueField = true
            else
                if TableFieldName = ViewFieldName then
                    simpleViewStream:write(TableFieldName, ",")
                else
                    simpleViewStream:write(TableFieldName, " as ", ViewFieldName, ",")
                end if,
                ExtraValueField = false
            end if,
            if ExtraValueField = true then
                if string::tryFront(ViewFieldName, 29, ViewFieldNamePrefix, _) then
                else
                    ViewFieldNamePrefix = ViewFieldName
                end if,
                simpleViewStream:write("  ", TableFieldName, " as ", ViewFieldNamePrefix, "_,")
            end if,
            simpleViewStream:write("\n    ")
        end foreach,
        simpleViewStream:write("pdcSession, pdclasttrans, pdcDeleted\n"),
        simpleViewStream:write("  from ", From:value,";\n\n").

clauses
  l_format_field_comment(_,_, FieldDef, "", "") :-
    dbtools::none = getComment(FieldDef),
    !.
  l_format_field_comment(DBFM,Table, FieldDef, if dataModelComment = true then Comment else "" end if, LineComment) :-
    columnComment = true,
    DMComment = getComment(FieldDef),
    !,
    FieldName =getFieldName(FieldDef),
    if DMComment = comment(ColComment0) then
    else
        DMComment == commentlist(CommentLIst),
        delimlist(CommentList," ", ColComment0)
    end if,
    frontstring(ColComment0, 900, ColComment,_),
    replace_char_string('\'', "''", ColComment, QColComment),
    replace_char_string('\n', " ", QColComment, QQColComment),
    if DBFM = oracle_format then
        Comment = string::format("comment on column %s.%s IS '%s'%\n", tableNameWithPrefix(Table), fieldname_map(DBFM, FieldName), QQColComment, sqlTerminator)
    else
        % SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = Object_id('MyTable')
        Comment = string::write(string::format("if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('%s') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('%s') and name ='%s'))\n", tableNameWithPrefix(Table), tableNameWithPrefix(Table), fieldname_map(DBFM, FieldName)),
            string::format("execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', '%s','column','%s'\n\n", tableNameWithPrefix(Table), fieldname_map(DBFM, FieldName)),
                string::format("execute sp_addextendedproperty 'MS_Description', '%s', 'user', dbo, 'table', '%s','column','%s'\n", string::trim(QQColComment), tableNameWithPrefix(Table), fieldname_map(DBFM, FieldName)))
    end if,
    LineComment = string::format(" /* %s */", QQColComment),
    !.
  l_format_field_comment(_,_,_,"", "").

clauses
  write_table_comment(DBFM, Table, _ColCommentList) :-
    dataModelComment = true,
    table_comment(Table, CommentList),
    not(CommentList = []),
    not(CommentList = [""]),
    delimlist(CommentList, " ", Comment),
    replace_char_string('\'', "''", Comment, QComment),
    replace_char_string('\n', " ", QComment, QQComment),
    if DBFM = oracle_format then
        file5x::write("comment on table ", tableNameWithPrefix(Table), " is '", QQComment, "'", sqlTerminator,"\n")
    else
        file5x::write(string::format("if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('%s') and minor_id=0)\n", tableNameWithPrefix(Table))),
        file5x::write(string::format("execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', '%s'\n\n", tableNameWithPrefix(Table))),
        file5x::write(string::format("execute sp_addextendedproperty 'MS_Description', '%s', 'user', dbo, 'table', '%s'\n", string::trim(QQComment), tableNameWithPrefix(Table)))
    end if,
    file5x::nl,
    fail.
  write_table_comment(_, _Table, ColCommentList) :-
    delimlist(ColCommentList, "\n", ColComment),
    file5x::write(ColComment),
    file5x::nl,
    fail.
  write_table_comment(_,_,_).

clauses
    strVal("''", "") :-
        !.
    strVal("\"\"", "") :-
        !.
    strVal(S1, S)   :-
        string::frontChar(S1, C,S2),
        list::isMember(C,['\'','\"']),
        L = string::length(S2),
        L>1,
        L1=L-1,
        string5x::frontstr(L1,S2,S,_),
        !.
    strVal(S,S).
clauses
    strVal(S) = S2 :-
        strVal(S,S2).

class predicates
    l_make_writable : (string FileName).
    save_database_dt:(string ProFile) determ.
    save_database_dt:(string ProFile, string ConsultetContent) determ.
clauses
    save_database_dt(ProFile) :-
        MainFile = "_main.db",
        CommentFile = "_comment.db",
        l_make_writable(MainFile),
        try
            file::save(MainFile, parse_database, false())
        catch _ do
            console::write("\nError writing to  ",MainFile,"\n"),
            fail
        end try,
        l_make_writable(CommentFile),
        try
            file::save(CommentFile,comment_db, false())
        catch _ do
            console::write("\nError writing to ",CommentFile,"\n"),
            fail
        end try,
        if string::trim(ProFile) = "" then
            console::write("no prolog is updated\n")
        else
            MainFileStr = file::readString(MainFile, _),
            CommentFileStr = file::readString(CommentFile, _),
            FullFileStr = string::concat(MainFileStr, "\n", CommentFileStr),
            save_database_dt(ProFile, FullFileStr)
        end if.

class predicates
    validateDatamodel:(outputStream).
clauses
    validateDatamodel(Stream) :-
        Stream:write("/* Tables */\n"),
        GroupDelim = varM{string}::new(""),
        TableDelim = varM{string}::new(""),
        foreach group_def(Group, _, _)  do
            GroupDelim:value := string::concat("    /* Group: ", Group, " */\n"),
            TableListSorted = list::sort([T || table_def(T,  _, _, Group, _,_,_,_, _,_,_,_)]),
            foreach  Table = list::getMember_nd(TableListSorted),  table_def(Table,  _, _, _, _, validity_relevance_tablereference(_Validity, _Relevance, _Reference,_,_), lsrw(_,_,_,_), _objectPropertyList, shortLabel_Label_DefaultFields(_ShortLabel, _Label,_) , _, FieldDef_List,_) do
                foreach FD = list::getMember_nd(FieldDef_List) do
                    if dbtools::sequence(_) = getDefault(FD) and IFNL = primary_key_fields(Table) and list::length(IFNL) > 1, ! then
                        Stream:write(GroupDelim:value, TableDelim:value,"        % ", Table, ".", getFieldName(FD), " is declared sequence, but key is composite:", IFNL, "\nerror in the line above\n"),
                        GroupDelim:value := "",
                        TableDelim:value := ""
                    elseif dbtools::manualsequence(_) = getDefault(FD) and IFNL = primary_key_fields(Table) and list::length(IFNL) = 1, ! then
                        %Stream:write(GroupDelim:value, TableDelim:value,"        % ", Table, ".", getFieldName(FD), " is declared manualsequence, but key is single.\nerror in the line above\n"),
                        %GroupDelim:value := "",
                        %TableDelim:value := ""
                        succeed  % manualsequence is considered ok for singleton keys
                    elseif dbtools::manual = getDefault(FD) and IFNL = primary_key_fields(Table) and list::length(IFNL) = 1, ! then
                        succeed % key field is manual
                    elseif  IFNL = primary_key_fields(Table) and list::length(IFNL) = 1 and IFN = list::tryGetNth(0, IFNL) and string::equalIgnoreCase(IFN, getFieldName(FD)) then
                        Stream:write(GroupDelim:value, TableDelim:value,"            % ", Table, ".", getFieldName(FD), " key is single, but not is neither manual or sequence.\n"),
                        GroupDelim:value := "",
                        TableDelim:value := ""
                    end if
                end foreach
            end foreach
        end foreach,
        Stream:write("\n/* End of validation */\n\n").

constants
    comma_escape = ";-;-;-;-;-;".

class facts
    lastToken : string := erroneous.
clauses
        save_database_dt(ProFile, ConsultetContent) :-
            lastToken := "",
            tableDefTree := redBlackTree::emptyUnique(),
            FileStr = file::readString(ProFile, _),
            if ImpPos = string::search(FileStr, "implement", string::caseInsensitive) + string::length("implement") then
                string::front(FileStr, ImpPos, _, Rest),
                string::frontToken(Rest, ClassName, _)
            else
                ClassName = ""
            end if,
            if Pos0 = string::search(FileStr, generated_section_indicator) then
                string::front(FileStr, Pos0 -1, Prefix,_)
            else
                file::writeStringUtf8_bom(string::concat(ProFile, ".txt"), generated_section_indicator),
                console::write("\ncant change ", ProFile, "! " , generated_section_indicator, "is missing\n\n"),
                fail
            end if,

            FullFileLines = string::split_delimiter(ConsultetContent, "\n"),
            OutStream = outputStream_string::new(),
            TableTreeStream = outputStream_string::new(),
            try
                TableTreeStream:write(Prefix, "\n", generated_section_indicator, " ", nowStr()," by ", getWindowsUserStr(), "\n\nclauses\n"),
                OutStream:write(Prefix, "\n", generated_section_indicator, " ", nowStr()," by ", getWindowsUserStr(), "\n\nclauses\n"),
                validateDatamodel(OutStream),
                % version_def"
                foreach Line = list::getMember_nd(FullFileLines)  do
                    if string::frontToken(Line, Token, _) then
                        if list::isMember(Token, ["version_def"]) then
                            OutStream:write("    ", string::toLowerCase(Line),"\n")
                        end if
                    end if
                end foreach,
                OutStream:write("\n"),
                TempStream = outputStream_string::new(),
                TempStream:write("clauses\n"),

                TableListTableList = [tuple(tuple(Table,  TableNumberA, TableNumberB, ObjectName, Group, Scope, Validity, Relevance, SnapShot, Erase, Reference, Lock), tuple(FULLSliceList, RealSliceListList, WebSliceListList, ObjectPropertyList, ShortLabel, Label, DefaultFields,FieldDef_List, VirtualFieldDef_List)) ||
                            table_def(Table,  tuple(TableNumberA, TableNumberB,  _), ObjectName, Group, Scope, validity_relevance_tablereference(Validity, Relevance, SnapShot, Erase, Reference), lsrw(Lock,  FULLSliceList, RealSliceListList, WebSliceListList), ObjectPropertyList, shortLabel_Label_DefaultFields(ShortLabel, Label, DefaultFields) , _, FieldDef_List, VirtualFieldDef_List)],
                TableListSystemTableList =[tuple(tuple(Table,  -1, "1", "", Group, Scope, dbtools::none, dbtools::none, dbtools::unknown, Erase, [], []),  tuple([], [], [], ObjectPropertyList, [], [], [],FieldDef_List, [])) ||
                            system_table_def(Table, Group, Scope,  Erase, ObjectPropertyList, FieldDef_List)],

            TableListObjectList =[tuple(tuple(string::toLowerCase(ObjectName),  -2, "", ObjectName, Group, [dbtools::staffScope], Validity, dbtools::none, dbtools::unknown, dbtools::eraseNone, Reference, []), tuple([], [], [], ObjectPropertyList, ShortLabel, Label, DefaultFields,FieldDef_List, VirtualFieldDef_List)) ||
                    object_def(ObjectName,_, Group, Reference, ObjectPropertyList, Validity, shortLabel_Label_DefaultFields(ShortLabel, Label, DefaultFields) ,_, FieldDef_List, VirtualFieldDef_List)],


                foreach tuple(tuple(Table,  TableNumberA, TableNumberB, ObjectName, Group, Scope, Validity, Relevance, SnapShot, Erase, Reference, Lock), tuple(FULLSliceList, RealSliceListList, WebSliceListList, ObjectPropertyList, ShortLabel, Label, DefaultFields,FieldDef_List, VirtualFieldDef_List)) in list::append(TableListTableList, TableListSystemTableList, TableListObjectList) do
                    if index_nd(Table, _, true, KeyList) then
                    else
                        KeyList = ["error", "error", "error", "error", "error", "error"]
                    end if,
                    TreeFDL =
                            [NewField
                                ||
                                dbtools::field(FN, SN, VF, L, MVT, fieldinfo(IK1, INT1, _), MD, FS, FDx, FR01, GO, FP, FieldComment) == list::getMember_nd(FieldDef_List),
                                if FDx = default(val::str(FD_S)) then
                                    FD =default(val::str(string::replaceAll(FD_S, ",", comma_escape)))
                                elseif FDx = default(_) then
                                    FD =FDx
                                else
                                    FD = toTerm(string::toLowerCase(toString(FDx)))
                                end if,
                                if FN in FULLSliceList then
                                    IsSliceField = true
                                else
                                    IsSliceField = false
                                end if,
                                if FR01 = foreignkey(FKPL, FT01, FF01) then
                                    FR1 = foreignkey(list::remove(FKPL, noValidate), FT01, FF01)
                                elseif FR01 = embeddedReferences(FRList) then
                                    FR1 = embeddedReferences([foreignkey(list::remove(FA, noValidate),FB,FC) || foreignkey(FA,FB,FC) in FRList])
                                else
                                    FR1 = FR01
                                end if,
                                NewField = dbtools::field(string::toLowerCase(FN), SN, VF, L, MVT, fieldinfo(IK1, INT1, IsSliceField), MD, FS, FD, FR1, GO, FP, FieldComment)
                            ],
                    VirtualTreeFDL =
                            [VirtualNewField
                                ||
                                dbtools::field(VirtualFN, VirtualSN, VirtualVF, VirtualL, VirtualMVT, VirtualIK, VirtualMD, VirtualFS, VirtualFDx, VirtualFR, VirtualGO, VirtualFP,VirtualFieldComment) == list::getMember_nd(VirtualFieldDef_List),
                                if VirtualFDx = default(_) then
                                    VirtualFD =VirtualFDx
                                else
                                    VirtualFD = toTerm(string::toLowerCase(toString(VirtualFDx)))
                                end if,
                                VirtualNewField = dbtools::field(string::toLowerCase(VirtualFN), VirtualSN, VirtualVF, VirtualL, VirtualMVT, VirtualIK, VirtualMD, VirtualFS, VirtualFD, VirtualFR, VirtualGO, VirtualFP, VirtualFieldComment)
                            ],
                    if table_comment(Table, CommentList), ! then
                    else
                        CommentList = []
                    end if,
                    if databaseindex_def(Table, _, _, true, true,PrimaryIndexNameList) then
                    elseif index_def(Table, _, true,  IFDL) then
                        PrimaryIndexNameList = [PN || indexfield(_, PN, _,_) in IFDL]
                    else
                        PrimaryIndexNameList = []
                    end if,
                    OtherIndexList =  [if Uniq = false then nuiIndex(IndexName, OtherFIeldNameList) else uniqIndex(IndexName, OtherFIeldNameList) end if || databaseindex_def(Table, IndexName, _, false, Uniq, OtherFIeldNameList)],
                    InternalIndexList = [internalIndex(InternalName, Uniq, NewIIL) || index_def(Table, InternalName,  Uniq, IIL) and NewIIL = [indexfield(A,B,boolean::toBooleanInt(C)) || indexfield(A,_,B, C) in IIL]],
                    IndexInfo = indexInfo(KeyList, PrimaryIndexNameList, OtherIndexList, InternalIndexList),
                    tableDefTree  := redBlackTree::insert(tabledefTree, string::toLowerCase(Table), table_defRec(string::toLowerCase(Table),  tableNumber(TableNumberA, TableNumberB), ObjectName, Group, Scope,
                            IndexInfo, slicedef_(FULLSliceList, RealSliceListList, WebSliceListList), lockdef_(Lock),
                            timeDimension_(Validity), relevance_(Relevance),  snapshot_(SnapShot), erase_(Erase), tablereference_(Reference),
                            ObjectPropertyList, shortLabel_Label_DefaultFields(ShortLabel, Label, DefaultFields) , stringList_comment(CommentList), TreeFDL, VirtualTreeFDL))
                end foreach,
                % rest
                LineVar = varM{string}::new(""),
                foreach LineVar:value := list::getMember_nd(FullFileLines)  do
                    if string::frontToken(LineVar:value, Token, _) then
                        if Token <> lastToken then
                            TempStream:write("\n"),
                            lastToken := Token
                        end if,
                        if list::isMember(Token, ["version_def", "table_def","system_table_def", "index_def", "databaseindex_def", "object_def", "clauses", "enum_def", "domain_def", "table_comment", "interface_comment"]) then
                        else
                            LineVar:value := string::toLowerCase(LineVar:value),
                            LineVar:value := replaceProperties(LineVar:value),

                            TempStream:write("    ", LineVar:value,"\n")
                        end if
                    end if
                end foreach,
                TableTreeStream:write("\n%domains\n%        table_defRec = table_defRec(string Table, tuple{integer TableNumber, string TableVersion, string TableVersionChecksum}, string ObjectName, string Group, tablescope*, keylist{string* KeyList}, slicedef, lockdef{string* Lock}, timeDimension{timeDimension}, relevance{relevance}, snapshot{snapshot_eraseModule},  erase{snapshot_eraseModule}, tablereference{tablereference*}, tableProperty_List, shortLabel_Label_DefaultFields{string* ShortLabelFieldExprList, string* LabelFieldExprList, string* DefaultFields}, comment, fieldDef_List,  fieldDef_List VirtualField).\n\n"),
                TableDefTree = tableDefTree,
                redBlackTree::tree(_, Rep) = TableDefTree,
                RepVar = varM{string}::new(string::replaceAll(string::replaceAll(string::toLowerCase(toString(Rep)), ",", ", "), comma_escape, ",")),
                TableTreeStream:write("class predicates\n    cmp : (string, string) -> compareResult.\n\nclauses\n    cmp(A, B) = ::compare(A, B).\n"),
                TableTreeStream:write("\n% real table def\n\nconstants\n    tabledefTree : redBlackTree::tree{string, table_defRec} = ", "tree(treeProperty(cmp,unique),"),
                foreach tuple(FromStr, ToStr) = list::getMember_nd([
                        tuple("table_defrec", "table_defRec"), tuple("field(\"","     field(\""), tuple("comment(", "             comment("), tuple("commentlist(", "             commentlist("), tuple("keylist(","     keylist("), tuple("lockdef_(","     lockdef_("),
                        tuple("slicedef_(","     slicedef_("), tuple("timedimension_(","         timeDimension_("), tuple("relevance_(","         relevance_("), tuple("snapshot_(","         snapshot_("), tuple("erase_(","         erase_("), tuple("tablereference_(","         tablereference_(")
                        ]) do
                    RepVar:value := string::replaceAll(RepVar:value, FromStr, string::concat("\n      ", ToStr))
                end foreach,
                RepVar:value := replaceProperties(RepVar:value),
                TableTreeStream:write(stringRemoveTrailingLineSpace(RepVar:value), ").\n\n"),
                TableTreeStream:write("\nend implement ", ClassName, "_support\n"),
                OutStream:write(stringRemoveTrailingLineSpace(TempStream:getString())),
                TempStream:close(),
                OutStream:write("\nend implement ", ClassName, "\n"),
                fileGenerator::updateFile(OutStream:getString(), ProFile, 0),
                if string::hasSuffix(string::toLowerCase(ProFile), ".pro", _) then
                    string::front(ProFile, string::length(ProFile) - 4, First, _),
                    ProFile_ForTree = string::concat(First, "_support.pro"),
                    fileGenerator::updateFile(TableTreeStream:getString(), ProFile_ForTree, 0)
                else
                    exception::raise_error(Profile, ", doesnt end on  . pro")
                end if
            catch _ do
                fail
            finally
                OutStream:close(),
                TableTreeStream:close()
            end try.
class predicates
    replaceProperties:(string Lines ) -> string Lines.
clauses
    replaceProperties(Lines) = NewLines:value :-
        NewLines = varM{string}::new(Lines),
        foreach objectproperty_def(TPDEF, _) do
            foreach Def1 = list::getMember_nd([string::toLowerCase(TPDEF), TPDEF]) do
                TPFromStr = string::concat("objectProperty(\"", Def1, "\")"),
                NewLines:value := string::replaceAll(NewLines:value, TPFromStr, string::concat(TPDEF, "Property"))
            end foreach
        end foreach,
        foreach groupproperty_def(GPDEF, _) do
            foreach Def3 = list::getMember_nd([string::toLowerCase(GPDEF), GPDEF]) do
                GPFromStr = string::concat("tableGroupProperty(\"", Def3, "\")"),
                NewLines:value := string::replaceAll(NewLines:value, GPFromStr, string::concat(GPDEF, "Property"))
            end foreach
        end foreach,
        foreach fieldproperty_def(FPDEF, _) do
            foreach Def2 = list::getMember_nd([string::toLowerCase(FPDEF), FPDEF]) do
                FPFromStr = string::concat("fieldProperty(\"", Def2, "\")"),
                NewLines:value := string::replaceAll(NewLines:value, FPFromStr, string::concat(FPDEF, "Property"))
            end foreach
        end foreach,
        foreach perspective_def(PDEF, _) do
            PPFromStr = string::concat("perspective(\"", PDEF, "\""),
            PPToStr = string::concat("perspective(", PDEF, "Perspective"),
            NewLines:value := string::replaceAll(NewLines:value, PPFromStr, PPToStr)
        end foreach,
        foreach fieldconstraint_def(Fieldconstraint, _) do
            FCFromStr = string::concat("constraint(\"", Fieldconstraint, "\""),
            FCToStr = string::concat("constraint(", Fieldconstraint, "Constraint"),
            NewLines:value := string::replaceAll(NewLines:value, FCFromStr, FCToStr)
        end foreach.

class predicates
    stringRemoveTrailingLineSpace:(string) -> string.
clauses
        stringRemoveTrailingLineSpace(Str) = NewStr :-
            NewStr = string::concatWithDelimiter([string::trimRear(L) || L = list::getMember_nd(string::split_delimiter(Str,"\n"))], "\n").
class facts
    tableDefTree : redBlackTree::tree{string, table_defRec} := redBlackTree::emptyUnique().

domains
    tableNumberDomain = tableNumber(integer TableNumber, string TableVersion).
    lockdef{T1} = lockdef_(T1).
    slicedef  = slicedef_(string* FULLSlice, perspectiveSlice*, string** WebSLiceList).
    timeDimension{T1} = timeDimension_(T1).
    relevance{T1} = relevance_(T1).
    erase{T1} = erase_(T1).
    snapshot{T1} = snapshot_(T1).
    tablereference{T1} = tablereference_(T1).
    nuiIndex = nuiIndex(string IndexName, string* FieldNameList);
        uniqIndex(string IndexName, string* FieldNameList).
    internalIndex = internalIndex(string Name, boolean Primary_index, dbtools::indexFieldDefStaff*).
    indexInfo = indexInfo(string* InternalKeyList,  string* PrimaryDatabaseKeyFieldList,  nuiIndex*, internalIndex*).
    table_defRec = table_defRec(table, tableNumberDomain, string ObjectName, string Group, scope*, indexInfo, slicedef, lockdef{string* Lock}, timeDimension{timeDimension}, relevance{relevance},snapshot{snapshot},  erase{eraseModule}, tablereference{tablereference*}, commonProperty_List ObjectPropertyList, shortLabel_Label_DefaultFields{string* ShortLabel, string* Label, string* DefaultFields}, comment, fieldDef_List, fieldDef_List VirtualFielddefList).

constants
    core_list_domains : string* = ["string*", "integer_list", "real_list", "boolean_list"].
clauses
    parse_epdblist_dt(FL, ProFile) :-
        l_make_writable("parse.log"),
        logStream := outputStream_file::createUtf8_bom("parse.log"),
        try
            retractFactDb(parse_database),
            retractFactDb(util_db),
            if parseFileList_dt(FL) then
            else
                last_parse_succes_fact(LastSucces),
                logStream:write(LastSucces ,"\n"),
                fail
            end if,
            if some(tuple(Foreignkey, CurrentTable,CurrentFieldname, Tablename, FieldName)) =  validateRestReferences() then
                file5x::write("validateError: reference ",  CurrentTable, ".", CurrentFieldname, " ", Foreignkey," ", Tablename,".",  FieldName, "\n"),
                fail
            end if,
            % evaluate domains
            ExternalDomainList = [tuple(DomainName, QualifiedDomainName) || domain_def(DomainName, _,_, external(QualifiedDomainName,_), _,_)],
            ProblemExternalDomainList  = list::decompose(ExternalDomainList, {(tuple(_, ExternalDomain)) = ExternalDomain}),
            if tuple(ExternalDomain0, InternalDomainList0) in ProblemExternalDomainList and list::length(InternalDomainList0) <> 1 and not(ExternalDomain0 in core_list_domains) then
                    foreach tuple(ExternalDomain, InternalDomainList) in ProblemExternalDomainList and list::length(InternalDomainList) <> 1 and not(ExternalDomain in core_list_domains) do
                    file5x::write("external domains ", ExternalDomain, " is used in several staff domains : ", InternalDomainList, "\n")
                end foreach,
                fail
            end if,
            if save_database_dt(ProFile) then
            else
                logStream:write("error when saving parsed database\n"),
                fail
            end if,
            !,
            epdb_check(),
            TxtList = [Txt || generic_interface_txt(Txt)],
            delimlist(TxtList, "\n", TxtListStr),
            file5x::write(TxtListStr)
        finally
            logStream:close()
        end try.

class predicates
    parseFileList_dt : (string* FIles) determ.
clauses
    parseFileList_dt(L) :-
        try
            logStream:write("Files: ", L, "\n"),
        parseFileList_inner_dt(L)
        catch Tr do
            last_parse_succes_fact(Succes),
            file5x::write("\n", Succes, "\n"),
            exception::continue_user(Tr,  "parse failed")
        end try.

class predicates
    parseFileList_inner_dt : (string* Files) determ.

clauses
    parseFileList_inner_dt([H|Tl]) :-
        parseFile_dt(H),
        !,
        parseFileList_inner_dt(Tl).
    parseFileList_inner_dt([]).

class predicates
    parseFile_dt : (string File) determ.

clauses
    parseFile_dt(InputFile) :-
        try
            Str = file::readString(InputFile, _)
        catch _ do
            file5x::write("\nError reading from file ",InputFile,"\n"),
            fail
        end try,
        Len = string::length(Str),
        logStream:write("Reading ",Inputfile,": ", Len, " tegn\n"),
        tokenlist_fast(Str,TL),
        logStream:write("Parsing ",Inputfile,"\n"),
        substitute_decls(Tl, Tl1),
        logStream:write("Constants substituted : new length ", string::length(string::concatWithDelimiter(Tl, " ")), "\n"),
        parseFile_inner_dt(Tl1),
        !.
  parseFile_dt(InputFile) :-
    last_parse_succes_fact(LastSuccess),
    file5x::write("\nParsing was unsuccessfull; The file ",InputFile," contains syntax errors\n\n\nLastSuccess: ", LastSuccess),file5x::nl,
    fail.

class predicates
    parseFile_inner_dt : (string* TokenList) determ.
clauses
    parseFile_inner_dt([]) :-
        !.
    parseFile_inner_dt(L) :-
        logStream:write(">>", list::take(8, L),"\n"),
        fail.
  parseFile_inner_dt(Tl) :-
    TL1 = parse_version_dt(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_decls(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_propertydefs(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_tablegroupdefs(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_fieldConstraintdefs(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_perspectives(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_fieldfunctions(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_table(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_systemtable(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_object(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_interface(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_constraint(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_index(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_enum_dt(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_enumtable_dt(Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt([UseTurtleAsStar | TL]) :-
        string::equalIgnoreCase(UseTurtleAsStar, "UseTurtleAsStar"),
        !,
        useStar1 := "¤1",
        useStar2 := "¤2",
    parseFile_inner_dt(TL).
  parseFile_inner_dt([Command | TL]) :-
        string::equalIgnoreCase(Command, "useOldFieldnameMap"),
        !,
        if fieldnamemap_db(_)  then
            exception::raise_error("useOldFieldnameMap and fieldnamemap cannot be used together")
        end if,
        useOldFieldnameMap := true,
        parseFile_inner_dt(TL).
  parseFile_inner_dt([Command | TL]) :-
        string::equalIgnoreCase(Command, "generateSqlForeignConstraints"),
        !,
        generateSqlForeignConstraints := true,
        parseFile_inner_dt(TL).
  parseFile_inner_dt([Command | TL]) :-
        string::equalIgnoreCase(Command, "noSortSystemtableDef"),
        !,
        noSortSystemtableDef := true,
        parseFile_inner_dt(TL).
  parseFile_inner_dt([Command | TL]) :-
        string::equalIgnoreCase(Command, "useNULLforNULL"),
        !,
        useNULLforNULL := true,
        parseFile_inner_dt(TL).
  parseFile_inner_dt(Tl) :-
    parse_domain_dt(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
 parseFile_inner_dt(Tl) :-
    parse_dbtype (Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_procedure (Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    Tl1 = parse_trigger (Tl),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_initialize(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    parse_sequence(Tl,Tl1),
    !,
    parseFile_inner_dt(Tl1).
  parseFile_inner_dt(Tl) :-
    !,
    file5x::write("Syntax error found near\n"),
    write_tokenlist(list::take(40,Tl)),
    file5x::write("\nrest ", list::length(Tl)-40, " elements\n"),
    fail.

class predicates
    epdb_check : ().

clauses
    epdb_check() :-
        ErrorList = [E || E = datamodelFindError_nd()],
        not(ErrorList=[]),
        !,
        file5x::write("Semantic errors found by database checker!\n", string::concatWithDelimiter(ErrorList, "\n"), "\n").
    epdb_check() :-
        file5x::write("No errors found in database check!\n").

class predicates
    datamodelFindError_nd : () -> string nondeterm.
clauses
    % Use of non defn. table
    datamodelFindError_nd() = string::write("Semantic error found: Index ",Index," is defined on a non defined table ",Table,".") :-
        index_def(Table,Index,_,_),
            not(_ =tablename_dt(Table)).
    datamodelFindError_nd() = string::write(Tablename, " error in EraseModule ", Error) :-
        table_def(Tablename, _, _, _, _, validity_relevance_tablereference(_,_,_,E,_), _,_,_,_, _,_),
            if E = eraseErrorInEpDef(Text) then
                Error = string::write("erasemodule is missing for ", Tablename, ":", Text)
            else
                fail
            end if.
    datamodelFindError_nd() = string::write("Semantic error found: Table ",Table," has no primary index.\n"):-
        Table= tablename_nd(),
            not(index_def(Table,_,true,_)).
    datamodelFindError_nd() = string::write("Semantic error found: Index ",Index1," and index ",Index2," on ",Table," are both primary.\n"):-
        index_def(Table,Index1,true,_),
            index_def(Table,Index2,true,_),
            Index1 <> Index2.
    datamodelFindError_nd() = string::write("Semantic error found: Index ",Index," on ",Table,", Field ",IndexFieldName,", may contain null\n") :-
        index_def(Table,Index,_, IFDL),
            FDL = fielddef_dt(Table, _),
            indexfield(_, IndexFieldName,_,_) = list::getMember_nd(IFDL),
                FD = list::getMember_nd(FDL),
                string::equalIgnoreCase(getFieldName(FD), IndexFieldName),
                FD = dbtools::field(_,_, _,_,_,_,OptMandatory,_,_,_,_,_,_),
                OptMandatory = dbtools::null.
    datamodelFindError_nd() = string::write("Semantic error found: foreign key ",ConstrName,"\n  fields ",FN,":",FT," (",Table,") and ",ForFN,":",ForFT," (",ForTable,") have different types\n") :-
        % Typecheck foreign keys
        constraint_def(foreign_key(ConstrName,Table,FL,ForTable,ForFL)),
            % ManglerNoget_constraint_def=0,
            FDL = fielddef_dt(Table, _),
            ForFDL = fielddef_dt(ForTable, _),
                list::memberindex_nd(F,FI_0,FL),
                FI = FI_0 + 1,
                FD = getNthField(FDL, F),
                FN = getFieldName(FD),
                FT = getValueType(FD),
            ForF = list::nth(FI-1, ForFL),
            ForFD = getNthField(ForFDL,ForF),
                ForFN = getFieldName(ForFD),
                ForFT = getValueType(ForFD),
            not(FT=ForFT).
    % Find index field which is null
    datamodelFindError_nd() = Message :-
        evaluate_objectList(Table, Name1, ListObjectName),
        if object_def(VirtualX,_,_,_,_,_,_,_,_,_), string::equalIgnoreCase(VirtualX, ListObjectName) then
            fail % OK
        elseif table_def(_,_,ObjectX,_,_,_,_,_,_,_,_,_), string::equalIgnoreCase(ObjectX, ListObjectName) then
             fail % OK
        else
            Message = string::write("table ", Table, ".", Name1, " is referring to list of ", ListObjectName, "!\n, but ", ListObjectName," doest not exists")
        end if.

class facts
    evaluate_objectList:(string Table, string Name1, string ListObjectName).

class facts - local_declarations
    decl_db : (string,string*).

class predicates
  decl : (string,string* ) determ (i,o).

clauses
  decl(Con,L) :-
    decl_db(Con,L),
    !.

class predicates
  substitute_decl : (string,string*,string* , string* [out]) determ.
  find_vall : (string* ,string* ,string* ) determ(i,o,o).
  getNthField: (fieldDef* FDL, field Field) -> fieldDef.

clauses
    getNthField(FDL,  Field) = list::nth(convert(positive, Field -1), FDL).

clauses
parse_decls(["define",Con,"="|L], L2) :- !,
  find_vall(L, ValL,L1),
  substitute_decl(Con,ValL,L1, L2),
  assertz(decl_db(Con,ValL)).

  find_vall(["finish","define"|L], [],L) :-
    !.
  find_vall([H|L], [H|Vall],L1) :-
    find_vall(L, Vall,L1).

  substitute_decl(Con,Vall,[Con|L], R) :-
    !,
    substitute_decl(Con,Vall,L, L1),
    catenate(Vall,L1, R).
  substitute_decl(Con,Vall,[E|L], [E|L1]) :-
    !,
    substitute_decl(Con,Vall,L, L1).
  substitute_decl(_,_,[], []).

  class predicates
    l_substitute_decls : (string*, string*, string*)
    procedure (i,i,o).

  clauses
  substitute_decls(L1, L3) :-
    l_substitute_decls(L1, [], L2),
    L3 = list::reverse(L2).

    l_substitute_decls([Con|L], L1, L3) :-
      string5x::frontchar(Con,'"', Con1),
      Len = string::length(Con1),
      Len1 = Len-1,
      string5x::frontstr(Len1, Con1, Con2, _),
      decl(Con2,ValL),
      !,
      catenate(ValL, L1, L2),
      l_substitute_decls(L, L2, L3).
    l_substitute_decls([Con|L],L1, L3) :-
      decl(Con,ValL),
      ValRev = list::reverse(ValL),
      !,
      catenate(ValRev, L1,  L2),
      l_substitute_decls(L, L2, L3).
    l_substitute_decls([Token|L], L1, L2) :-
      !,
      l_substitute_decls(L, [Token|L1], L2).
    l_substitute_decls([],L, L).

class predicates
    tryToScopeTerm:(string Scope) -> scope determ.
clauses
    tryToScopeTerm(String) = Scope :-
        Scope = tryToTerm(String),
        !.
    tryToScopeTerm(String) = tryToTerm(string::concat(String, "Scope")).


clauses
% Version -------------------------------------------------------
    parse_version_dt(["database","version" | L]) = LOut :-
        !,
        L = [ScopeStr | L1],
        if Scope = tryToScopeTerm(ScopeStr) then
        else
            file5x::write("Database version: ", ScopeStr, " scope is missing \n", list::take(8,L), "\n"),
            fail
        end if,
        if [Version, "old", OldVersion | L2] = L1 then
        else
             [Version | L2] = L1 ,
             OldVersion = ""
        end if,
        LOut = parse_comments(L2, "", Comments),
        delimlist(Comments," ", CommentStr),
        logStream:write("Parsing version ",Version,"\nold:", OldVersion, "\n", CommentStr,"\n"),
        strVal(Version, Vers),
        strVal(OldVersion, OldVers),
        assert(version_def(Scope, Vers, CommentStr)),
        assert(old_version_def(Scope, OldVers)),
        assert(version_comment_def(Scope, Vers, CommentStr)).
    parse_version_dt(["deletesetting", "finish", "deletesetting"|L]) = L :-
        !.
    parse_version_dt(["deletesetting", SettingStr | L]) = L1 :-
        !,
        assert(deletesetting_db(strVal(SettingStr))),
        L1 = parse_version_dt(["deletesetting" | L]).
    parse_version_dt(["addsetting", "finish", "addsetting"|L]) = L :-
        !.
    parse_version_dt(["addsetting", SettingStr, ValueStr, CommentStr | L]) = L1 :-
        !,
        assert(addsetting_db(strVal(SettingStr), strVal(ValueStr), strVal(CommentStr))),
        L1 = parse_version_dt(["addsetting" | L]).
    parse_version_dt(["updatedefault", "finish", "updatedefault"|L]) = L :-
        !.
    parse_version_dt(["updatedefault", Update | L]) = L1 :-
        string::splitStringBySeparators(strVal(Update), ".", TableName, _, FieldName),
        !,
        assert(updateDefault_db(TableName, FieldName)),
        L1 = parse_version_dt(["updatedefault" | L]).
    parse_version_dt(["fieldnamemap", "finish", "fieldnamemap"|L]) = L :-
        !.
    parse_version_dt(["fieldnamemap", FieldName | L]) = L1 :-
        !,
        assert(fieldnamemap_db(FieldName)),
        if useOldFieldnameMap = true then
            exception::raise_error("useOldFieldnameMap and fieldnamemap cannot be used together")
        end if,
        L1 = parse_version_dt(["fieldnamemap" | L]).
    parse_version_dt(["settings", "finish", "settings"|L]) = L :-
        !.
    parse_version_dt(["settings", Setting| L]) = L1 :-
        !,
        if string::equalIgnoreCase(Setting, "dataModelComment") then
            dataModelComment := false
        elseif string::equalIgnoreCase(Setting, "tableComment") then
            tableComment := false
        elseif string::equalIgnoreCase(Setting, "columnComment") then
            columnComment := false
        else
            file5x::write("\n\nunknown setting ", Setting, ". Allowed settings :  ",  ["dataModelComment",  "tableComment", "columnComment"])
        end if,
        L1 = parse_version_dt(["settings" | L]).
    parse_version_dt(["varchartype", "finish", "varchartype"|L]) = L :-
        !.
    parse_version_dt(["varchartype", DbFormatStr, Varchar | L]) = L1 :-
        DbFormat = tryToTerm(database_output_format,  DbFormatStr),
        !,
        assert(varchar_db(DbFormat, Varchar)),
        L1 = parse_version_dt(["varchartype" | L]).
    parse_version_dt(["integertype", "finish", "integertype"|L]) = L :-
        !.
    parse_version_dt(["integertype", DbFormatStr, Integer | L]) = L1 :-
        DbFormat = tryToTerm(database_output_format,  DbFormatStr),
        !,
        assert(integer_db(DbFormat, Integer)),
        L1 = parse_version_dt(["integertype" | L]).
    parse_version_dt(["sysversion", "finish", "sysversion"|L]) = L :-
        !.
    parse_version_dt(["sysversion", SysversionTable | L]) = L1 :-
        !,
        assert(sysversion_table_name_fact(SysversionTable)),
        L1 = parse_version_dt(["sysversion" | L]).
    parse_version_dt(["changed", "finish", "changed"|L]) = L :-
        !.
    parse_version_dt(["changed", Changed_TableField|L1]) = L2 :-
        !,
        expr_table_fieldname(Changed_TableField, Table, Fieldname),
        assert(changed_table_field(Table, Fieldname, dbchanged, "")),
        L2 = parse_version_dt(["changed" |L1]).
    parse_version_dt(["changed"|L]) = _ :-
        file5x::write("Syntax error in changed table/field version ",L,"\n"),
        fail.
    parse_version_dt([NewOrRename, "finish", NewOrRename|L]) = L :-
        list::isMember(NewOrRename, ["new","rename"]),
        !.
    parse_version_dt([NewOrRename, New_TableField|L1]) = L2 :-
        list::isMember(NewOrRename, ["new","rename"]),
        strVal(New_TableField,New_TableField0),
        string5x::searchchar(New_TableField0, '=', Pos),
        string5x::frontstr(Pos, New_TableField0, _, InitialOrOldNameStr),
        Pos1 = Pos -1,
        string5x::frontstr(Pos1, New_TableField0, New_TableField1, _),
        expr_table_fieldname(New_TableField1, Table, Fieldname),
        !,
        if NewOrRename = "new" then
            NewOrRenameOP = dbnew
        else
            NewOrRenameOP = dbrenamed
        end if,
        assert(changed_table_field(Table, Fieldname, NewOrRenameOP, InitialOrOldNameStr)),
        L2 = parse_version_dt([NewOrRename |L1]).
    parse_version_dt(["new", New_TableField|L1]) = L2 :-
        !,
        expr_table_fieldname(New_TableField, Table, Fieldname),
        assert(changed_table_field(Table, Fieldname, dbnew, "")),
        L2 = parse_version_dt(["new" |L1]).
    parse_version_dt([NewOrRename|L]) = _ :-
        list::isMember(NewOrRename, ["new","rename"]),
        file5x::write("Syntax error in new or rename  table/field version ", list::take(20, L),"\n"),
        fail.

    parse_version_dt(["deleted", "finish", "deleted"|L]) = L :-
        !.
    parse_version_dt(["deleted", Deleted_TableField|L1]) = L2 :-
        !,
        expr_table_fieldname(Deleted_TableField, Table, Fieldname),
        if Table = "procedure" then
            deletedProcedures :=[Fieldname | deletedProcedures]
        elseif Table = "function" then
            deletedFunctions:=[Fieldname | deletedFunctions]
        else
            assert(changed_table_field(Table, Fieldname, dbdeleted, ""))
        end if,
        L2 = parse_version_dt(["deleted" |L1]).
    parse_version_dt(["deleted"|L]) = _:-
        file5x::write("Syntax error in new table/field version ",L,"\n"),
        fail.

% Constaints -------------------------------------------------------
parse_constraint(["constraint","on","table",Table|L1],L3) :-
        logStream:write("Parsing constraint on table ",Table,"\n"),
        Table1 = tablename_dt(strVal(Table)),
        FDL = getFielddef(Table1),
        parse_table_constraint(table, L1,L2,Table1,FDL),
        L2 = ["finish","constraint"|L3],!.
parse_constraint(["constraint",A,B,C,D|_],_) :-
        file5x::write("Syntax error in constraint definition ",A,",",B,",",C,",",D,"\n"),
        fail.
% Table ------------------------------------------------------------
class predicates
  numericType_SizeLength : (valuetype, integer) determ (i,o).

clauses
last_parse_succes_fact("").


class predicates
  assert_simple_constraints : (table Table, fieldDef_list, integer CurrentIndex /* default 0 */) -> fieldDef_list.
  add_simple_constraint : (table Table, fieldName FieldName, field Field, table ForeignTable, fieldName ForeignFieldname, boolean WasFollows, boolean IsFollows) -> boolean.

clauses
  add_simple_constraint(Table, Fieldname, Field, ForeignTable, ForeignFieldname, true, true) = Result :- % find the real foreign table - this may be a chain
      ForeignFieldDefList = fielddef_dt(ForeignTable, _),
      tryGetFieldByName(ForeignFieldname, ForeignFieldDefList, ForeignField, _),
      ForeignFieldDef = getNthField(ForeignFieldDefList, ForeignField),
      foreignkey(_, ForeignTable2, ForeignFieldname2) = getReference(ForeignFieldDef),
      ForeignFieldname = getFieldName(ForeignFieldDef), % found
      !,
      Result = add_simple_constraint(Table, Fieldname, Field, ForeignTable2, ForeignFieldname2, true, false).
  add_simple_constraint(Table, Fieldname, Field, ForeignTable, ForeignFieldname, true, true) = Result :- % find the real foreign table - this may be a chain
      ForeignFieldDefList = fielddef_dt(ForeignTable, _),
      tryGetFieldByName(ForeignFieldname, ForeignFieldDefList, ForeignField,_),
      ForeignFieldDef = getNthField(ForeignFieldDefList, ForeignField),
      follows(ForeignTable2) = getReference(ForeignFieldDef),
      ForeignFieldname = getFieldName(ForeignFieldDef), % found
      !,
      Result = add_simple_constraint(Table, Fieldname, Field, ForeignTable2, ForeignFieldname, true, true).
  add_simple_constraint(_,_,_,_,_, true, true) = true :- % follows table not found
      !. % follows doesnt refer to any foreign key
/*
  add_simple_constraint(Table, Fieldname, Field, ForeignTable, ForeignFieldname, WasFollows, _) = false :- % this can not happen
      ForeignFieldDefList = fielddef_dt(ForeignTable, _),
      tryGetFieldByName(ForeignFieldname, ForeignFieldDefList,ForeignField, _),
      constraint_def(foreign_key(_,Table,[Field],ForeignTable,[ForeignField])),
      !,
      if WasFollows = true then
        ReferenceMeans = "Follows"
      else
        ReferenceMeans = "ForeignKey"
      end if,
      Error = string::format("\nError: foreign key from %s.%s is defined at fieldconstraint: %s and as table constraint to %s.%s !\n\n", Table, FieldName, ReferenceMeans, ForeignTable, ForeignFieldname),
      file5x::write(Error).
*/
  add_simple_constraint(Table, _, Field, ForeignTable, ForeignFieldname, _, _) = true :-
      ForeignFieldDefList = fielddef_dt(ForeignTable, _),
      tryGetFieldByName(ForeignFieldname, ForeignFieldDefList,ForeignField, _),
      !,
      ConstraintName0 = string::format("fk_%s_%s", Table, ForeignTable),
      if constraint_def(foreign_key(ConstraintName0,_,_,_,_)), ! then
            ConstraintName = string::format("(%s_%d", ConstraintName0, Field)
      else
            ConstraintName = ConstraintName0
      end if,
      if constraint_def(foreign_key(_,Table,[Field],ForeignTable,[ForeignField])), ! then
      else
        assert(constraint_def(foreign_key(ConstraintName,Table,[Field],ForeignTable,[ForeignField])))
    end if.
/*
  add_simple_constraint(Table, Fieldname, _, ForeignTable, ForeignFieldname, WasFollows, _) = false :-
      if WasFollows = true then
        ReferenceMeans = "Follows"
      else
        ReferenceMeans = "ForeignKey"
      end if,
      Error = string::format("\nError: reference error : foreign key from %s.%s is defined as a fieldconstraint: %s and as table constraint to %s.%s !\n\n", Table, FieldName, ReferenceMeans, ForeignTable, ForeignFieldname),
      file5x::write(Error).
*/
    add_simple_constraint(_,_,_,_,_,_,_) = true.

clauses

  assert_simple_constraints(Table, FieldDef_list, 0) = _ :-
        member_nd(FieldDef, FieldDef_list),
            foreignkey(ForeignKeyPropertyList, ForeignTable, ForeignFieldname) = getReference(FieldDef),
            FieldName = getFieldName(FieldDef),
            tryGetFieldByName(FieldName, FieldDef_list, Field, _),
            ForeignFieldDefList = fielddef_dt(ForeignTable, _),
            tryGetFieldByName(ForeignFieldname, ForeignFieldDefList, ForeignField, _),
            ConstraintName0 = string::format("fk_%s_%s", Table, ForeignTable),
            if (constraint_def(foreign_key(ConstraintName0,_,_,_,_)) or constraint_def(foreign_intv(_, ConstraintName0 ,_,_,_,_))),! then
                    ConstraintName = string::format("(%s_%s", ConstraintName0, FieldName)
            else
                    ConstraintName = ConstraintName0
            end if,
            if nullable in ForeignKeyPropertyList then
                if constraint_def(foreign_intv(relation101, _ ,Table,[fieldeq(Field)],ForeignTable,[fieldeq(ForeignField)])), ! then
                else
                    assert(constraint_def(foreign_intv(relation101, ConstraintName ,Table,[fieldeq(Field)],ForeignTable,[fieldeq(ForeignField)])))
                end if
            else
                if constraint_def(foreign_key(_,Table,[Field],ForeignTable,[ForeignField])), ! then
                else
                    assert(constraint_def(foreign_key(ConstraintName, Table,[Field],ForeignTable,[ForeignField])))
                end if
            end if,
            OK = add_simple_constraint(Table, Fieldname, Field, ForeignTable, ForeignFieldname, false, false),
            OK = false, % stop parsing
            !,
            exception::raise_error("error in field constraint for ", Table, ".", FieldName).
  assert_simple_constraints(Table, FieldDef_list, 0) = _ :-
        member_nd(FieldDef, FieldDef_list),
            father(FatherKey) = getReference(FieldDef),
            not(FatherKey=""),
            FieldName = getFieldName(FieldDef),
            tryGetFieldByName(FieldName, FieldDef_list, Field, _),
            tryGetFieldByName(FatherKey, FieldDef_list, FatherField, _),
            ConstraintName = string::format("ff_%s_%s_father", Table, FieldName),
            if constraint_def(foreign_intv(relation101, _ ,Table,[fieldeq(Field)],Table,[fieldeq(FatherField)])), ! then
            else
                assert(constraint_def(foreign_intv(relation101,ConstraintName,Table,[fieldeq(Field)],Table,[fieldeq(FatherField)])))
            end if,
            fail.
  assert_simple_constraints(Table, FieldDef_list, 0) = _ :-
        member_nd(FieldDef, FieldDef_list),
            follows(ForeignTable) = getReference(FieldDef),
            FieldName = getFieldName(FieldDef),
            tryGetFieldByName(FieldName, FieldDef_list, Field, _),
            OK = add_simple_constraint(Table, Fieldname, Field, ForeignTable, Fieldname, true, true),
            OK = false, % stop parsing
            !,
            exception::raise_error("error in field constraint for ", Table, ".", FieldName).
  assert_simple_constraints(_, [], _ ) = [] :-
        !.
  assert_simple_constraints(Table, [FieldDef | Rest], CurrentIndex) = [NewFieldDef | NewRest] :-
    FieldDef = dbtools::field(FieldName, SerializeName, ValueType, Index_field_length, MetaValueType, IK, Mandatory, Show, Default, dbtools::none/*noForeign*/, GenerateAsObject, Prop, OFC),
    CurrentIndex1 = CurrentIndex + 1,
    constraint_def(foreign_key(_,Table,[CurrentIndex1],ForeignTable,[ForeignField])),
      ForeignFieldDefList = fielddef_dt(ForeignTable, _),
    ForeignFieldDef = getNthField(ForeignFieldDefList, ForeignField),
    ForeignFieldname = getFieldName(ForeignFieldDef),
    !,
    NewFieldDef = dbtools::field(FieldName, SerializeName, ValueType, Index_field_length, MetaValueType, IK, Mandatory, Show, Default, foreignkey([], ForeignTable, ForeignFieldname), GenerateAsObject,  Prop,OFC),
    NewRest = assert_simple_constraints(Table, Rest, CurrentIndex1).

  assert_simple_constraints(Table, [FieldDef | Rest], CurrentIndex) = [FieldDef | NewRest] :-
    CurrentIndex1 = CurrentIndex + 1,
    NewRest = assert_simple_constraints(Table, Rest, CurrentIndex1).


clauses
    parse_propertydefs(["properties" , Block, "finish", "properties" | T], T) :-
        list::isMember(Block, ["object","group","field"]),
        !.
    parse_propertydefs(["properties", "object", Property | T1], T) :-
        !,
        T2 = parse_object_comments(T1, "", CommentList),
        if Comment = list::tryGetNth(0, CommentList) then
        else
            Comment = "missing"
        end if,
        assert(objectproperty_def(strVal(Property), Comment)),
        parse_propertydefs(["properties", "object"  | T2], T).
    parse_propertydefs(["properties", "group", Property | T1], T) :-
        !,
        T2 = parse_object_comments(T1, "", CommentList),
        if Comment = list::tryGetNth(0, CommentList) then
        else
            Comment = "missing"
        end if,
        assert(groupproperty_def(strVal(Property), Comment)),
        parse_propertydefs(["properties", "group"  | T2], T).
    parse_propertydefs(["properties", "field", Property | T1], T) :-
        !,
        T2 = parse_object_comments(T1, "", CommentList),
        if Comment = list::tryGetNth(0, CommentList) then
        else
            Comment = "missing"
        end if,
        assert(fieldproperty_def(strVal(Property), Comment)),
        parse_propertydefs(["properties", "field"  | T2], T).
    parse_propertydefs(["properties" | _] ,  _) :-
        file5x::write("error in properties\n"),
        !,
        fail.

clauses
    parse_fieldConstraintdefs(["fieldconstraints" , "finish", "fieldconstraints" | T], T) :-
        !.
    parse_fieldConstraintdefs(["fieldconstraints" , Fieldconstraints, Description | T1], T) :-
        !,
        assert(fieldconstraint_def(strVal(Fieldconstraints), strVal(Description))),
        parse_fieldConstraintdefs(["fieldconstraints" | T1], T).
    parse_fieldConstraintdefs        (["fieldconstraints" | _] ,  _) :-
        file5x::write("error in fieldconstraints\n"),
        !,
        fail.

clauses
    parse_tablegroupdefs(["tablegroups" , "finish", "tablegroups" | T], T) :-
        !.
    parse_tablegroupdefs(["tablegroups" , Group, Description | T1], T) :-
        !,
        parse_properties(tableGroup, T1, T2, Properties),
        assert(group_def(strVal(Group), strVal(Description), Properties)),
        parse_tablegroupdefs(["tablegroups" | T2], T).
    parse_tablegroupdefs        (["tablegroups" | _] ,  _) :-
        file5x::write("error in tablegroups\n"),
        !,
        fail.

clauses
    parse_perspectives(["perspectives" , "finish", "perspectives" | T]) = T :-
        !.
    parse_perspectives(["perspectives" , Perspective, Description | T1]) = parse_perspectives(["perspectives" | T1]) :-
        !,
        assert(perspective_def(strVal(Perspective), strVal(Description))).
    parse_perspectives        (["perspectives" | _] ) =  _ :-
        file5x::write("error in perspectives\n"),
        !,
        fail.

class predicates
    expectToken_dt: (string* List, string AssumedToken, ... ) -> string* Rest determ.

clauses
    expectToken_dt([AssumedToken | Rest], AssumedToken, ...) = Rest :-
        !.
    expectToken_dt(_,_, ...) = _ :-
        file5x::write(string::write(...), "\n"),
        fail.
clauses
    parse_fieldfunctions(["fieldfunctions" , "finish", "fieldfunctions" | T], T) :-
        !.
    parse_fieldfunctions(["fieldfunctions" , Function, Description | T1], T) :-
        !,
        assert(fieldfunction_def(strVal(Function), strVal(Description))),
         parse_fieldfunctions(["fieldfunctions" | T1], T).
    parse_fieldfunctions        (["fieldfunctions" | _] ,  _) :-
        file5x::write("error in fieldfunctions\n"),
        !,
        fail.

class predicates
    parse_scope_dt:(string* List, scope* [out]) -> string* RestList determ.
clauses
    parse_scope_dt([":" | L], []) = L :-
        !.
    parse_scope_dt([H | L], [Scope| NewScopeList]) = NewL :-
        Scope = tryToScopeTerm(H),
        !,
        NewL = parse_scope_dt(L, NewScopeList).
    parse_scope_dt(L, _)  = _ :-
            file5x::write("Scope is missing ", list::take(8, L),"\n"),
            fail.
class predicates
    validateUpdated:(string Table, string YYYYMMDD).
clauses
    validateUpdated(_, YYYYMMDDStr) :-
        string::equalIgnoreCase(strVal(YYYYMMDDStr), "yyyymmdd"),
        !.
    validateUpdated(_, YYYYMMDDStr) :-
        YYYYMMDD = tryToTerm(integer, YYYYMMDDStr),
            time::isValidDate(YYYYMMDD div 10000,  (YYYYMMDD mod 10000) div 100, YYYYMMDD mod 100),
        !.
    validateUpdated(Table, YYYYMMDDStr) :-
        exception::raise_error(Table, ": '", YYYYMMDDStr, "'  is not date").

/*
<Table>    ::= table  <TableScope>* : <Tablename> <TableNumber> <ObjectName> <Comment>+  group <tablegroup> is <TableProperties> <Fields> <Constraints> <ExtendedInfo> finish table
*/
clauses
    parse_table(["table"| T0]) = TOut :-
        !,
        T1 = parse_scope_dt(T0, ScopeList),
        last_parse_succes(T1, " Table ScopeList parsed"),
        T1 == [Table0, TableNumberStr, TableVersionStr0, "responsible", Responsible, "updated", YYYYMMDD, TryObjOrGroup | T2],
        validateUpdated(Table0, strVal(YYYYMMDD)),
        if TableNumber = tryToTerm(integer, TableNumberStr) then
        else
            file5x::write("Tablenumber is missing for ", Table0, "\n"),
            fail
        end if,
        TableVersionStr = strVal(TableVersionStr0),
        string::frontToken(TableVersionStr, TableVersionFrontNumberStr,_),
        if not(_ = tryToTerm(integer, TableVersionFrontNumberStr)) then
            file5x::write("TableVersion is not a number or version ", Table0, ": ", TableVersionStr,"\n"),
            fail
        end if,
        Table = strVal(Table0),
        if (_ = isComment(TryObjOrGroup) or TryObjOrGroup = "group"), ! then
            T3 = [TryObjOrGroup|T2],
            ObjectName = ""
        else
            T3 = T2,
            ObjectName = strVal(TryObjOrGroup)
        end if,
        T4 = parse_object_comments(T3, "group", CommentList),
        assert(table_comment(Table, CommentList)),
        last_parse_succes(T2, " Table Comment ", Table, " parsed"),
        Len = string::length(Table),
        if Len > 27 then
            file5x::write(string::format("Tablename % is to long % characters, only 27 characters is allowed\n", Table, Len)),
            fail
        end if,
        if _ = tablename_dt(Table) then
            file5x::write("Illegal table definition, table ",Table," is already defined\n"),
            fail
        end if,
        [Group | T5] = expectToken_dt(T4, "group", "group declaration for table ",Table," is missing\n") ,
        T50 = expectToken_dt(T5, "is", "is is missing from group definitoon for table ", Table),
        GroupCorrectCase = verify_tablegroup_dt(Group, Table),
        parse_properties(objectType, T50, T6, ObjectPropertyList),
        logStream:write(" - parsing fields\n"),
        T7 = parse_folder(T6, _Folder),
        T71 = parse_Fielddefs_dt(table, T7, Table, FDL, VFDL),
        T8 = parse_PrologProperties(T71, Table, PrologPropertyList),
        temp_slice_def_List := [],
        temp_lock_def  := tuple("", []),
        temp_label := tuple("", []),
        temp_shortlabel := tuple("", []),
        temp_defaultfields := tuple("", []),
        T9 = parse_table_constraints(table, T8, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList),
        T10 = parse_table_extendedinfos_dt(T9, Table,FDL, VFDL),
        T11 = expectToken_dt(T10, "finish", "finish  table  ",Table," is missing\n") ,
        T12 = expectToken_dt(T11, "table", "table in finish  table  ",Table," is missing\n") ,
        !,
        NewFDL = assert_simple_constraints(Table, FDL,0),
        SliceDefList = varM{string*}::new([]),
        RealSliceDefListList = varM{perspectiveSlice*}::new([]),
        WebSliceDefListList = varM{string**}::new([]),
        foreach tuple(_, SliceType, SliceName, SL) in temp_slice_def_List do
            if SliceType = "full" then
                if SliceDefList:value = [] then
                    SliceDefList:value :=  SL
                else
                    exception::raise_error("only one full slice allowed: ", temp_slice_def_List)
                end if
            elseif SliceType = "perspective" then
                RealSliceDefListList:value := list::append(RealSliceDefListList:value, [perspective(SliceName, false, SL)])
            elseif SliceType = "primaryperspective" then
                RealSliceDefListList:value := list::append(RealSliceDefListList:value, [perspective(SliceName, true, SL)])
            else
                SliceType == "web",
                WebSliceDefListList:value := list::append(WebSliceDefListList:value, [SL])
            end if
        end foreach,
        if temp_lock_def = tuple(Table, LockDef) then
        else
            LockDef = []
        end if,
        if temp_label = tuple(Table, Label) then
        else
            Label = []
        end if,
        if temp_shortlabel = tuple(Table, ShortLabel) then
        else
            ShortLabel = []
        end if,
        if temp_defaultfields = tuple(Table, Defaultfields) then
        else
            Defaultfields = []
        end if,
        if perspective(SliceName, _,_) in RealSliceDefListList:value and not(verifyPrespective(SliceName)) then fail end if,
        NewNewFDL = newFDL(Table, NewFDL),
        NewNewNewFDL = assert_simple_constraints(Table, NewNewFDL, 0),
        if table_def(OtherTable, tuple(TableNumberOther,_,_), _,_,_,_,_,_,_,_,_,_), TableNumberOther = TableNumber, ! then
            file5x::write("Table number ", TableNumber, " used twice. First: ", OtherTable , " again: ", Table, " \n"),
            fail
        end if,


        assert(table_def(Table, tuple(TableNumber, TableVersionStr, strVal(Responsible)), strVal(ObjectName), GroupCorrectCase, ScopeList, validity_relevance_tablereference(Validity, Relevance, SnapShot, Erase, ReferenceList), lsrw(LockDef, SliceDefList:value, RealSliceDefListList:value, WebSliceDefListList:value), ObjectPropertyList, shortLabel_Label_DefaultFields(ShortLabel, Label, Defaultfields), PrologPropertyList, NewNewNewFDL, VFDL)),
        last_parse_succes(T12, "table ", Table, " parsed"),
        TOut = T12.
clauses
    % <Object>    ::= object  <ObjectName> <Comment>+  group <tablegroup> is<Fields> <LabelInfo> finish object
    parse_object(["object", ObjectName0, "responsible", Responsible, "updated", YYYYMMDD| T]) = TOut :-
        ObjectName = strVal(ObjectName0),
        validateUpdated(ObjectName, strVal(YYYYMMDD)),
        !,
        T1 = parse_object_comments(T, "group", CommentList),
        assert(table_comment(ObjectName, CommentList)),
        last_parse_succes(T1, "Object Comment ", ObjectName, " parsed"),
        if _ = tablename_dt(ObjectName) or table_def(_, _, ON,_,_,_,_,_,_,_,_,_) and string::equalIgnoreCase(ObjectName, ON) then
            file5x::write("Illegal object definition, object ",ObjectName," is already defined\n"),
            fail
        end if,
        [Group | T3] = expectToken_dt(T1, "group", "group declaration for object ",ObjectName," is missing\n") ,
        T4 = expectToken_dt(T3, "is", "is is missing from group definiton for object ", ObjectName),
        GroupCorrectCase = verify_tablegroup_dt(Group, ObjectName),
        logStream:write(" - parsing fields\n"),
        parse_properties(objectType, T4, T41, ObjectPropertyList),
        T42  = parse_folder(T41, _Folder),
        T43 = parse_Fielddefs_dt(objectNoTable, T42, ObjectName, FDL, VFDL),
        T5 = parse_PrologProperties(T43, ObjectName, PPL),
        temp_slice_def_List := [],
        temp_lock_def  := tuple("", []),
        temp_label := tuple("", []),
        temp_shortlabel := tuple("", []),
        T9 = parse_table_constraints(objectNoTable, T5, ObjectName, FDL, Validity, _, _,_,ReferenceList),
        T10 = parse_table_extendedinfos_dt(T9, ObjectName,FDL, VFDL),
        T11 = expectToken_dt(T10, "finish", "finish  object  ",ObjectName," is missing\n") ,
        T12 = expectToken_dt(T11, "object", "object in finish  object  ",ObjectName," is missing\n") ,
        !,
        if temp_label = tuple(ObjectName, Label) then
        else
            Label = []
        end if,
        if temp_shortlabel = tuple(ObjectName, ShortLabel) then
        else
            ShortLabel = []
        end if,
        if temp_defaultfields = tuple(ObjectName, Defaultfields) then
        else
            Defaultfields = []
        end if,
        %     object_def : (string ObjectName, string Group, reference*, pair{string* ShortLabel, string* Label}, fieldDef_List).
        assert(object_def(ObjectName, strVal(Responsible), GroupCorrectCase, ReferenceList, ObjectPropertyList, Validity, shortLabel_Label_DefaultFields(ShortLabel, Label, DefaultFields), PPL, FDL, VFDL)),
        last_parse_succes(T12, "object ", ObjectName, " parsed"),
        TOut = T12.
class predicates
    verifyPrespective: (string SliceName) determ.
clauses
    verifyPrespective(SliceName) :-
        perspective_def(SliceName, _),
        !.
    verifyPrespective(SliceName) :-
            file5x::write(SliceName, " is not a perspective\n"),
            fail.

clauses
  % <SystemTable>    ::= systemtable   <TableScope>* : <Tablename> <Comment>+ group <tablegroup> is <TableProperties> <Fields> <Constraints> finish systemtable
    parse_systemtable(["systemtable" | T0]) = TOut :-
        !,
        T1 = parse_scope_dt(T0, ScopeList),
        T1 == [Table0, TryObjOrGroup | T2],
        Table = strVal(Table0),
        if (_ = isComment(TryObjOrGroup) or TryObjOrGroup = "group"), ! then
            T3 = [TryObjOrGroup|T2]
        else
            T3 = T2
        end if,
        T4 = parse_object_comments(T3, "group", CommentList),
        assert(table_comment(Table, CommentList)),
        last_parse_succes(T4, "systemtable ", Table, " parsed"),
        [Group | T41] = expectToken_dt(T4, "group", "group is missing for systemtable ", Table),
        T42 = expectToken_dt(T41, "is", "is is missing from group definitoon for systemtable ", Table),
        GroupCorrectCase = verify_tablegroup_dt(Group, Table),
        parse_properties(objectType, T42, T5, ObjectPropertyList),
        logStream:write(" - parsing fields\n"),
        T6  = parse_folder(T5, _Folder),
        T7 = parse_Fielddefs_dt(systemTable, T6,Table,FDL, _),
        T8 = parse_table_constraints(systemTable, T7, Table,FDL, _,_,_,EM,_),
        T8 = ["finish","systemtable"|T9],
        !,
        NewFDL = newFDL(Table, FDL),
        assert(system_table_def(Table,GroupCorrectCase, ScopeList, EM, ObjectPropertyList, NewFDL)),
        TOut = T9,
        retractall(index_def( Table,  _, _, _)),
        retractall(constraint_def(foreign_key(_,Table,_,_,_))),
        retractall(constraint_def(foreign_intv(_,_,Table,_,_,_))).


class predicates
    newFDL:(string Table, fieldDef_list FDL) -> fieldDef_list.

clauses
    newFDL(_ , []) = [] :-
        !.
    newFDL(Table , FDL) = NewFDL :-
        NewFDL = [NewFD ||
                FD = list::getMember_nd(FDL),
                    if father("") = dbtools::getReference(FD) then
                        if index_def(convert(table, Table), _, true, [indexfield(_,IndexFieldName,_,_)]) , ! then
                            NewFD = dbtools::setReference(FD, father(IndexFieldName))
                        else
                            exception::raise_error(Table, ".", dbtools::getFieldName(FD), " has errors in parent")
                        end if
                    elseif follows(ForeignTable) = dbtools::getReference(FD) then
                            if table_def(ForeignTable,_, _,_,_,_,_,_,_, _,FFDL, _), FFD = list::getMember_nd(FFDL), getFieldName(FD) = getFieldName(FFD), ! then
                            NewFD = FD
                        else
                            exception::raise_error(Table, ".", dbtools::getFieldName(FD), " has errors in follows on fieldname -  fieldname is missing in the follows table: ", ForeignTable)
                        end if
                    else
                        NewFD = FD
                    end if
                ].


class predicates
    parse_ShowInUI:(string* Tokens, table,fieldName,valueType, showUI Default, showUI ShowInUI [out]) -> string* RestList.
    parse_Virtual:(string* Tokens, virtual IsVirtual [out]) -> string* RestList.


clauses
    parse_ShowInUI(["show" | L] ,_,_,_, _, inputShow) = L :-
        not(L = [":"|_]),
        !.
    parse_ShowInUI(["hide" | L] ,_,_,_, _, inputHide) = L :-
        not(L = [":"|_]),
        !.
    parse_ShowInUI(L,_,_,_,Default, Default) = L.

clauses
    parse_Virtual(["virtual" | L] , readwrite) = L :-
        not(L = [":"|_]),
        !.
    parse_Virtual(["virtualread" | L] , readonly) = L :-
        not(L = [":"|_]),
        !.
    parse_Virtual(L, dbtools::none) = L.

class predicates
    parse_FieldReference_dt:(string* Tokens, table,fieldName,valueType, field_default, boolean LookForEmbeddedKey, fieldreference Reference [out], field_default[out]) -> string* RestList determ.
clauses
    parse_FieldReference_dt(["father"|L2], _, _, _, Default, _,father(""), Default) = L2 :-
        !.
    parse_FieldReference_dt(["follows", Tablename|L2], _, _, _, Default, _, follows(TablenameOk), Default) = L2 :-
        TablenameOk = tablename_dt(Tablename),
        !.
    parse_FieldReference_dt(["follows", Tablename|_],Table,FieldName, FType, _, _,_,_) = _ :-
        file5x::write("\n\nfollows '", Tablename, "'doesn't exists as table:", Table, ".", Fieldname, " : ", FType, "\n\n"),
        !,
        fail.
    parse_FieldReference_dt([KeyTypeName|L1], CurrentTable,CurrentFieldname, ValueType, Default,  LookForEmbeddedKey, foreignkey(ForeignKeyPropertyList, TablenameOk, strVal(Fieldname)), DefaultOut) = L3 :-
        if KeyTypeName = "foreignkey" then
        elseif KeyTypeName = "embeddedkey" and LookForEmbeddedKey = true then
        else
            fail
        end if,
        L2 = parseForeignKeyPropertyList(L1, ForeignKeyPropertyList),
        L2 = [ Tablename, ".", Fieldname | L3],
        DefaultOut = if Default = dbtools::none  then
                if useNULLforNULL = true then
                    default(val::null_value)
                elseif ValueType = val::strings and nullable in ForeignKeyPropertyList then
                    default(val::str(useStar2))
                elseif ValueType = integers and nullable in ForeignKeyPropertyList then
                    default(val::int(-1))
                else
                    Default
                end if
            else
                Default
            end if,
        %file5x::write("\n\nLOG ", Foreignkey, Tablename, ".", Fieldname, ":" , tuple(ValueType, Default, DefaultOut),"\n\n"),
        last_parse_succes(L2, tuple(predicate_fullname(),Tablename, FieldName,ForeignKeyPropertyList)),
        if noValidate in ForeignKeyPropertyList then
            TablenameOk = Tablename
        elseif TablenameOk = tablename_dt(Tablename) then
            FieldDef_List = fielddef_dt(Tablename,_),
            last_parse_succes(L2, tuple(predicate_fullname(), Tablename, FieldName)),
            tryGetFieldByName(Fieldname, FieldDef_List, _, _)
        else
            TablenameOk = Tablename,
            assert(validate_reference_later(ForeignKeyPropertyList, CurrentTable,CurrentFieldname, Tablename, FieldName))
        end if,
        !,
        last_parse_succes(L2, tuple(predicate_fullname(), Tablename, FieldName, "+")).
    parse_FieldReference_dt(L,_,_,ValueType,Default, false, embeddedReferences(EmbeddedList), Default) = L2 :-
        L = ["embeddedkey" | _],
        L2 = parseEmbeddedReferenceList_dt(L, ValueType, EmbeddedList),
        !.
    parse_FieldReference_dt([KeyTypeName | L],CurrentTable,CurrentFieldname,_,_,_, _,_) = _ :-
        KeyTypeName in ["foreignkey", "embeddedkey"],
        file5x::write("\n\n",KeyTypeName," problem", CurrentTable,".", CurrentFieldname, ":",list::take(6, L), "\n\n"),
        !,
        fail.
    parse_FieldReference_dt(L,_,_,_, Default,  _, dbtools::none, Default) = L.


class predicates
    parseEmbeddedReferenceList_dt:(string* In, valueType, fieldreference* EmbeddedLIst [out]) -> string* Rest determ.
clauses
    parseEmbeddedReferenceList_dt(L, ValueType, [EmbeddedReference |EmbeddedReferenceList]) = L3:-
        L = ["embeddedkey"|_],
        !,
        L2 = parse_FieldReference_dt(L, "","", ValueType, dbtools::none, true, EmbeddedReference, _),
        L3 = parseEmbeddedReferenceList_dt(L2, ValueType, EmbeddedReferenceList).
    parseEmbeddedReferenceList_dt(L, _, []) = L.

class facts
    validate_reference_later: (foreignKeyProperty*, string CurrentTable, string CurrentFieldname, string Tablename, string FieldName).
class predicates
    validateRestReferences:() -> optional{tuple{foreignKeyProperty*, string CurrentTable, string CurrentFieldname, string Tablename, string FieldName}}.
clauses
    validateRestReferences() = OptOk:-
        retract(validate_reference_later(ForeginKeyPropertyList, CurrentTable,CurrentFieldname, Tablename, FieldName)),
            if _ = tablename_dt(Tablename) and  FieldDef_List = fielddef_dt(Tablename,_) and  tryGetFieldByName(Fieldname, FieldDef_List, _, _) then
                fail
            else
                !,
                OptOK = some(tuple(ForeginKeyPropertyList, CurrentTable,CurrentFieldname, Tablename, FieldName))
            end if.
        validateRestReferences() =  core::none.



class predicates
    parse_table_validity_dt : (string*, table,fieldDef_list, dbtools::timeDimension [out]) -> string* determ.
    parse_table_relevance_dt : (string*, table, fieldDef_list, dbtools::relevance [out]) -> string* determ.
    parse_table_snapshot_dt:(string*, table, fieldDef_list, dbtools::snapshot [out]) -> string* determ.
    parse_table_erase_dt:(string*, table, fieldDef_list, dbtools::eraseModule [out]) -> string* determ.
    parse_table_references_dt : (string*, table, fieldDef_list, dbtools::tablereference* [out]) -> string* determ.
/*
    <Validity> ::= validity <Fieldname> | validity "(" <Fieldname> <Fieldname> ")" | validtyTable <TableName>
*/

clauses
    parse_table_validity_dt(["validity", "none"| L ], _, _, dbtools::none) = L :-
        !.
    parse_table_validity_dt(["validity", "unknown"| L ], _, _, dbtools::unknown) = L :-
        !.
    parse_table_validity_dt(["validity", "complex", ComplexComment | L ], _, _, dbtools::complex(ComplexComment)) = L :-
        !.
    parse_table_validity_dt(["validity", "table", TableName| L ], _, _, table(TableName)) = L :-
        !.
    parse_table_validity_dt(["validity", "registration", "(", StartField0, ",",EndField0, ",", MaxLengthStr, ")" | L ], _, FDL, period(StartField, EndField, maxLength(MaxLength))) = L :-
        !,
        if tryGetFieldByName(StartField0, FDL, _, StartField) and  tryGetFieldByName(EndField0, FDL, _, EndField) and MaxLength = tryToTerm(integer, strVal(MaxLengthStr)) then
            succeed
        else
            file5x::write("\n\n", "validity/",StartField0, ", ", EndField0, ",", MaxLengthStr, ") doesnt work\n\n"),
            fail
        end if.
    parse_table_validity_dt(["validity", "registration", "(", StartField0, ",",EndField0, ")" | L ], _, FDL, period(StartField, EndField, noLength)) = L :-
        !,
        if tryGetFieldByName(StartField0, FDL, _, StartField) and  tryGetFieldByName(EndField0, FDL, _, EndField) then
            succeed
        else
            file5x::write("\n\n", "validity/",StartField0, ", ", EndField0, ") doesnt work\n\n"),
            fail
        end if.
    parse_table_validity_dt(["validity",  "(", StartField0, ",",EndField0, ")" | L ], _, FDL, validity(StartField, EndField)) = L :-
        !,
        if tryGetFieldByName(StartField0, FDL, _, StartField) and  tryGetFieldByName(EndField0, FDL, _, EndField) then
            succeed
        else
            file5x::write("\n\n", "validity/",StartField0, ", ", EndField0, ") doesnt work\n\n"),
            fail
        end if.
    parse_table_validity_dt(["validity", Field0| L ], _, FDL, simple(Field)) = L :-
        !,
        if tryGetFieldByName(Field0, FDL, _, Field)  then
            succeed
        else
            file5x::write("\n\n", "validity ",Field0, " doesnt work\n\n"),
            fail
        end if.
    parse_table_validity_dt(L, _,_, dbtools::missing) = L.

/*
    <Relevance> ::= relevance <Fieldname> | relevance  "(" <Fieldname> <Fieldname> ")" | relevance table <TableName>
*/
    parse_table_relevance_dt(["relevance", "none"| L ], _, _, dbtools::none) = L :-
        !.
    parse_table_relevance_dt(["relevance", "unknown"| L ], _, _, dbtools::unknown) = L :-
        !.
    parse_table_relevance_dt(["relevance", "complex", ComplexComment| L ], _, _, dbtools::complex(ComplexComment)) = L :-
        !.
    parse_table_relevance_dt(["relevance", "table", TableName| L ], _, _, table(TableName)) = L :-
        !.
    parse_table_relevance_dt(["relevance", Field0| L ], _, FDL, simple(Field)) = L :-
        !,
        if tryGetFieldByName(Field0, FDL, _, Field)  then
            succeed
        else
            file5x::write("\n\n", "relevance ",Field0, " doesnt work\n\n"),
            fail
        end if.
    parse_table_relevance_dt(L, _ ,_, dbtools::missing) = L.


clauses
     %snapshot_eraseModule = unknown; complex; simple(string* Fieldname); table(string Tablename).
    parse_table_snapshot_dt(["snapshot", "unknown"| L ], _, _, dbtools::unknown) = L :-
        !.
    parse_table_snapshot_dt(["snapshot", "full"| L ], _, _, dbtools::snapshotfull) = L :-
        !.
    parse_table_snapshot_dt(["snapshot", "complex", ComplexComment| L ], _, _, dbtools::complex(ComplexComment)) = L :-
        !.
    parse_table_snapshot_dt(["snapshot", "table", TableName| L ], _, _, dbtools::table(strVal(TableName))) = L :-
        !.
    parse_table_snapshot_dt(["snapshot", "(", ")"| L], _, _, simple([])) = L :-
        !.
    parse_table_snapshot_dt(["snapshot", "(", Field0| L1x], Table, FDL, simple([Field | FIeldLIst])) = L2 :-
        !,
        if ["," | L1] = L1x then
        else
            L1 = L1x
        end if,
        if tryGetFieldByName(Field0, FDL, _, Field)  then
            succeed
        else
            file5x::write("\n\n", "snapshot ",Field0, " doesnt work\n\n"),
            fail
        end if,
        L2 = parse_table_snapshot_dt(["snapshot", "(" | L1 ], Table, FDL, Result),
        Result == simple(FIeldLIst).
    parse_table_snapshot_dt(["snapshot" | L], Table, _,_) = _ :-
        !,
        file5x::write("\n\n", "snapshot ",Table, " doesnt work: ", list::take(5,L), "\n\n"),
        fail.
    parse_table_snapshot_dt(L, _ ,_, dbtools::unknown) = L.
clauses
    parse_table_erase_dt(["erasemodule", Str | L ], Table, FDL, Result) = L1 :-
        not(string::isLowercase(Str)),
        !,
%file5x::write("\n", "erasemodule: ", Str, "\n"),JM=0,
        L1 = parse_table_erase_dt(["erasemodule", string::toLowerCase(Str) | L ], Table, FDL, Result).
    parse_table_erase_dt(["erasemodule", "none"| L ], _, _, dbtools::eraseNone) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  "log"| L ], _, _, eraseLog) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  "timing"| L ], _, _, eraseTiming) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  "complex", ComplexStr| L ], _, _, eraseComplex(strVal(ComplexStr))) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  "noreference" | L ], _, _, eraseNoReference) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  "noreferenceex", NoReferenceStr| L ], Table, FDL, Result) = L :-
%file5x::write("\n", "erasemodule: ",  "noreferenceex: ", NoReferenceStr, "\n"),JM=0,
        !,
        FieldNameList = string::split_delimiter(strVal(NoReferenceStr), "="),
        FieldName = list::nth(0, FieldNameList),
        if FD in FDL and  string::equalIgnoreCase(FieldName, dbtools::getFieldName(FD)) then
            if dbtools::getMetaValueType(FD) = dbtools::boolean then
                Result = eraseNoReferenceBoolean(dbtools::getFieldName(FD), toTerm(list::nth(1, FieldNameList)))
            elseif dbtools::getMetaValueType(FD) = localTime or dbtools::getMetaValueType(FD) = dbtools::offset(_) then
                Result = eraseNoReferenceTime(dbtools::getFieldName(FD))
            else
                Result = eraseErrorInEpDef(string::write(Table, ".", FieldName, "/", dbtools::getMetaValueType(FD)))
            end if
        else
            Result = eraseErrorInEpDef(string::write(Table, ".", strVal(NoReferenceStr), "!"))
        end if.
    parse_table_erase_dt(["erasemodule", "unknown"| L ], _, _, dbtools::unknown) = L :-
        !.
    parse_table_erase_dt(["erasemodule",  FieldNameStr| L ], Table, FDL, Result) = L :-
        FieldNameList = string::split_delimiter(strVal(FieldNameStr), "="),
        FieldName = list::nth(0, FieldNameList),
        FD in FDL ,
            string::equalIgnoreCase(FieldName, dbtools::getFieldName(FD)),
            !,
            if dbtools::getMetaValueType(FD) = boolean then
                Result = eraseSimpleBoolean(dbtools::getFieldName(FD), toTerm(list::nth(1, FieldNameList)))
            elseif dbtools::getMetaValueType(FD) = localTime or dbtools::getMetaValueType(FD) = dbtools::offset(_) then
                Result = eraseSimpleDateTime(dbtools::getFieldName(FD))
            elseif dbtools::getMetaValueType(FD) = fieldreference(_) or dbtools::getReference(FD) = foreignkey(_,_,_)  then
                Result = eraseSimpleCascade(dbtools::getFieldName(FD))
            elseif dbtools::getReference(FD) = dbtools::embeddedReferences(_) then
                Result = eraseSimpleCascade(dbtools::getFieldName(FD))
            else
                Result = eraseErrorInEpDef(string::write(Table, ".", FieldName, "/",dbtools::getMetaValueType(FD), "/", dbtools::getReference(FD), "!"))
            end if.
    parse_table_erase_dt(["erasemodule"| L], Table, _, _) = _ :-
        !,
        file5x::write("\n\n", "erasemodule ",Table, " doesnt work: ", list::take(5,L), "\n\n"),
        fail.

/*
    <References> ::= "foreignkey" ForeignKeyPropertyList "(" <FieldName>+")" to <Tablename> "(" <FieldName>+")" <OptObject>
*/
clauses
    parse_table_references_dt(["reference"| L0], _, FDL, [Ref]) = L5 :-
        ["(" | L1] = parseForeignKeyPropertyList(L0, ForeignKeyPropertyList),
        !,
        if L2 = parse_fieldnamelist_dt(L1, FDL, FieldnameList) and list::length(FieldnameList) > 1 and L2 = [")", "to", OtherTablename, "(" | L3] and OFDL = fielddef_dt(OtherTablename,_), L4 = parse_fieldnamelist_dt(L3, OFDL, OFieldnameList) and list::length(FieldnameList) <= list::length(OFieldnameList) then
            L41= expectToken_dt(L4, ")", "end ) is missing"),
            L5 = parseAsObject(L41, AsObject),
            if list::length(FieldnameList) = list::length(OFieldnameList) then
                Ref = foreignkeylist(ForeignKeyPropertyList, FieldnameList, OtherTablename, OFieldnameList, AsObject)
            elseif list::length(FieldnameList) + 1 = list::length(OFieldnameList) then
                N = list::length(FieldnameList),
                TimeField = list::nth(N-1, FieldnameList),
                FieldnameListX = list::take(N-1, FieldnameList),
                TimeFieldFrom = list::nth(N-1, OFieldnameList),
                TimeFieldTo = list::nth(N, OFieldnameList),
                OFieldnameListX = list::take(N-1, OFieldnameList),
                Ref = foreignkeylisttime(ForeignKeyPropertyList, FieldnameListX, TimeField, OtherTablename, OFieldnameListX, TimeFieldFrom, TimeFieldTo, AsObject)
            else
                exception::raise_error("logic error")
            end if
        else
            file5x::write("\n\n", "references ",ForeignKeyPropertyList, " doesnt work\n\n"),
            fail
        end if.
    parse_table_references_dt(L, _,_, []) = L.

clauses
/*
  interface_comment(string Table, string Group, string InterfaceNumber, string* Comment)
<Interface>::= interface <Tablename> (read | write) <InterfaceIndex>  <Comment>+ is (<Fieldname>[,<Fieldname>]*) finish interface
*/
parse_interface(["interface",Table, ReadWrite, InterfaceIndex | T], T3) :- /* handle table comment */
        T2 = parse_object_comments(T, "", CommentList),
        not(T=T2),
        !,
        Table1 = tablename_dt(strVal(Table)),
        strVal(ReadWrite, ReadWrite1),
        list::isMember(ReadWrite1, ["read","write"]),
        if ReadWrite1 = "read" then
            Read = true
        else
            Read = false
        end if,
        strVal(InterfaceIndex,InterfaceIndex1),
	assert(interface_comment(Table1, Read, InterfaceIndex1, CommentList)),
	last_parse_succes(T2, "interface comment ", Table, " parsed"),
        parse_interface(["interface",Table, ReadWrite, InterfaceIndex | T2], T3).
parse_interface(["interface",Table, ReadWrite, InterfaceIndex, "is", "*", "finish","interface" | T], T) :-
        Table1 = tablename_dt(strVal(Table)),
        strVal(ReadWrite, ReadWrite1),
        list::isMember(ReadWrite1, ["read","write"]),
        strVal(InterfaceIndex,InterfaceIndex1),
    FDL = fielddef_dt(Table1,_),
	FieldNameList = [FieldName || fieldname_member_nd(FieldName, FDL)],
	delimlist(FieldNameList, ", ", FieldNameListStr),
	file5x::write("Generic interface must be expanded, insert the following definition\n"),
	interface_comment(Table1, _Read, InterfaceIndex1, CommentList),
	delimlist(CommentList, "*/, /*", CommentListStr),
	file5x::write("interface ", Table, " ", ReadWrite, " ", InterfaceIndex, " /* ", CommentListStr, "*/ is\n  ", FieldNameListStr, ", pdclasttrans, pdcdeleted\nfinish interface\n"),
	GenericStr = string::concatList(["interface ", Table, " ", ReadWrite, " ", InterfaceIndex, " /* ", CommentListStr, "*/ is\n  ", FieldNameListStr, ", pdclasttrans, pdcdeleted\nfinish interface\n"]),
	assert(generic_interface_txt(GenericStr)),
	!.
parse_interface(["interface",Table, ReadWrite, InterfaceIndex, "is" | T], T3) :-
        Table1 = tablename_dt(strVal(Table)),
        strVal(ReadWrite, ReadWrite1),
        list::isMember(ReadWrite1, ["read","write"]),
        strVal(InterfaceIndex,InterfaceIndex1),
	FDL = fielddef_dt(Table1,_),
     	parse_interfacefields(T,T2,FDL, IFNL),
	T2 = ["finish","interface"|T3],
	!,
        if ReadWrite1 = "read" then
            Read = true
        else
            Read = false
        end if,
        logStream:write("  parsed interface ",Table," ", ReadWrite1," ", InterfaceIndex1,"\n"),
	assert(interface_def(Table1, Read, InterfaceIndex1, IFNL)),
	InterfaceIndexStr = string::format("%",InterfaceIndex),
	last_parse_succes(T3, "interface ", Table, " ", InterfaceIndexStr," parsed").
parse_interface(["interface",Table|_],_) :-
        file5x::write("\nError in interface:\n  Syntax error in table definition for interface ",Table,"\n\n"),
        fail.


class predicates
  enumDefault : (string Table, string Fieldname, string EnumType, field_default OptDefault1, field_default OptDefault)  determ(i,i,i,i,o).

clauses
    enumDefault(_,_, EnumName, default(str(DefaultFunctorname)), default(int(FunctorValue))) :-
        not(DefaultFunctorname in ["¤2", "*2"]),
        enum_def(EnumName, _, EEList, _),
           EE = list::getMember_nd(EEList),
             EE = ee(Functorname, FunctorValue, _, _, _,_),
             string::equalIgnoreCase(DefaultFunctorname, Functorname),
            !.
    enumDefault(Table, Fieldname, EnumName, default(str(Functorname)), _) :-
        not(Functorname in ["¤2", "*2"]),
        !,
        file5x::write("Error in default value ", Table, ".", Fieldname, ": ", EnumName, "  functor ", Functorname, " not found in enum\n"),
        fail.
    enumDefault(_,_, _, default(str(Functorname)), dbtools::none) :-
        Functorname in ["¤2", "*2"],
        !.
    enumDefault(_,_, _, Opt, Opt).


domains
    propertyType = tableGroup; objectType; field.
clauses
    parse_properties(_, ["(", ")" | T], T, []) :-
        !.
    parse_properties(PropertyType, ["(" , Token | T1], T2, [TokenDefField | PropertyList]) :-
        strVal(Token, Token1),
        if PropertyType = objectType and objectproperty_def(TokenDef, _) and string::equalIgnoreCase(TokenDef, Token1), ! then
          TokenDefField = objectProperty(TokenDef)
        elseif PropertyType = tableGroup and groupproperty_def(TokenDef, _) and string::equalIgnoreCase(TokenDef, Token1), ! then
          TokenDefField = tableGroupProperty(TokenDef)
        elseif PropertyType = field and fieldproperty_def(TokenDef, _) and string::equalIgnoreCase(TokenDef, Token1), ! then
          TokenDefField = fieldProperty(TokenDef)
        else
            fail
        end if,
        !,
        parse_properties(PropertyType, ["(" | T1], T2, PropertyList).
    parse_properties(PropertyType, ["(" , Token | T], _,_) :-
        !,
        file5x::write(PropertyType, " property ", Token," is not defined\n", list::take(10, T)),
        fail.
    parse_properties(_, T,T, []).

domains
    fieldDef_WithVirtual            =  field(fieldName, string SerializeName, val::valueType, integer Index_field_length, metaValueType,  mandatoryUI OptMandatory, uiBehaviour UI, field_default, fieldreference, generateObject, commonProperty_List FieldProperties, comment, virtual IsVirtual).

class predicates
    getFieldName_WithVirtual:(fieldDef_WithVirtual) -> fieldName.

clauses
    getFieldName_WithVirtual(field(Fieldname, _,_,_,_, _,_,_, _,_,_, _,_)) = Fieldname.

class predicates
    getVirtual:(fieldDef_WithVirtual) -> virtual Virtual.

clauses
    getVirtual(field(_, _,_,_,_, _,_,_, _,_,_, _,Virtual)) = Virtual.

class predicates
    parse_Fielddefs_inner_dt : (tableType, string*, table, fieldDef_WithVirtual* [out]) -> string* RestList determ.
clauses
    parse_Fielddefs_inner_dt(TableType, Tl1,Table,[FD|FDL]) = TOut:-
        parse_fielddef_dt(Tl1,Tl2,Table,FD),
        !,
        Name = getFieldName_WithVirtual(FD),
        if string::length(Name) >30 and getVirtual(FD) = dbtools::none then
            S = string::format("field %s longer than 30 characters (%d), this doesnt work in the database\n%n", Name, string::length(Name), toString(FD)),
            file5x::write("Syntaxerror: ",S),
            logStream:write("Syntaxerror: ",S),
            fail
        end if,
        logStream:write(Name," "),
        last_parse_succes(TL2, TableType, ":", Table, " field ", Name, " parsed"),
        TOut = parse_Fielddefs_inner_dt(TableType, Tl2,Table,FDL).
    parse_Fielddefs_inner_dt(_, T,_Table,[]) = T :-
        logStream:write(" - Parsed\n"),
    succeed.

class predicates
    parse_folder:(string* List, string Folder [out]) -> string* Rest.
clauses
    parse_folder(["folder", FolderStr | Rest], strVal(FolderStr)) = Rest :-
        !.
    parse_folder(List, "") = List.

class predicates
    parse_PrologProperties : (string*, string Table, prologProperty* [out])  -> string* RestList.
clauses
    parse_PrologProperties(["prologproperties", FieldName, ":", PrologTypeStr , TableListStr, CommentStr| LRest], Table, [pp(FieldName, strVal(PrologTypeStr), string::split_delimiter(strVal(TableListStr), ","),  strVal( CommentStr), Properties) | PPRest]) = NewL :-
        !,
        if parse_properties(field, LRest, LRest2, Properties) then
        else
            Properties = [],
            LRest2  = LRest
        end if,
        NewL = parse_PrologProperties(["prologproperties" | LRest2],  Table, PPRest).
    parse_PrologProperties(["prologproperties"| LRest], _,  []) = LRest :-
        !.
    parse_PrologProperties( LRest, _, []) = LRest.

class predicates
    getVirtual_PrologProperties : (string TableName, fielddef_list VirtuelFields) ->  prologProperty*.
clauses
    getVirtual_PrologProperties(TableName, VirtuelFields) = VirtualPrologPropertyList :-
        VirtualPrologPropertyList = [pp(getFieldName(FD),  getPrologTypeStr(FD), TableList,  getCommentStr(FD), [fieldProperty(P) || P in PropertyList]) ||
                FD in VirtuelFields,
                    PropertyList = dbtools::getProperties(FD),
                    Property in PropertyList,
                        string::equalIgnoreCase("dataGuard", Property),
                        if Property2 in PropertyList,  string::equalIgnoreCase("noTableDataGuard", Property2) then
                            TableList = []
                        elseif getMetaValueType(FD) = objectList(ObjectName) then
                            TableList = [T || table_def(T, _, O, _,_,_,_,_,_,_,_,_)  and string::equalIgnoreCase(ObjectName, O)]
                        elseif Property3 in PropertyList,  string::equalIgnoreCase("dataGuardExtraTable", Property3) then
                            TableList = [TableName, "dataGuardExtraTable"]
                        else
                            TableList = [TableName]
                        end if
            ].

clauses
     parse_Fielddefs_dt(TableType, L0, Table, FDL, VFDL) = TOut:-
        L = expectToken_dt(L0, "fields", "field token is missing for ", TableType, " ", Table,"\n"),
        TOut = parse_Fielddefs_inner_dt(TableType, L,Table, FDLAll),
        FDL =[dbtools::field(A1,A1x, A2,A3, A4, fieldInfo(false, false, false), A5, A6, A7, A8, A9, A10, A11) || FD= list::getMember_nd(FDLAll), FD = field(A1, A1x, A2,A3, A4, A5, A6, A7, A8, A9, A10, A11, dbtools::none)],
        VFDL =[dbtools::field(VA1,VA1x, VA2,VA3, VA4, fieldInfo(false, false, false), VA5, VA6, VA7, VA8, VA9, NewFieldProperties, VA11) || FD= list::getMember_nd(FDLAll),
                        FD = field(VA1,VA1x, VA2,VA3, VA4, VA5, VA6, VA7, VA8, VA9, OldFieldProperties, VA11, VirtualField), not(VirtualField= dbtools::none),
                        if VirtualField = readonly then FieldProperties = [fieldProperty("noSetProperty"),fieldProperty("virtual")] else FieldProperties = [fieldProperty("virtual")] end if,
                        NewFieldProperties = list::removeDuplicates(list::append(OldFieldProperties, FieldProperties))
                    ].


class predicates
    parseFieldNamePart_dt:(string *Input, string FieldName [out], string SerializeName[out]) -> string* RestList determ.
clauses
    parseFieldNamePart_dt([FieldName, ":" | L], strVal(FieldName), "") = L :-
        !.
    parseFieldNamePart_dt([FieldName, "/", SerializeName, ":" | L], strVal(FieldName), strVal(SerializeName)) = L :-
        !.

class predicates
    parse_fielddef_dt : (string*,string*,table, fieldDef_WithVirtual) determ (i,o,i,o).

clauses
    parse_fielddef_dt(L ,L2,Table,field(Name1,SerializeName, FType,FILen,PrologType, OptMandatory, ui(ShowInUI), OptDefault, Reference, AsObject, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        [Type,"(",MaxLen,")"|L1] = parseFieldNamePart_dt(L, Name1, SerializeName),
        strVal(Type,Type1),
        parse_type_dt(Type1,FType),
        Filen = tryToTerm(MaxLen),
        L20 = parse_fieldattributes_dt(L1,Table,Name1,FType, FILen, PrologType, OptMandatory, show, ShowInUI,  OptDefault, Reference, IsVirtual), % fielddef
        parse_properties(field, L20, L21, Properties),
        L22 = parseAsObject(L21, AsObject),
        comment_field_type(Table, Name1, FType, FILen),
        L2 = parse_comments(L22, "", CommentList),
        last_parse_succes(L2, "fielddef/1: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L ,L2,Table,field(Name1,SerializeName, val::pointer,10, interval(strVal(Field1),strVal(Field2)), OptMandatory, ui(ShowInUI), OptDefault, Reference, AsObject, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        ["interval","(",Field1, ",", Field2,")"|L1] = parseFieldNamePart_dt(L, Name1, SerializeName),
        L20 = parse_fieldattributes_dt(L1,Table,Name1, val::pointer, 20, _, OptMandatory, show, ShowInUI,  OptDefault, Reference, IsVirtual), % fielddef
        if IsVirtual = dbtools::none then
            exception::raise_error(Table, ".", Name1," is a interval field - and MUST be virtual")
        end if,
        parse_properties(field, L20, L21, Properties),
        L22 = parseAsObject(L21, AsObject),
        %comment_field_type(Table, Name1, FType, FILen),
        L2 = parse_comments(L22, "", CommentList),
        last_parse_succes(L2, "fielddef/1: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L,L2,Table,field(Name1,SerializeName, integers,Len, MetaType, free, ui(UiShow), OptDefault, Reference,  dbtools::none, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        [EnumType|L1] = parseFieldNamePart_dt(L, Name1, SerializeName),
        strVal(EnumType,Type1),
        enum_def(EnumName, _, _, _),
        string::equalIgnoreCase(EnumName, Type1),
        Len = 5,
        L20 = parse_fieldattributes_dt(L1,Table,Name1,strings,   Len, _, _, show, UiShow, OptDefault1, Reference, IsVirtual),
        parse_properties(field, L20, L21, Properties),
        MetaType = enum(EnumName),
        enumDefault(Table, Name1, EnumName, OptDefault1, OptDefault),
        comment_field_type(Table, Name1, integers),
        L2 = parse_comments(L21, "", CommentList),
        last_parse_succes(L2, "fielddef/2: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L,L2,Table,field(Name1,SerializeName, FType,Len, domain(DomainName), Mandatory, ui(UiShow), Default, Reference, dbtools::none, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
         [DomainType|L1] = parseFieldNamePart_dt(L, Name1, SerializeName),
        strVal(DomainType,DomainType1),
        domain_def(DomainName, Size,_, _, OptDomainDefault,_),
        if OptDomainDefault = some(DomainDefault) then
            Default1 = default(str(DomainDefault))
        else
            Default1 = dbtools::none
        end if,
        string::equalIgnoreCase(DomainName, DomainType1),
        FType = strings,
        if L1 = ["size", SizeStr |L10 ] and Len = tryToTerm(integer, SizeStr) then
        else
            L10 = L1,
            Len = Size
        end if,
        L20 = parse_fieldattributes_dt(L10,Table,Name1,strings, Len, _, Mandatory , hide, UiShow,  OptDefault, Reference, IsVirtual),
        if Default1 = dbtools::none then
            Default = OptDefault
        else
            Default = Default1
        end if,
        parse_properties(field, L20, L21, Properties),
        comment_field_type(Table, Name1, FType),
        L2 = parse_comments(L21, "", CommentList),
        last_parse_succes(L2, "fielddef/3: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L,L2,Table, field(Name1,SerializeName, FType,Len, MetaType, Mandatory, ui(UiShow), Default, Reference, dbtools::none, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        ["list", "of", ListObjectName0|LRest] = parseFieldNamePart_dt(L, Name1, SerializeName),
        if LRest = ["(", LengthStr, ")" | LRest2] and Len = tryToTerm(integer, LengthStr) then
            L1 = LRest2
        else
            L1 = LRest,
            Len = 0
        end if,
        strVal(ListObjectName0,ListObjectName),
        if object_def(VirtualX,_,_,_,_,_,_,_,_,_), string::equalIgnoreCase(VirtualX, ListObjectName) then
            MetaType = embeddedObjectList(VirtualX)
        elseif table_def(_,_,_,ObjectX,_,_,_,_,_,_,_,_), string::equalIgnoreCase(ObjectX, ListObjectName) then
            MetaType = objectList(ObjectX)
        else
            MetaType = objectList(ListObjectName),
            assert(evaluate_objectList(Table, Name1, ListObjectName))
        end if,
        FType = strings,
        L20 = parse_fieldattributes_dt(L1,Table,Name1,strings, Len, _, Mandatory, hide, UiShow, OptDefault, Reference, IsVirtual),
        Default = if OptDefault = dbtools::default(_) then OptDefault else default(val::str("[]")) end if,
        parse_properties(field, L20, L21, Properties),
        comment_field_type(Table, Name1, FType),
        L2 = parse_comments(L21, "", CommentList),
        last_parse_succes(L2, "fielddef/4: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L ,L2,Table,field(Name1,SerializeName, FType,Len, MetaType, mandatory, ui(UiShow), Default, Reference, AsObject, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        [ListOrSet, "of", TryType | LRest] = parseFieldNamePart_dt(L, Name1, SerializeName),
        list::isMember(ListOrSet, ["list", "set"]),
        if ListMetaType = tryToTerm(strVal(TryType)) then
        elseif enum_def(TryEnumName,  _, _, _), string::equalIgnoreCase(TryEnumName, TryType) then
                ListMetaType = enum(TryEnumName)
        elseif domain_def(TryDomainName,  _,_,_,_,_), string::equalIgnoreCase(TryDomainName, TryType) then
            if retract(domain_def(TryDomainName, DD1, false,DD3,DD4,DD5)) then
                assert(domain_def(TryDomainName, DD1, true,DD3,DD4,DD5)) % generate list
            end if,
            ListMetaType = domain(TryDomainName)
        else
            fail
        end if,
        !,
        if LRest = ["(", LengthStr, ")" | LRest2] and Len = tryToTerm(integer, LengthStr) then
            L1 = LRest2
        else
            L1 = LRest,
            Len = 0
        end if,
        FType = strings,
            L20 = parse_fieldattributes_dt(L1,Table,Name1,strings, Len, _, _, hide, UiShow,OptDefault,Reference, IsVirtual),
        Default = if OptDefault = dbtools::default(_) then OptDefault else default(val::str("[]")) end if,
        parse_properties(field, L20, L21, Properties),
        L22 = parseAsObject(L21, AsObject),
        if ListOrSet = "list" then
            MetaType = list(ListMetaType)
        else
            MetaType = set(ListMetaType)
        end if,
        comment_field_type(Table, Name1, FType),
        L2 = parse_comments(L22, "", CommentList),
        last_parse_succes(L2, "fielddef/5: field ", Table, ",", Name1," parsed").
    parse_fielddef_dt(L,L2,Table,field(Name1,SerializeName, FType,Len, PrologType, OptMandatory, ui(ShowInUI), OptDefault, Reference, AsObject, Properties, stringList_comment(getReferenceComment(Reference, CommentList)), IsVirtual)) :-
        [Type|L1] = parseFieldNamePart_dt(L, Name1, SerializeName),
        strVal(Type,Type1),
        parse_type_dt(Type1,FType),
        numericType_SizeLength(FType,Len),
        L20 = parse_fieldattributes_dt(L1,Table,Name1,FType, Len, PrologType, OptMandatory, show, ShowInUI, OptDefault, Reference, IsVirtual),
        parse_properties(field, L20, L21, Properties),
        L22 = parseAsObject(L21, AsObject),
        comment_field_type(Table, Name1, FType),
        L2 = parse_comments(L22, "", CommentList),
        last_parse_succes(L2, "fielddef/6: field ", Table, ".", Name1," parsed"),
        !.
    parse_fielddef_dt(L,_,Table,_) :-
        [Type,"(",MaxLen,")"|_] = parseFieldNamePart_dt(L, Name1,_),
        strVal(Type,Type1),
        parse_type_dt(Type1,_),
        !,
        file5x::write("Syntax error in table definition for table ",Table," field ",Name1," has illegal length: ",MaxLen," (or attrb.list)\n"),
        fail.
    parse_fielddef_dt(L,_,Table,_) :-
        [Type,"(",_,")"|_] = parseFieldNamePart_dt(L, Name,_),
        file5x::write("Sytax error in field definition for field ",Name,": ",Type," in table ",Table,"\n"),
        fail.

class predicates
    parseAsObject:(string*, generateObject OptObjectName [out]) -> string* Rest.
clauses
    parseAsObject(["as","object", Objectname, PrologObjectName  |L], objectName(Objectname, PrologObjectName)) = L :-
        !.
    parseAsObject(L,  dbtools::none) = L.


  % integers;strings;binaries;longs;reals;nulls
  numericType_SizeLength(integers,10) :- !. % 10 digits+sign
  numericType_SizeLength(ulongs,10) :- !. % 10 digits
  numericType_SizeLength(reals,20) :- !.
  numericType_SizeLength(datetime, 16) :- !.

clauses
    parse_fieldattributes_dt(L1,Table,FieldName,FType, Len, MetaValueType, OptMandatory, ShowUiDefault, ShowInUIComputed, OptDefault, Reference, IsVirtual) = L7 :-
        MetaValueType = parse_metaValueType(L1,L2,Table,FieldName,FType, Len),
        last_parse_succes(L2, "parse_fieldattributes_dt/1: metaValueType ", Table, ".", FieldName," parsed"),
        parse_prologMandatory(L2,L3,Table,FieldName,FType,OptMandatory),
        last_parse_succes(L3,"parse_fieldattributes_dt/2: Mandatory ", Table, ".", FieldName," parsed"),
        parse_prologDefault(L3,L4,Table,FieldName,FType, OptDefaultInFIle),
        last_parse_succes(L4, "parse_fieldattributes_dt/4: Default ", Table, ".", FieldName," parsed"),
        L51 = parse_Virtual(L4, IsVirtual),
        L5 = parse_ShowInUI(L51, Table,FieldName,FType,ShowUiDefault, ShowInUITemp),
        last_parse_succes(L5,"parse_fieldattributes_dt/3: ShowInUI ", Table, ".",  FieldName," parsed"),
        L6 = parse_FieldReference_dt(L5,Table,FieldName,FType, OptDefaultInFIle, false, Reference, OptDefault),
        last_parse_succes(L6, "parse_fieldattributes_dt/5: Default ", Table, ".", FieldName," parsed"),
        L7 = parse_prologInitial(L6,Table,FieldName,FType),
        last_parse_succes(L7, "parse_fieldattributes_dt/4: Initial ", Table, ".",  FieldName," parsed"),
        ShowInUIComputed = computeShowUi(ShowInUITemp, MetaValueType, OptDefault).

class predicates
    computeShowUi:(showUI ShowInUI, metaValueType MetaValueType, field_default OptDefault) -> showUI.

clauses
    computeShowUi(inputShow, _,_) =  show :- !.
    computeShowUi(inputHide, _,_) = hide :- !.
    computeShowUi(_, _, sequence(_)) = hide :- !.
    computeShowUi(_, _, manual) = hide :- !.
    computeShowUi(_, _, manualsequence(_)) = hide :- !.
    computeShowUi(_, MetaValueType, _) = show :-
        not(list::isMember(MetaValueType, [number, dbtools::none])),
        !.
    computeShowUi(ShowInUI, _,_) = ShowInUI.

clauses
  parse_metaValueType([PrologTypeStr, NotKolon |L2] ,[NotKolon|L2], _,_,VT, Len) = PrologType :-
    not(NotKolon = ":"), %  some fields are called mandatory and text
    strVal(PrologTypeStr, PrologTypeStrNoQuotes),
    PrologType0 = tryToTerm(PrologTypeStrNoQuotes),
    !,
    if PrologType0 = code and VT = strings then
        PrologType = codetext(Len)
    else
        PrologType = PrologType0
    end if.
  parse_metaValueType(L2 ,L2, _,_,binaries, _) = text(0):- !.
  parse_metaValueType(L2 ,L2, _,_,integers, _) = number :- !.
  parse_metaValueType(L2 ,L2, _,_,strings, Len) = text(Len) :- !.
  parse_metaValueType(L2 ,L2, _,_,reals, _) = float(fraction) :- !.
  parse_metaValueType(L2 ,L2, _,_,datetime, _) = localTime :- !.
  parse_metaValueType(L2,L2,_,_,_, _) = dbtools::none.

clauses
  parse_prologMandatory([MandatoryStr, NotKolon | L2],[NotKolon|L2],_,_,FType, Mandatory) :-
    Mandatory = tryToTerm(MandatoryStr),
    list::isMember(FType, [integers, strings, binaries,datetime]),
    not(NotKolon = ":"), %  some fields are called mandatory and text
    !.
  parse_prologMandatory([MandatoryStr, NotKolon  | _],_,Table,FieldName,FType, _) :-
    _ = tryToTerm(mandatoryUI, MandatoryStr),
    not(NotKolon = ":"), %  some fields are called mandatory and text
    file5x::write("\n\nonly strings may be mandatory:", Table, ".", Fieldname, " : ", FType, "\n\n"),
    !,
    fail.
  parse_prologMandatory(["null" | L2],L2,_,_,FType, dbtools::null) :-
    list::isMember(FType, [integers, reals,datetime]),
    !.
  parse_prologMandatory(["null" | _],_, Table,FieldName,FType, _) :-
    file5x::write("\n\nonly numbers and datetime may be null:", Table, ".", Fieldname, " : ", FType, "\n\n"),
    !,
    fail.
  parse_prologMandatory(L2,L2,_,_,_, free) :- !.

clauses
    parse_prologInitial(["initial", Value1|L], Table, Fieldname, ValueType) = L :-
        !,
        %% file5x::write("initial field ", Table, ".", Fieldname,":", ValueType,";", Value1, "\n"),
        Value =strVal(Value1),
        if ValueType = strings then
            assert(initialField(Table, Fieldname, val::str(Value)))
        elseif ValueType = integers then
            if I = tryToTerm(integer, Value) then
                assert(initialField(Table, Fieldname, val::int(I)))
            end if
        elseif ValueType = reals then
            if R = ::tryToTerm(real, Value) then
                assert(initialField(Table, Fieldname, val::real(R)))
            end if
        else
            % succveed
        end if.
        parse_prologInitial(L,_,_,_) = L.
clauses
    parse_prologDefault(["default",V|L2],L2, Table, Fieldname,ValueType, default(Value)) :-
        !,
        strVal(V, SV),
        try
            tool_str_value(SV,ValueType, Value)
        catch Tr do
            exception::continue_unknown(Tr, Table, ".", Fieldname)
        end try.
    parse_prologDefault(["function",V|L2],L2,_,_,_, function(Function)) :-
        !,
        strVal(V, Function),
        FunctionList = [string::toLowerCase(F) || fieldfunction_def(F,_)],
        if list::isMember(string::toLowerCase(Function), FunctionList) then
        else
            file5x::write("\nfunction '", Function, "' is unknown. : ", string::concatWithDelimiter(FunctionList, ", "), "\n\n"),
            fail
        end if.
    parse_prologDefault(["manual"|L2],L2,_,_,_, manual) :-
        !.
    parse_prologDefault(["manualsequence", Sequence|L2],L2,_,_,_, manualsequence(SequenceName)) :-
        SequenceNQ = strval(Sequence),
        sequence_def( SequenceName, _, _, _, _, _),
        string::equalIgnoreCase(SequenceNQ, SequenceName),
        !.
    parse_prologDefault(["manualsequence", Sequence|_],_,Table,FieldName, FType, _) :-
        file5x::write("\n\nmanualsequence: sequence '", strVal(Sequence), "'doesn't exists:", Table, ".", Fieldname, " : ", FType, "\n\n"),
        !,
        fail.
    parse_prologDefault(["sequence", Sequence|L2],L2,_,_,_, sequence(SequenceName)) :-
        SequenceNQ = strval(Sequence),
        sequence_def( SequenceName, _, _, _, _, _),
        string::equalIgnoreCase(SequenceNQ, SequenceName),
        !.
    parse_prologDefault(["sequence", Sequence|_],_,Table,FieldName, FType, _) :-
        file5x::write("\n\nsequence '", strVal(Sequence), "'doesn't exists:", Table, ".", Fieldname, " : ", FType, "\n\n"),
        !,
        fail.
    parse_prologDefault(["identity", Identity|L2],L2,_,_,_, identity(strVal(Identity))) :-
        assert(identity_def(strVal(Identity))),
        !.
    parse_prologDefault(["constraint", Constraintname|L2],L2,_,_,_, fieldconstraint(strVal(Constraintname))) :-
        !,
        if not(fieldconstraint_def(Constraintname,_)) then
            file5x::write("\n\nconstraint '", strVal(Constraintname), "'doesn't exists\n\n"),
            fail
        end if.
    parse_prologDefault(L,L,_,_,_,dbtools::none /*noDefault*/).

class predicates
    isComment:(string Token) -> string RestString determ.
clauses
    isComment(Token) = Rest:-
        not(Token =""),
        string::frontChar(Token, C, Rest),
        C =  '{'.

clauses
parse_object_comments([H|L], X,  CommentList) = L2 :-
    _ = isComment(H),
    !,
    L2 = parse_comments([H|L], X,  CommentList).
parse_object_comments(L, _,  []) = L.

clauses
    parse_comments([H|L],"", NewCommentList) = L2 :-
        Rest = isComment(H),
        string::lastChar(Rest, CommentBody, _),
        !,
        if _ = string::search(CommentBody, "%") then
            console::write("% in comment body removed:\n", CommentBody, "\n"),
            Comment = string::replaceAll(CommentBody, "%", "pct")
        else
            Comment = CommentBody
        end if,
        L2 = parse_comments(L, "", CommentList),
        if string::trim(CommentBody) = "" then
            NewCommentList = CommentList
        elseif _ = string::searchChar(CommentBody, '\n') then
            FixedCommentList = [string::concat("{ ", string::trim(Body), " }") || Body in string::split_delimiter(CommentBody, "\n")],
            NewCommentList = list::append(FixedCommentList, CommentList)
        else
            NewCommentList = [Comment|CommentList]
        end if.
    parse_comments(L,"", []) = L :-
        !.
    parse_comments([StopToken|L],StopToken, []) = [StopToken|L] :-
        !.
    parse_comments([H|L],StopToken, CommentList) = LOut :-
        list::isMember(StopToken, list::take(20, L)), % not deep loops
        !,
        NewL = parse_comments(L, StopToken, NewCommentList),
        if string5x::frontchar(H, '{', Rest) then
            string::front(Rest, string::length(Rest) - 1, Comment, _),
            if  string::trim(Comment) ="" then
                CommentList = NewCommentList
            elseif _ = string::searchChar(Comment, '\n') then
                FixedCommentList = [string::trim(Body) || Body in string::split_delimiter(Comment, "\n")],
                CommentList = list::append(FixedCommentList, NewCommentList)
            else
                CommentList = [string::trim(Comment) | NewCommentList]
            end if,
            LOut = NewL
        else
            CommentList = NewCommentList,
            LOut = [H | NewL]
        end if.
    parse_comments(L,_, []) = L.


clauses
    comment_field_type(Table, Name, FType) :-
        comment_field_type(Table, Name, FType, -1).

clauses
    comment_field_type(Table, Name, FType, FILen) :- % Oracle
        not(field_type("oracle", FType, Filen, _)),
        OracleType = l_format_db_sql_type(oracle_format, Table, Name, FType, FILen, []),
        assert(field_type("oracle", FType, Filen, OracleType)),
        fail.
    comment_field_type(Table, Name, FType, FILen) :- % MS SQL Server
        not(field_type("mssqlserver", FType, Filen, _)),
        MSSQLServerType = l_format_db_sql_type(ms_sql_format, Table, Name, FType, FILen,  []),
        MSSQLServerTypeLower = string::toLowerCase(MSSQLServerType),
        assert(field_type("mssqlserver", FType, Filen, MSSQLServerTypeLower)),
        fail.
comment_field_type(_,_,_,_).


class predicates
  parse_fieldname_list : (string* ,string* ,fieldDef_list, field_List) determ (i,o,i,o).
  parse_fieldnameintv_list : (string* ,string* ,fieldDef_list, fieldIntv_List) determ (i,o,i,o).
clauses
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        parse_table_constraint(TableType, L,L1,Table,FDL),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList).
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        L1 = parse_table_validity_dt(L, Table,FDL, Validity),
        not(L = L1),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, _, Relevance, SnapShot, Erase, ReferenceList).
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        L1 = parse_table_relevance_dt(L, Table,FDL, Relevance),
        not(L = L1),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, Validity, _, SnapShot, Erase, ReferenceList).
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        L1 = parse_table_snapshot_dt(L, Table,FDL, SnapShot),
        not(L = L1),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, Validity, Relevance, _, Erase, ReferenceList).
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        L1 = parse_table_erase_dt(L, Table,FDL, Erase),
        not(L = L1),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, Validity, Relevance, SnapShot, _, ReferenceList).
    parse_table_constraints(TableType, L, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList) = L2 :-
        L1 = parse_table_references_dt(L, Table,FDL, ReferenceList0),
        not(L = L1),
        !,
        L2 = parse_table_constraints(TableType, L1, Table,FDL, Validity, Relevance, SnapShot, Erase, ReferenceList1),
        ReferenceList = list::append(ReferenceList0, ReferenceList1).
    parse_table_constraints(_, L,_,_, dbtools::none, dbtools::none, dbtools::unknown, dbtools::eraseErrorInEpDef("erasemodule block is missing"), []) = L.


clauses
    parse_table_extendedinfos_dt(L,Table,FDL, VirtuelFieldList) = L2 :-
        L1 = parse_table_extendedinfo_dt(L,Table,FDL, VirtuelFieldList),
        !,
        L2 = parse_table_extendedinfos_dt(L1,Table,FDL, VirtuelFieldList).
    parse_table_extendedinfos_dt(L,_,_,_) = L.


class predicates
    parse_foreign_type : (string,dbconstraintforeignType)   determ(i,o).
    assert_index_def : (boolean IsSystemTable, table, index, boolean Primary_index,  boolean UniqueIndex, indexFieldDef*) .
clauses
    assert_index_def(false, Table, Index, Primary_index, _, IFDL) :-
        !,
        assert(index_def(Table, Index, Primary_index,  IFDL)).
    assert_index_def(_, Table, _Index, true,  _, IFDL) :-
        !,
        FieldNames= [FN|| indexfield(_, FN,_,_) = list::getMember_nd(IFDL)],
        Index = string::concat("pk_", Table),
        assert(databaseindex_def(Table,Index, [], true /* Primary_index */,  true /* UniqueIndex*/, FieldNames)).
    assert_index_def(_, Table, Index, Primary_index,  UniqueIndex, IFDL) :-
        FieldNames= [FN|| indexfield(_, FN,_,_) = list::getMember_nd(IFDL)],
        assert(databaseindex_def(Table,Index, [], Primary_index,  UniqueIndex, FieldNames)).

clauses
    parse_table_constraint(TableType,  ["primary","key","("|L1],L2,Table,FDL) :-
        parse_indexfields_dt(Table, L1,L11,FDL, IFDL),
        L11 = [")"|L2],
        !,
        logStream:write("  parsed primary key for ",Table,"\n"),
        Index = uncheckedConvert(index,Table),
        if TableType = systemTable then
            IsSystemTable = true
        else
            IsSystemTable = false
        end if,
        assert_index_def(IsSystemTable, Table,Index,true, true, IFDL),
        NewFDL = [NewFD || list::memberIndex_nd(FD, II, FDL),
                FD = dbtools::field(NF1, SN11, VT2, NF3, MVT4, _, NF6, NF7, NF8, FieldRef9, NF10, NF11, NF12),
                if indexfield(II2, _,_, _) =  list::getMember_nd(IFDL), II+1 = II2, ! then ISKeyField = true else ISKeyField = false end if,
                if VT2 = strings then
                    if not(MVT4 = text(_)) then
                        IsNotText = true
                    elseif not(FieldRef9=dbtools::none) then
                        IsNotText = true
                    else
                        IsNotText = false
                    end if
                else
                    IsNotText = true
                end if,
                NewFD = dbtools::field(NF1, SN11, VT2, NF3, MVT4, fieldInfo(ISKeyField, IsNotText, false), NF6, NF7, NF8, FieldRef9, NF10, NF11, NF12)],
        if IsSystemTable = true and retract(system_table_def(Table, ST1,ST2, ST3, ST4, SYSFDL)) and SYSFDL == FDL, ! then
            assert(system_table_def(Table, ST1,ST2, ST3, ST4, NewFDL))
        elseif  retract(table_def(Table, TN1, TT1,TT2, TT3, TT4, TT5, TT6, TT7, TT8, TT9, TTFDL)) and TTFDL == FDL, ! then
            assert(table_def(Table, TN1, TT1,TT2, TT3, TT4, TT5, TT6, TT7, TT8, TT9, NewFDL))
        end if,
        last_parse_succes(L2, "primary key for ", Table, " parsed").
    parse_table_constraint(table, ["primary","database", "key","("|L1],L2,Table,FDL) :-
        parse_indexfields_dt(Table, L1,L11,FDL,IFDL),
        L11 = [")"|L2],
        logStream:write("  parsed database primary key for ",Table,"\n"),
        Index = uncheckedConvert(index,Table),
        PkIndex = string::format("pk_%", Index),
        FieldNames= [FN|| indexfield(_, FN,_,_) = list::getMember_nd(IFDL)],
        assert(databaseindex_def(Table,PkIndex,["database index differs from internal staff index"], true, true, FieldNames)),
        last_parse_succes(L2, "primary database key for ", Table, " parsed").
    parse_table_constraint(_,["foreign","key",_,"("|L1],L4,Table,FDL) :-
        parse_fieldname_list(L1,L2,FDL, FL),
        L2 = [")","-",">",ForTable,":","("|L3],
        strVal(ForTable,ForTable1),
        ForFDL = getFielddef(ForTable1),
        parse_fieldname_list(L3,L31,ForFDL, ForFL),
        L31 = [")"|L4],!,
        logStream:write("  parsed foreign key ",Table,"->",ForTable,"\n"),
        ConstraintName0 = string::format("fkl_%s_%s", Table, ForTable1),
        if constraint_def(foreign_key(ConstraintName0,_,_,_,_)), ! then
            ConstraintName = string::format("(%s_%s", ConstraintName0, string::concatList([toString(F) || F = list::getMember_nd(FL)]))
        else
            ConstraintName = ConstraintName0
        end if,
        if constraint_def(foreign_key(_,Table,FL,ForTable1,ForFL)), ! then
        else
            assert(constraint_def(foreign_key(ConstraintName,Table,FL,ForTable1,ForFL)))
        end if,
        last_parse_succes(L4, "foreign key for ", Table, ForTable, " parsed").
    parse_table_constraint(_,["foreign",ForType,_,"("|L1],L4,Table,FDL) :-
        parse_foreign_type(ForType,ConType),
        parse_fieldnameintv_list(L1,L2,FDL, FL),
        L2 = [")","-",">",ForTable,":","("|L3],
        strVal(ForTable,ForTable1),
        ForFDL = getFielddef(ForTable1),
        parse_fieldnameintv_list(L3,L31,ForFDL, ForFL),
        L31 = [")"|L4],!,
        ConstraintName0 = string::format("fkiv_%s_%s", Table, ForTable1),
        if constraint_def(foreign_intv(ConType,ConstraintName0,_,_,_,_)), ! then
            ConstraintName = string::format("(%s_%s", ConstraintName0, string::concatList([toString(F) || F = list::getMember_nd(FL)]))
        else
            ConstraintName = ConstraintName0
        end if,
        if constraint_def(foreign_intv(ConType,_,Table,FL,ForTable1,ForFL)), ! then
        else
            assert(constraint_def(foreign_intv(ConType,ConstraintName,Table,FL,ForTable1,ForFL)))
        end if,
        last_parse_succes(L4, "foreign key intv for ", Table, ForTable, " parsed").

clauses
    parse_table_extendedinfo_dt(["no", "lock" |L2] , Table,_,_) = L2 :-
        !,
        logStream:write("  parsed no lock for ",Table,"\n"),
  	    temp_lock_def := tuple(Table, []),
        last_parse_succes(L2, "no lock for ", Table, " parsed").
    parse_table_extendedinfo_dt(["lock","on","("|L1],Table,FDL,_) = L2 :-
        if L11 = parse_fieldnamelist_dt(L1, FDL, FNL) then
        else
            logStream:write("  lock on:problems parsing fieldnames: ", string::concatWithDelimiter(list::take(5, L1), " "), " not in ", Table, "\n"),
            fail
        end if,
        L11 = [")"|L2],
        !,
        logStream:write("  parsed lock on for ",Table,"\n"),
  	    temp_lock_def := tuple(Table, FNL),
        last_parse_succes(L2, "lock on for ", Table, " parsed").
    parse_table_extendedinfo_dt(["no","slice"| L2], Table,_FDL,_) = L2 :-
        !,
        logStream:write("  parsed no slice for ",Table,"\n"),
        temp_slice_def_List := [],
        last_parse_succes(L2, "no slice for ", Table, " parsed").
    parse_table_extendedinfo_dt(L0,Table,FDL,_) = L2 :-
        if L0 = [Primary_Other, "slice","("|L1] and Primary_Other in ["full",  "web"] then
            SliceName = ""
        elseif L0 = ["perspective", SliceName, "slice","("|L1] then
            Primary_Other = "perspective"
        else
            L0 = ["primary", "perspective", SliceName, "slice","("|L1],
            Primary_Other = "primaryperspective"
        end if,
        if L11 = parse_fieldnamelist_dt(L1, FDL,FNL) then
        else
            logStream:write("  primary slice:problems parsing fieldnames: ", string::concatWithDelimiter(list::take(5, L1), " "), " not in ", Table, "\n"),
            fail
        end if,
        L11 = [")"|L2],
        !,
        logStream:write("  parsed primary slice for ",Table,"\n"),

        temp_slice_def_List := list::append(temp_slice_def_List, [tuple(Table, Primary_Other, SliceName, FNL)]),
        last_parse_succes(L2, " primary slice for ", Table, " parsed").
    parse_table_extendedinfo_dt([Slice_Or_Label | L1],Table,_,_) = L2 :-
        list::isMember(Slice_Or_Label, ["label","shortlabel"]),
        !,
        L2  = parse_fieldexpr_or_fieldexprlist_dt(L1, FEL),
        logStream:write("  parsed ", Slice_Or_Label, " for ",Table,"\n"),
        if Slice_Or_Label = "label" then
            temp_label := tuple(Table, FEL)
        else
            temp_shortlabel := tuple(Table, FEL)
        end if,
        last_parse_succes(L1, Slice_Or_Label, " for ", Table, " parsed").
    parse_table_extendedinfo_dt(["defaultfields","("|L1],Table,FDL, VFDL) = L2 :-
        if L11 = parse_fieldnamelist_dt(L1,list::append(FDL, VFDL),FNL) then
        else
            logStream:write("  defaultfields :problems parsing fieldnames: ", string::concatWithDelimiter(list::take(5, L1), ","), " not in ", Table, "\n"),
            fail
        end if,
        L11 = [")"|L2],
        logStream:write("  parsed defaultfields for ",Table,"\n"),
        temp_defaultfields := tuple(Table, FNL),
        last_parse_succes(L2, "defaultfields", " for ", Table, " parsed").


clauses
    parse_foreign_type("key", key) :- !.
    parse_foreign_type("relation1n", relation1n) :- !.
    parse_foreign_type("relation101", relation101) :- !.

class predicates
  parse_fieldname_list1 : (string* , string*,fieldDef_List, field_List) multi (i,o,i,o).
clauses
parse_fieldname_list([FN|Tl1],Tl2,FDL, [FI_0 +1|FL]) :-
        list::memberindex_nd(FD, FI_0, FDL),
        FN = getFieldName(FD),
        parse_fieldname_list1(Tl1,Tl2,FDL, FL),
        !.

  parse_fieldname_list1([","|Tl1],Tl2,FDL, FL) :-
          parse_fieldname_list(Tl1,Tl2,FDL, FL).
  parse_fieldname_list1(Tl,Tl,_, []).

class predicates
  parse_fieldnameintv_list1 : ( string*, string*,fieldDef_List, fieldIntv_List) multi (i,o,i,o).
clauses
parse_fieldnameintv_list([FN1,"-",FN2|Tl1],Tl2,FDL, [fieldintv(FI1_0+1, FI2_0+1)|FL]) :-
        list::memberIndex_nd(FD1,FI1_0,FDL),
        FN1 = getFieldName(FD1),
        list::memberindex_nd(FD2,FI2_0,FDL),
        FN2 = getFieldName(FD2),
        parse_fieldnameintv_list1(Tl1,Tl2,FDL, FL),!.
parse_fieldnameintv_list([FN|Tl1],Tl2,FDL, [fieldeq(FI_0+1)|FL]) :-
        list::memberindex_nd(FD,FI_0, FDL),
        FN = getFieldName(FD),
        parse_fieldnameintv_list1(Tl1,Tl2,FDL, FL),!.

  parse_fieldnameintv_list1([","|Tl1],Tl2,FDL, FL) :-
          parse_fieldnameintv_list(Tl1,Tl2,FDL, FL).
  parse_fieldnameintv_list1(Tl,Tl,_, []).

  class predicates
    parse_value_dt : (string) -> valuetype determ.

  clauses

parse_type_dt(ST, T) :-
  !,
  T = parse_value_dt(ST).

clauses
  parse_value_dt(ST) = integers :-
    list::isMember(ST,["integers","integer"]),
    !.
  parse_value_dt(ST) = reals    :-
    list::isMember(ST,["real"]),
    !.
  parse_value_dt(ST) = strings  :-
    list::isMember(ST,["strings","string"]),
    !.
  parse_value_dt(ST) = binaries   :-
    list::isMember(ST,["binaries","bin","binary","b","raw"]),
    !.
  parse_value_dt(ST) = ulongs   :-
    list::isMember(ST,["ulongs","ulong","ul"]),
    !.
  parse_value_dt(ST) = nulls   :-
    list::isMember(ST,["nulls","null","void"]),
    !.
  parse_value_dt(ST) = datetime    :-
    list::isMember(ST,["datetime"]),
    !.

% Index ------------------------------------------------------------
parse_index(["index",Index,"on",Table,"is"|_],_) :-
        Table1 = tablename_dt(strVal(Table)),
	not(_ = fielddef_dt(Table1,_)),
  	!,
	file5x::write("Undefined table ",Table," in index definition of index ",Index,"\n"),
	fail.
parse_index(["index",Index,"on",Table,"is", "fields"|Tl],Tl4) :-
	strVal(Index,Index1),
	Table1 = tablename_dt(strVal(Table)),
	FDL = fielddef_dt(Table1,_),
	parse_indexfields_dt(Table1, Tl,L3,FDL, IFDL),
	L3 = ["finish","index"|Tl4],!,
	assert(index_def(Table1,Index1,false, IFDL)).
parse_index(["index",Index|_],_) :-
        file5x::write("Syntax error in index definition for index ",Index,"\n"),
        fail.
/* databaseindex*/
% Index ------------------------------------------------------------
parse_index(["databaseindex",Index,"on",Table,"is"|_],_) :-
        Table1 = tablename_dt(strVal(Table)),
	not(_ = tablename_dt(Table1)),
	!,
	file5x::write("Undefined table ",Table," in index definition of databaseindex ",Index,"\n"),
	fail.
parse_index(["databaseindex" | LUniq],Tl4) :- % on table
        if LUniq = ["unique", Index|T0] then
            UniqueIndex = true
        else
            UniqueIndex = false,
            LUniq = [Index|T0]
        end if,
        T00 = parse_comments(T0, "", CommentList),
        T00 = ["on",Table,"is"|T1],
	strVal(Index,Index1),
	Table1 = tablename_dt(strVal(Table)),
	FDL = fielddef_dt(Table1,_),
	T1 = ["fields"|Tl2],
	parse_indexfields_dt(Table1, Tl2,L3,FDL, IFDL),
	L3 = ["finish","databaseindex"|Tl4],!,
    FieldNames= [FN|| indexfield(_, FN,_,_) = list::getMember_nd(IFDL)],
	assert(databaseindex_def(Table1,Index1, CommentList, false, UniqueIndex, FieldNames)).
parse_index(["databaseindex"| LUniq],Tl4) :-  % on system table
        if LUniq = ["unique", Index|T0] then
            UniqueIndex = true
        else
            UniqueIndex = false,
            LUniq = [Index|T0]
        end if,
        T00 = parse_object_comments(T0, "", CommentList),
        T00 = ["on",Table,"is"|T1],
	strVal(Index,Index1),
	Table1 = tablename_dt(strVal(Table)),
	FDL = fielddef_dt(Table1,_),
	T1 = ["fields"|Tl2],
	parse_indexfields_dt(Table1, Tl2,L3,FDL, IFDL),
	L3 = ["finish","databaseindex"|Tl4],!,
    FieldNames= [FN|| indexfield(_, FN,_,_) = list::getMember_nd(IFDL)],
	assert(databaseindex_def(Table1,Index1, CommentList, false, UniqueIndex, FieldNames)).
parse_index(["databaseindex",Index|_],_) :-
        file5x::write("Syntax error in index definition for databaseindex ",Index,"\n"),
        fail.

class predicates
    add_enum_element_dt: (string EnumName, string EnumField, integer EnumValue, string EnumLangKey, boolean Hide, string EnumComment, string* FieldList) determ.


clauses
    parse_enum_dt(["enum", Name, "finish", "enum" | Rest], Rest) :-
        last_parse_succes(Rest, "Enum ", Name, " parsed"),
        !.
    parse_enum_dt(["enum", EnumName | T0], NewRest) :-
        T00 = parse_comments(T0, "", CommentList),
        not(CommentList = []),
        !,
        assert(enum_def(EnumName, [], [], CommentList)),
        parse_enum_dt(["enum", EnumName | T00], NewRest).
    parse_enum_dt(["enum", EnumName, EnumField, EnumValueStr, EnumLangKey | RestWithCommentAndHide], NewRest) :-
        if RestWithCommentAndHide = ["hide" | RestWithComment] then
            Hide = true
        else
            Hide = false,
            RestWithComment = RestWithCommentAndHide
        end if,
        EnumValue = tryToTerm(strVal(EnumValueStr)),
        strVal(EnumLangKey, EnumLangKey1),
        Rest = parse_comments(RestWithComment, "", EnumCommentList),
        delimlist(EnumCommentList,"; ", EnumComment),
        add_enum_element_dt(EnumName, EnumField, EnumValue, EnumLangKey1, Hide, EnumComment, []),
        !,
        parse_enum_dt(["enum", EnumName| Rest], NewRest).
    parse_enum_dt(["enum", EnumName, EnumField], _) :-
            file5x::write("Syntax error in enumdefinition ",EnumName, EnumField,"\n"),
            fail.
class predicates
    parse_enumtable_dt : (string*) -> string*  determ.
clauses
    parse_enumtable_dt(["enumtable", Name, "finish", "enumtable" | Rest]) = Rest :-
        last_parse_succes(Rest, "EnumTable ", Name, " parsed"),
        !.
    parse_enumtable_dt(["enumtable", EnumName | T0]) = NewRest :-
        T00 = parse_comments(T0, "", CommentList),
        not(CommentList = []),
        !,
        assert(enum_def(EnumName, [], [], CommentList)),
        NewRest = parse_enumtable_dt(["enumtable", EnumName | T00]).
    parse_enumtable_dt(["enumtable", EnumName, "fields", "(",")" | T0]) = NewRest :-
        !,
        NewRest = parse_enumtable_dt(["enumtable", EnumName | T0]).
    parse_enumtable_dt(["enumtable", EnumName, "fields", "(", FieldName, ":", MetaType | T0]) = NewRest :-
        retract(enum_def(EnumName, FDL, [], CommentList)),
        !,
        assert(enum_def(EnumName, list::append(FDL, [tuple(FieldName, strVal(MetaType))]), [], CommentList)),
        NewRest = parse_enumtable_dt(["enumtable", EnumName,  "fields", "("  | T0]).
    parse_enumtable_dt(["enumtable", EnumName, EnumField, EnumValueStr, EnumLangKey | RestWithCommentAndHide]) = NewRest :-
        enum_def(EnumName, FDL, _, _),
        if RestWithCommentAndHide = ["hide" | RestWithFieldsAndComment] then
            Hide = true
        else
            Hide = false,
            RestWithFieldsAndComment = RestWithCommentAndHide
        end if,
        EnumValue = tryToTerm(strVal(EnumValueStr)),
        strVal(EnumLangKey, EnumLangKey1),
        list::split(list::length(FDL), RestWithFieldsAndComment, FieldLIst, RestWithComment),
        Rest = parse_comments(RestWithComment, "", EnumCommentList),
        delimlist(EnumCommentList,"; ", EnumComment),
        add_enum_element_dt(EnumName, EnumField, EnumValue, EnumLangKey1, Hide, EnumComment, FieldList),
        !,
        NewRest = parse_enumtable_dt(["enumtable", EnumName| Rest]).
    parse_enumtable_dt(["enumtable", EnumName, EnumField]) = _ :-
            file5x::write("Syntax error in enumtable definition ",EnumName, EnumField,"\n"),
            fail.

/*
<DomainFunctor> ::= <functorname> <DomainField>*
<DomainField> ::= <fieldname> <valuetype>
<Domain> ::= domain <domainname>
    (<DomainFunctor> ";" )*
finish domain
*/
clauses
parse_domain_dt(["domain", DomainName, DatabaseFieldSizeStr, Automatic_manual | Rest], RestOut) :-
    !,
    if  Automatic_manual = "manual"  then
        Manual = true
    else
        if Automatic_manual = "automatic" then
            Manual = false
        else
            file5x::write("Enum in optional enum domain does not exists: ", [DomainName, DatabaseFieldSizeStr, Automatic_manual | list::take(3,Rest)], "\n"),
            fail
        end if
    end if,
    if  Rest = ["default", DefaultString | Rest3] then
        Default = some(strVal(DefaultString))
    else
        Default = core::none,
        Rest3 = Rest
    end if,
    Rest3 = [Optional_External , ExternalDomainNameOrEnum0  | Rest4],
    ExternalDomainNameOrEnum = strVal(ExternalDomainNameOrEnum0),
    if Optional_External = "optional" then
        if enum_def(ExternalDomainNameOrEnum,_, _,_) then
        else
            file5x::write("Enum in optional enum domain does not exists: ", ExternalDomainNameOrEnum, ": ",list::take(3,Rest), "\n"),
            fail
        end if,
        DomainDef = optional(ExternalDomainNameOrEnum)
    else
        Optional_External == "external",
        if string::splitStringBySeparators(ExternalDomainNameOrEnum, "=", QualifiedDomainName,  _, PrologCodingName) then
            DomainDef = external(QualifiedDomainName,  PrologCodingName)
        else
            DomainDef = external(ExternalDomainNameOrEnum,  "")
        end if
    end if,
    Rest5 = parse_comments(Rest4, "domain", CommentList),
    if ["finish", "domain" | RestOut] = Rest5 then
    else
        file5x::write("Syntax error in domaindefinition ",DomainName, " error finish domains expected", Rest5, "\n"),
        fail
    end if,
    if DatabaseFieldSize = tryToTerm(integer, DatabaseFieldSizeStr) then
    else
        file5x::write("Syntax error in domaindefinition - ",DomainName, " error in size ", DatabaseFieldSizeStr, "\n"),
        fail
    end if,
    assert(domain_def(strVal(DomainName), DatabaseFieldSize, Manual, DomainDef, Default, CommentList)).

clauses
   add_enum_element_dt(EnumName, EnumField, EnumValue, EnumLangKey, Hide, EnumComment, FieldList) :-
        retract(enum_def(EnumName,  FDList, EE_List, CommentList)),
        !,
        NewEE_List= list::append(EE_list, [ee(EnumField, EnumValue, EnumLangKey, Hide, EnumComment, FieldList)]),
        assert(enum_def(EnumName, FDList, NewEE_List, CommentList)).
    add_enum_element_dt(EnumName, _,_,_,_,_,_) :-
        file5x::write("Syntax(type) error in enum - enum ", EnumName, " does not exists"),
        fail.

clauses
    parse_procedure (["procedure", DatabaseType, ProcedureName, "is" | T1], T2) :-
        T2 = parse_any_def("procedure", core::none, T1, ProcedureDef),
        assert(procedure_def(DatabaseType, ProcedureName,  ProcedureDef)).

class predicates
    parse_trigger:(string* TokenList) -> string* RestTokenList determ.
clauses
    parse_trigger (["trigger", DatabaseType, TableName, TypeStr, "is" | T1]) = T2:-
        Type = tryToTerm(triggerType,TypeStr),
        _ = tablename_dt(TableName),
        T2 = parse_any_def("trigger", core::none, T1, TriggerDef),
        TriggerName = string::format("trg_%s_%.1s", TableName, toString(Type)),
        assert(trigger_def(DatabaseType, TriggerName, TableName, Type, TriggerDef)).

clauses
    parse_dbtype (["dbtype", DatabaseType, DbTypeName, "is" | T1], T2) :-
        T2 = parse_any_def("dbtype", core::none, T1, DbTypeDef),
        assert(dbtype_def(DatabaseType, DbTypeName,  DbTypeDef)).

clauses
    parse_initialize (["initialize", DatabaseType, InitializeName, "is" | T1], T2) :-
        T2 = parse_any_def("initialize", core::none, T1, InitializeDef),
        assert(initialize_def(DatabaseType, InitializeName,  InitializeDef)).

clauses
    parse_any_def(Token, OptList, ["finish", Token | T], Result) = T :-
        !,
        Result = if OptList = some(List) then string::concatWithDelimiter(List, " ") else "" end if.
    parse_any_def(Token, core::none, [H| T1], S) = T3 :-
        !,
        T3 = parse_any_def(Token, some([H]), T1, S).
    parse_any_def(Token, some(List), [H| T1], S) = T3 :-
        T3 = parse_any_def(Token, some(list::append(List, [H])), T1, S).

clauses
    parse_sequence(["sequence"|L], T) :-
        !,
        L1 = parse_scope_dt(L, ScopeList),
        last_parse_succes(L1, "sequence ScopeList parsed"),
        L1 == [Sequence | Rest],
        if Rest = ["manual", "string"| NewRest] then
            Manual = stringType
        elseif Rest = ["manual"| NewRest] then
            Manual = integerType
        else
            NewRest = Rest,
            Manual = oldStyle
        end if,
        if NewRest = ["start", "with",  StartWithStr | NewXRest] then
            StartWith = toTerm(integer, StartWithStr)
        else
            NewXRest = NewRest,
            StartWith = 3600
        end if,
        if NewXRest = ["times", FactorStr | NewNewRest] then
        else
            NewNewRest = NewXRest,
            FactorStr = "1"
        end if,
        if Factor =tryToTerm(integer, FactorStr) and Factor > 0 and Factor < 1000 then
        else
            Factor = 1
        end if,
        if NewNewRest = ["cache", CacheStr | NewNewRest2] then
        else
            NewNewRest2 = NewNewRest,
            CacheStr = "1"
        end if,
        if Cache =tryToTerm(integer, CacheStr) and Cache > 0 and Cache< 1000 then
        else
            Cache = 1
        end if,
        NewNewRest2 = ["finish","sequence" | T],
        !,
        assert(sequence_def(strVal(Sequence), ScopeList, Manual, StartWith, Factor, Cache)),
        last_parse_succes(T, "Sequence ", Sequence, " parsed").

class predicates
  parse_interfacefield : (string*,string*, fieldDef_List,string FieldName) determ(i,o,i,o).

clauses
  parse_interfacefield([","|L1], L2, FDL, FN) :-
    !,
    parse_interfacefield(L1, L2, FDL, FN).
  parse_interfacefield([Name, "as", Value| L2], L2, _FDL, NameVal) :-
    strVal(Name,Name1),
    !,
    strVal(Value,Value1),
   NameVal = string::format("% as %", Value1, Name1).
  parse_interfacefield([Name | L2], L2, FDL, Name) :-
    strVal(Name,Name1),
    tryGetFieldByName(Name1,FDL,_, _),
    !.


clauses
parse_interfacefields(Tl1,Tl3,FDL, [Fdn|FLN]) :-
        parse_interfacefield(Tl1,Tl2,FDL, Fdn),
        !,
        parse_interfacefields(Tl2,Tl3,FDL, FLN).
parse_interfacefields(Tl1,Tl1,_, []).

class predicates
  parse_indexfields1 : (string Table,  string* TokenListIn, string* TokenListout [out],fieldDef_List, indexFieldDef*[out]).
  parse_indexfield_dt : ( string Table, string* TopenListIn, string* TokenListOut  [out],fieldDef_List, indexFieldDef [out])   determ.
clauses
parse_indexfields_dt(Table,  Tl1,Tl3,FDL, [IFD|IFDL]) :-
        parse_indexfield_dt(Table, Tl1,Tl2,FDL, IFD),
        parse_indexfields1(Table, Tl2,Tl3,FDL, IFDL).

clauses
    parse_indexfields1(Table, [","|L1],L3,FDL, IFDL) :-
        parse_indexfields_dt(Table, L1,L3,FDL, IFDL),
        !.
    parse_indexfields1(_, L,L,_, []).

clauses
  % Index with given sufficient length
  parse_indexfield_dt(_, [Name|L],L,_, indexfield(1,Name1, 0,true)) :-
	  strVal(Name,Name1),
	  list::isMember(Name1, ["pdcsession","pdcdeleted","pdclasttrans"]),
	  !.
  parse_indexfield_dt(_, [Name|L],L,FDL, indexfield(N,Name1, MaxLen, true)) :-
        tryGetFieldByName(strVal(Name),FDL, N, Name1),
        !,
        getFieldInfo(_,_,MaxLen,FDL,N).
  parse_indexfield_dt(Table, [Name|_],_, _,_) :-
        file5x::write("Syntax error in index definition for ", Table, " field ", Name, " not found\n"),
        fail.


% write_tokenlist  ------------------------------------------------------------------
class facts
    charsOnLine : integer := 0.
clauses
 write_tokenlist(L) :-
    charsOnLine := 0,
    foreach T = list::getMember_nd(L) do
        if string5x::frontchar(T,'{',_) and string::tryFront(T, 21, Front, _) then
            file5x::write(Front, "...}"),
            charsOnLine := charsOnLine + 24
        else
            file5x::write(T, " "),
            charsOnLine := charsOnLine + string::length(T)+1
        end if,
        if charsOnLine > line_length then
            file5x::nl,
            charsOnLine := 0
        end if
    end foreach.

% CONSTANTS_GENERATE --------------------------------------------------------------
class predicates
  table_constant_generate : (outputStream, table, string ObjectName, string Responsible, string* LockList, string* SliceList, perspectiveSlice* RealSliceListList, commonProperty_List) -> tuple{string TableName,  string IndexName, boolean PrimaryIndex_, string OrderBy_}*.
  object_constant_generate : (outputStream, string ObjectName, fieldDef* FDL, fieldDef* VFDL, string Responsible, commonProperty_List).
  field_constants_generate : (outputStream, boolean CommentOnly, table, integer TableNumber, fieldDef_List FDL, fieldDef_List VFDL,  string Type, string Dot).
  field_default_constants_generate : (outputStream, boolean CommentOnly, table, fieldDef_List).
  field_length_constants_generate : (outputStream, boolean CommentOnly, table, fieldDef_List).
  enum_elem_generate : (outputStream, enumElement*).
  enum_predicate_generate : (outputStream, string EnumName, tuple{string FieldName, string MetaType}*).
  enum_code_getEnum : (string EnumName,  tuple{string FieldName, string MetaType}*).
  enum_code_getEnumBottom : ()  procedure().
  enum_code_enum : (string EnumName, tuple{string FieldName, string MetaType}*, enumElement*, string* COmmentList).

clauses
  enum_elem_generate(Out, [ee(P, I, L, Hide, C, VL)]) :-
    !,
    HideStr = if Hide = true then " hide" else "" end if,
    PS = string::concat(P, "."),
    FP = string::format("%-15s", PS),
    Out:write("        ", FP, "  /* ",  I, "  ", L,HideStr, " ", C, " ", string::concatWithDelimiter(VL, "; "), "*/\n").
  enum_elem_generate(Out, [ee(P, I, L, Hide, C, VL) | T]) :-
    !,
    HideStr = if Hide = true then " hide" else "" end if,
    PS = string::concat(P, ";"),
    FP = string::format("%-15s", PS),
    Out:write("        ", FP, "  /* ", I, "  ", L, HideStr, " ", C, " ", string::concatWithDelimiter(VL, "; "),  "*/\n"),
    enum_elem_generate(Out, T).
  enum_elem_generate(_, _).

clauses
    enum_predicate_generate(Out, EnumName, FDList) :-
        EnumNameIC = initCap(EnumName),
        Out:write("    tryTo", EnumNameIC,":(integer) -> ",EnumName," determ [used].\n"),
        Out:write("    to", EnumNameIC,":(integer) -> ",EnumName," [used].\n"),
        Out:write("    ", EnumName,"Text:(", EnumName, ") -> string LangKey [used].\n"),
        Out:write("    ", EnumName,"ToInteger:(", EnumName, ") -> integer [used].\n"),
        if FDList<> [] then
            Out:write("    tryGet", initCap(EnumName),":(", EnumName, ") -> tuple{",string::concatWithDelimiter([string::write(Mt, " ", initCap(FN))|| tuple(FN, MT) in FDList],","),"} determ [used].\n")
        end if.

clauses
    enum_code_getEnum(Enum, FDList) :-
        if FDList = [] then
            FDLExtra = ""
        else
            FDLExtra = string::write(", ", string::concatWithDelimiter(["_"|| _ in FDList], ", "))
        end if,
        file5x::write("    getEnum_nd(DomainName, DbValue, strings::toStringNoEmptyParenthesis(Term), Text, lang::getText(Text), Hide) :-\n"),
        file5x::write("        string::equalIgnoreCase(DomainName, \"", Enum, "\"),\n"),
        file5x::write("        !,\n"),
        file5x::write("        ", Enum, "_fact(Term, DbValue, Text,  Hide",FDLExtra,").\n").

clauses
enum_code_getEnumBottom() :-
  file5x::write("    getEnum_nd(DomainName,_,_, _,_,_) :-\n"),
  file5x::write("        exception::raise_error(\"Enumeration name unknown! \",DomainName).\n").

clauses
  enum_code_enum(EnumName, FDList,  EEList, _) :-
    if FDList=[] then
        FDListStr = ""
    else
        FDListStr =  string::write(", ",string::concatWithDelimiter([string::write(Mt, " ", initCap(FN))|| tuple(FN, MT) in FDList],","))
    end if,
    file5x::write("/* ", EnumName, " */\nclass facts\n"),
    file5x::write("    ", EnumName, "_fact:(", EnumName, ", integer DBValue, string LangKey, boolean Hide", FDListStr,").\n"),
    file5x::write("clauses\n"),
    EE = list::getMember_nd(EEList),
      EE = ee(Term, DBValue, Text, Hide, Comment, ValueList),
      CComment = string::concat(" % ", Comment),
      if Comment = "" then
        XComment = ""
    else
        XComment = CComment
    end if,
    if ValueList=[] then
        ValueListStr=""
    else
        ValueListStr = string::write(", ", string::concatWithDelimiter(ValueList, ", "))
    end if,
      file5x::write("    ", EnumName, "_fact(", Term, ", ", DbValue,", \"", Text, "\", ", Hide, ValueListStr, ").", XComment, "\n"),
      fail.
  enum_code_enum(EnumName, FDList,_, _) :-
    if FDList = [] then
        FDLExtra = ""
    else
        FDLExtra = string::write(", ", string::concatWithDelimiter(["_"|| _ in FDList], ", "))
    end if,
    EnumNameIC = initCap(EnumName),
    file5x::nl,
    file5x::write("clauses\n"),
    file5x::write("    tryTo", EnumNameIC, "(DBValue) = Term :-\n"),
    file5x::write("        ", EnumName, "_fact(Term, DBValue, _,_",FDLExtra,"),\n"),
    file5x::write("        !.\n"),

    file5x::write("clauses\n"),
    file5x::write("    to", EnumNameIC, "(DBValue) = Term :-\n"),
    file5x::write("        Term = tryTo", EnumNameIC, "(DBValue),\n"),
    file5x::write("        !.\n"),
    file5x::write("    to", EnumNameIC, "(DBValue) = Term :-\n"),
    file5x::write("        DefaultValue = tryGetDefaultEnumValue(", lowerCap(EnumName), "EnumMetaType,  DBValue),\n"),
    file5x::write("        Term = tryTo", EnumNameIC, "(DefaultValue),\n"),
    file5x::write("        !.\n"),
    file5x::write("    to", EnumNameIC, "(DBValue) = _ :-\n"),
    file5x::write("        exception::raise_error(\"DBValue \", DBValue, \" doesnt have a matching functor\").\n\n"),

    file5x::write("clauses\n"),
    file5x::write("    ", EnumName, "Text(Term) =  lang::getText(Text) :-\n"),
    file5x::write("        ", EnumName, "_fact(Term, _, Text,_",FDLExtra,"),\n"),
    file5x::write("        !.\n"),
    file5x::write("    ", EnumName, "Text(Term) =  _ :-\n"),
    file5x::write("        exception::raise_error(\"Term \", Term, \" is missing from the fact\").\n\n"),

    file5x::write("clauses\n"),
    file5x::write("    ", EnumName, "ToInteger(Term) =  DBValue :-\n"),
    file5x::write("        ", EnumName, "_fact(Term, DBValue, _,_",FDLExtra,"),\n"),
    file5x::write("        !.\n"),
    file5x::write("    ", EnumName, "ToInteger(Term) =  _ :-\n"),
    file5x::write("        exception::raise_error(\"Term \", Term, \" is missing from the fact\").\n\n"),
    if FDList<>[] then
        Arg = string::concatWithDelimiter([string::write("A", I) || list::memberIndex_nd(_,I, FDList)], ", "),
        file5x::write("clauses\n"),
        file5x::write("    tryGet", initCap(EnumName), "(Term) =  tuple(",Arg,") :-\n"),
        file5x::write("        ", EnumName, "_fact(Term, _, _,_, ", Arg, "),\n"),
        file5x::write("        !.\n")
    end if.


clauses
    code_generate("") :-
        !.
    code_generate(_) :-
        l_make_writable("generatepro.txt"),
        file5x::openwrite(fileSelector::out,"generatepro.txt"),
        file5x::writedevice(fileSelector::out),
        %  file5x::write("implement staffrel\n    open core\n\n", generated_section_indicator, " ", nowStr()," by ", getWindowsUserStr(), "\nclauses\n"),
        file5x::write("implement staffrel\n    open core\n\n", generated_section_indicator, " ", " by ",  "\n"),

        SequenceList = list::sort([tuple(Sequence, SeqValueType) || sequence_def(Sequence, _, SeqValueType,_,_,_), not(SeqValueType = oldStyle)]),
        foreach tuple(Sequence, ValueType) in SequenceList do
            file5x::write("clauses\n    get", initCap(Sequence),"() = numbering_get"),
            if ValueType = stringType then
                file5x::write("_string")
            end if,
            file5x::write("(\"", string::toLowerCase(Sequence), "\").\n\n")
        end foreach,

        enum_def(Enum, FDL, _,_),
            enum_code_getEnum(Enum, FDL),
        fail.
    code_generate(_) :-
        enum_code_getEnumBottom(),
        file5x::nl,
        enum_def(Enum, FDList, EEList, CommentList),
            enum_code_enum(Enum,  FDList, EEList, CommentList),
            fail.
    code_generate(_) :-
        file5x::write("\nclauses\n"),
        foreach domain_def(DomainName,  _, _, optional(Enum), _,_) do
            file5x::write("    toTermOptInteger_OptEnumDomain(\"", string::toLowerCase(Enum),"\", OptStr) = OptInteger :-\n        !,\n        OptEnum = toTerm", initCap(DomainName),"(OptStr),\n        if some(Enum) = OptEnum then\n            OptInteger = core::some(",lowerCap(Enum), "ToInteger(Enum))\n        else\n           OptInteger = core::none\n        end if.\n")
        end foreach,
        file5x::write("    toTermOptInteger_OptEnumDomain(EnumName, OptStr) = _ :-\n       exception::raise_error(\"Enum doesnt have conversion: \", EnumName, \" : \", OptStr).\n\n"),

        file5x::write("\nclauses\n"),
        foreach domain_def( _, _, _, optional(Enum), _,_) do
            file5x::write("    toStrOptInteger_OptEnumDomain(\"", string::toLowerCase(Enum),"\", OptInteger) = Str :-\n        !,\n        if OptInteger = some(EnumId) then\n            Str = toString(core::some(to", initCap(Enum),"(EnumId)))\n        else\n            Str = strings::toStringNoEmptyParenthesis(core::none)\n        end if.\n\n")
        end foreach,
        file5x::write("    toStrOptInteger_OptEnumDomain(EnumName, OptInteger) = _ :-\n       exception::raise_error(\"Enum doesnt have conversion: \", EnumName, \" : \", OptInteger).\n\n"),


        file5x::write("\n% optional enum\nclass facts\n    optional_enum_fact:(string Domain, string Enum).\n\nclauses\n"),
        foreach domain_def(DomainName, _, _, optional(Enum), _,_) do
            file5x::write("    optional_enum_fact(\"", string::toLowerCase(DomainName),"\",\"", string::toLowerCase(Enum),"\").\n")
        end foreach,
        file5x::write("\nclauses\n    optional_enum_nd(Domain, Enum) :-\n        optional_enum_fact(Domain, Enum).\n\n"),
        fail.
    code_generate(_) :-
        file5x::write("clauses\n"),
        foreach domain_def(DomainName, _, Manuel, DomainCode, OptDomainDefault,_) do
            if DomainCode = external(DomainNameStr, _) and Pos = string::search(DomainNameStr, "::") then
                AsComment = true,
                string::front(DomainNameStr, Pos+2, ClassPrefix, _)
            elseif DomainCode = optional(_) then
                AsComment = false,
                ClassPrefix = ""
            else
                AsComment = false,
                ClassPrefix = ""
            end if,
            if AsComment = true then
                file5x::write("/*\n")
            end if,
            if some(DomainDefault) = OptDomainDefault then
                if  DomainDefault = "[]" then
                    file5x::write("    toTerm",initCap(DomainName),"(\"\")  = [] :-\n        !.\n")
                else
                    file5x::write("    toTerm",initCap(DomainName),"(\"\")  = ", ClassPrefix, DomainDefault, " :-\n        !.\n")
                end if
            end if,
            file5x::write("    toTerm",initCap(DomainName),"(Str)  =  "),
            if Manuel = true then
                file5x::write("toTerm",initCap(DomainName),"_inner(Str).\n\n")
            else
                file5x::write("toTerm(Str).\n\n")
            end if,
            if AsComment = true then
                file5x::write("*/\n")
            end if
        end foreach,
        file5x::write("\n"),
        fail.
    code_generate(_) :-
        file5x::write("clauses\n"),
        EnumListList1 = [ Enum0 || table_def(_,_,_,_,_,_,_,_,_,_, FDL,_), FD = list::getMember_nd(FDL), if dbtools::list(X) = dbtools::getMetaValueType(FD) then elseif dbtools::set(X) = dbtools::getMetaValueType(FD) then else fail end if, dbtools::enum(Enum0) = X ],
        EnumListList2 = [ Enum02 || table_def(_,_,_,_,_,_,_,_,_,_, _,VFDL), VFD = list::getMember_nd(VFDL), if dbtools::list(VX) = dbtools::getMetaValueType(VFD) then elseif dbtools::set(VX) = dbtools::getMetaValueType(VFD) then else fail end if, dbtools::enum(Enum02) = VX],
        foreach Enum = list::getMember_nd(list::removeDuplicates(list::append(EnumListList1, EnumListList2))) do
            file5x::write("    toTerm", initCap(Enum),"List(Str)  = ", initCap(Enum), "List :-\n"),
            file5x::write("        IntegerList = toTerm(integer*, Str),\n"),
            file5x::write("        ", initCap(Enum), "List = [E || I in IntegerList, E = to", initCap(Enum), "(I)].\n")
        end foreach,
        file5x::write("\n"),
        fail.
    code_generate(FN) :-
        file5x::write("\nend implement staffrel\n"),
        file5x::closefile(fileSelector::out),
        file5x::writedevice(fileSelector::stdout),

        Src = stripTrailingSpaces(file::readString("generatepro.txt",_)),

        fileGenerator::updateFile(Src, FN, 0).


class predicates
  enum_code_csharp : (outputStream, string EnumName, enumElement*, string* COmmentList) .
  getEnumIcElemIc : (string EnumName, enumElement*) -> string* determ.

  csharpEnumName:(string Enumname) -> string InitCapWith1EnumSuffix.
clauses
    csharpEnumName(Enumname) = InitCapWith1EnumSuffix :-
        string::hasSuffix(string::toLowerCase(Enumname), "enum", _),
        !,
        InitCapWith1EnumSuffix = initCap(Enumname).
    csharpEnumName(Enumname) = string::concat(initCap(Enumname), "Enum").

clauses
  getEnumIcElemIc(_, []) = [] :-
    !.
  getEnumIcElemIc(EnumName, [H | T]) = [H1 | T1] :-
    H = ee(Term, _,_,_,_,_),
    TermIC = initCap(Term),
    H1 = string::concat(csharpEnumName(EnumName),".", TermIc),
    T1 = getEnumIcElemIc(EnumName, T).
clauses
  enum_code_csharp(Out, EnumName, EnumElementList, CommentList) :-
    delimlist(CommentList,"\n   /// ", CommentListStr),
    Out:write("   /// <summary>\n"),
    Out:write("   /// ", CommentListStr, "\n"),
    Out:write("   /// </summary>\n"),
    Out:write("   public enum ", csharpEnumName(EnumName),"\n"),
    Out:write("   {\n"),
    EE = list::getMember_nd(EnumElementList),
      EE = ee(Term, DBValue, _Text, _, Comment,_),
      TermIc = initCap(Term),
      CComment = string::concat(" // ", Comment),
      XComment = eq_if_then_else(Comment, "", "", CComment),
      Out:write("      ", TermIC, " = ", DBValue,", ", XComment,"\n"),
      fail.
  enum_code_csharp(Out, EnumName, EnumElementList, _) :-
    Out:write("   }\n\n"),
    Out:write("   public static partial class EnumExtensions\n"),
    Out:write("   {\n"),
    Out:write("      public static List<", csharpEnumName(EnumName), "> ", csharpEnumName(EnumName),"s = new List<", csharpEnumName(EnumName),">() { "),
    EnumList = getEnumIcElemIc(EnumName, EnumElementList),
    delimlist(EnumList, ", ", EnumListStr),
    Out:write(EnumListStr," };\n"),
    Out:write("      public static string LanguageKey(this ", csharpEnumName(EnumName)," value)\n"),
    Out:write("      {\n"),
    Out:write("         switch (value)\n"),
    Out:write("         {\n"),
    EE = list::getMember_nd(EnumElementList),
      EE = ee(Term, _, Text, _, Comment,_),
      TermIc = initCap(Term),
      CComment = string::concat(" // ", Comment),
      XComment = eq_if_then_else(Comment, "", "", CComment),
      Out:write("            case ", csharpEnumName(EnumName),".", TermIC, ": return \"", Text, "\";", XComment, "\n"),
      fail.
  enum_code_csharp(Out, _,_,_) :-
    Out:write("            default: return \"@UnknownValue\";\n         }\n      }\n   }\n").

class predicates
    getFieldValueType:(fieldDef, string Remark [out]) ->  string FieldType.
    getFieldValueTypeFromMetatype_dt:(metaValueType, string Remark [out]) ->  string FieldType determ.

clauses
    getFieldValueTypeFromMetatype_dt(MetaType, Remark:value) = Type :-
        %    metaValueType = none;  sortkey; color; number; enum(string EnumName);
        %   domain(string DomainName); list(metaValueType SimpleTypes); localTable(string LocalTableName);
        % float; boolean; localTime;text(integer Length); offset(metaValueOffsetType);
        % fieldreference(string Tablename);
        % basefieldreference(string Basetablename); formula(string PIEGoal) /* has ValueType */.
        Remark  = varm{string}::new(""),
        if MetaType = color then
            Type = "Color"
        elseif MetaType = duration then
            Type = "Duration"
        elseif MetaType = number then
            Type = "Number"
        elseif MetaType = float (_) then
            Type = "Double"
        elseif MetaType = boolean then
            Type = "Boolean"
        elseif MetaType = sortkey then
            Type = "Sortkey"
        elseif MetaType = enum(EnumName) then
            Type = EnumName
        elseif MetaType = domain(DomainName) then
            Type = "Domain",
            Remark:value := DomainName
        elseif MetaType = list(MetaValueType) then
            if Type0 = getFieldValueTypeFromMetatype_dt(MetaValueType, _) then
            else
                Type0 = toString(MetaValueType)
            end if,
            Type = string::concat(Type0 ,"[]"),
            Remark:value := string::concat("list of ", toString(MetaValueType))
        elseif MetaType = set(MetaValueType) then
            if Type0S = getFieldValueTypeFromMetatype_dt(MetaValueType, _) then
            else
                Type0S = toString(MetaValueType)
            end if,
            Type = string::concat(Type0S ,"[]"),
            Remark:value := string::concat("set of ", toString(MetaValueType))
        elseif MetaType = embeddedObjectList(EObjectName) then
            Type = EObjectName,
            Remark:value := "embeddedObjectList"
        elseif MetaType = objectList(ObjectName) then
            Type = ObjectName,
            Remark:value := "objectList"
        elseif MetaType = localTime then
            Type = "DateTime"
        elseif MetaType = text(Len) then
            Type = "String",
            Remark:value := string::format("length: %d", Len)
        elseif MetaType = codetext(Len) then
            Type = "CodeString",
            Remark:value := string::format("length: %d", Len)
        elseif MetaType = code then
            Type = "CodeNumber"
        elseif MetaType = offset(dateoffset) then
            Type = "DateOffset"
        elseif MetaType = offset(dateoffset_end) then
            Type = "DateOffsetEnd",
            Remark:value := "DateOffset but contains an enddate - same display as DateOffset"
        elseif MetaType = offset(minutoffset) then
            Type = "MinutOffset"
        elseif MetaType = offset(minutoffset_end) then
            Type = "MinutOffsetEnd",
            Remark:value := "MinutOffset but contains endtime th x at 00:00 id displayed as th (x-1) at 24:00"
        elseif MetaType = offset(minutoffset_startdate) then
            Type = "MinutOffsetAsDate",
            Remark:value := "MinutOffset but display as date"
        elseif MetaType = offset(minutoffset_enddate) then
            Type = "MinutOffsetEndAsDate",
            Remark:value := "MinutOffsetEnd but display as date"
        elseif MetaType = offset(timeoffset) then
            Type = "TimeOffset",
            Remark:value := "Minutes since 00:00, can be more thant 1440"
        elseif MetaType = offset(timeoffset_end) then
            Type = "TimeOffsetEnd",
            Remark:value := "end field . Minutes since 00:00, can be more thant 1440"
        elseif MetaType = basefieldreference(BaseTableName) then
                Type = "Code",
                Remark:value := string::concat("string[10] reference to basetable  ", BaseTableName)
        else
            fail
        end if.
clauses
    getFieldValueType(FD, Remark:value) = Type :-
        Remark  = varm{string}::new(""),
        MetaType = getMetaValueType(FD),
        ValueType = getValueType(FD),
        if Type = getFieldValueTypeFromMetatype_dt(MetaType, RemarkOut) then
            Remark:value := RemarkOut
        elseif MetaType = fieldreference(TableName) then
            if ValueType = val::strings then
                Type = "StringKey",
                Remark:value := string::concat("reference to ", TableName)
            elseif list::isMember(ValueType, [val::integers]) then
                Type = "IntegerKey",
                Remark:value := string::concat("reference to ", TableName)
            else
                Type = string::concat("unknown key type:", toString(ValueType)),
                Remark:value := string::concat("reference to ", TableName)
            end if
        elseif MetaType = dbtools::none then
            Remark:value := "type computed by ValueType",
            if Type = getFieldSimpleType_dt(ValueType) then
            else
                Type = string::concat("unknown type:", toString(ValueType)),
                Remark:value := "unknown type"
            end if
        else
            exception::raise_error("unhandled metatype: ", MetaType, "; ", FD)
        end if.

class predicates
    getFieldSimpleType_dt:(valueType) ->  string SimpleValue determ.
clauses
    getFieldSimpleType_dt(ValueType) = Type :-
            if ValueType = val::strings then
                Type = "String"
            elseif list::isMember(ValueType, [val::integers]) then
                Type = "Integer"
            elseif ValueType = val::reals then
                Type = "Double"
            elseif ValueType = val::ulongs then
                Type = "Unsigned"
            elseif ValueType = val::datetime then
                Type = "DateTime"
            else
                fail
            end if.

class predicates
    getDefaultValueValue:(fieldDef, boolean InSql) ->  string Value.

clauses
    getDefaultValueValue(FD, false) = FunctorIC :-
        enum(Enum) = getMetaValueType(FD),
        int(EnumId) = getDefaultValue_dt(FD),
        enum_def(Enum, _, EEList, _),
            ee(Functor, DiscreteValue, _,_,_,_) = list::getMember_nd(EEList),
                DiscreteValue = EnumId,
                !,
                FunctorIC = strings::initCap(Functor).
    getDefaultValueValue(FD, false) = "Unknown" :- %
        enum(_) = getMetaValueType(FD),
        !.
    getDefaultValueValue(FD, InSql) = Value :-
        DefaultValue = getDefaultValue_dt(FD),
        !,
        if DefaultValue = str(Str) then
            if InSql = true then
                Value = string::concat("'", Str, "'")
            else
                Value = string::concat("\"", Str, "\"")
            end if
        elseif DefaultValue = int(L) then
            Value = toString(L)
        elseif DefaultValue = uns(L) then
            Value = toString(L)
        elseif DefaultValue = val::real(R) then
            Value = toString(R)
        else
            Value = toString(DefaultValue)
        end if.
    getDefaultValueValue(FD, InSql) = Value :-
        ValueType = getValueType(FD),
        if ValueType = strings then
            if InSql = true then
                Value = "''"
            else
                Value = "\"\""
            end if
        elseif list::isMember(ValueType, [integers,ulongs]) then
            Value = "0"
        elseif ValueType = reals then
            Value = "0.0"
        elseif ValueType = datetime then
            Value = ""
        else
            Value = toString(ValueType)
        end if.

clauses
    code_generate_tablefieldlist("") :-
        !.
    code_generate_tablefieldlist(FN) :-
        FS = outputStream_string::new(),
        FS:write("Table", ";", "FieldName", ";", "Type", ";", "TypeLen", ";", "StringIsNotNull", ";", "TypeRemark", ";", "SimpleType", ";", "OracleType", ";" , "MSSqlServerType", ";" , "Default", ";", "SqlDefault", ";", "SystemTable",";",  "StaffTable",";",  "StaffAdmTable",";",  "IndexPosition","\n"),
        foreach table_def(Table,_,_,_,ScopeList,_,_,_,_,_, FDL,_) and SystemTable=false or system_table_def(Table,_,ScopeList,_,_, FDL) and SystemTable=true do
            if databaseindex_def(Table, _, _, true, true,PrimaryIndexNameList) then
            elseif index_def(Table, _, true,  IFDL) then
                PrimaryIndexNameList = [PN || indexfield(_, PN, _,_) in IFDL]
            else
                PrimaryIndexNameList = []
            end if,
            foreach FD = list::getMember_nd(FDL) do
                Type = getFieldValueType(FD, Remark),
                ValueType = getValueType(FD),
                if ValueType = strings then
                    Len = getIndexLength(FD),
                    if Len = 0 then
                        TypeLen = "Clob"
                    else
                        TypeLen = toString(getIndexLength(FD))
                    end if,
                    if true = getMandatory(FD) then
                        StringIsNotNull = "true"
                    else
                        StringIsNotNull = ""
                    end if
                else
                    StringIsNotNull = "",
                    TypeLen = ""
                end if,
                if SimpleType = getFieldSimpleType_dt(ValueType) then
                else
                    SimpleType = "Unknown"
                end if,
                OracleType = l_format_db_sql_type(oracle_format, Table, FD),
                MSSqlServerType = l_format_db_sql_type(ms_sql_format, Table, FD),
                Default = getDefaultValueValue(FD, false),
                SqlDefault = getDefaultValueValue(FD, true),
                IndexPositionStr = if IndexPosition = list::tryGetIndex(getFieldName(FD), PrimaryIndexNameList) then toString(IndexPosition+1) else "" end if,
                FS:write(Table, ";", getFieldName(FD), ";", Type, ";", TypeLen, ";", StringIsNotNull, ";", Remark, ";", SimpleType, ";", OracleType, ";", MSSqlServerType, ";", Default, ";", SqlDefault, ";", SystemTable, ";", toBoolean(staffScope in ScopeList), ";", toBoolean(staffadmScope in ScopeList),";",IndexPositionStr, "\n")
            end foreach
        end  foreach,
        if  not(file::existExactFile(FN)) or file::readString(FN) <> FS:getString() then
            l_make_writable(FN),
            file::writeStringUtf8_bom(FN, FS:getString())
        end if.

clauses
    code_generate_csharp("") :-
    !.
    code_generate_csharp(FN) :-
        Out = outputStream_string::new(),
        Line1 = string::write("// File generated ", nowStr()," by EpDef/", getWindowsUserStr(), "  -  DO NOT EDIT MANUALLY"),
        Out:write(Line1,"\n"),
        Out:write("using System.Collections.Generic;\n\n"),
        Out:write("namespace DK.PDC.Staff.Utils\n{\n"),
        foreach enum_def(Enum, _, EEList, CommentList) do
            if  dbtools::ee(EEName, _, _,_,_,_) = list::getMember_nd(EEList), string::equalIgnoreCase("undefined", EEName), ! then
                UseEEList = EEList
            else
                ValList = [Val ||dbtools::ee(_, Val,_, _,_,_) = list::getMember_nd(EEList)],
                if list::isMember(-1, ValList) then
                    ValMinimum = list::minimum(ValList) -1,
                    UseEEList = [dbtools::ee("undefined", ValMinimum, "@Undefined", false, string::format("Added by the generator. %d is used because is lower than any other used", ValMinimum),[]) | EEList]
                else
                    UseEEList = [dbtools::ee("undefined", -1, "@Undefined", false,  "Added by the generator",[]) | EEList]
                end if
            end if,
            enum_code_csharp(Out, Enum, UseEEList, CommentList)
        end foreach,
        Out:write("}\n"),
        StrList = string::split_delimiter(file::readString(FN),"\n"),
        if StrList = [_ | Rest] and string::concatWithDelimiter([Line1 | Rest],"\n") = Out:getString() then
            succeed % file is equal
        else
            l_make_writable(FN),
            file::writeStringUtf8_bom(FN, Out:getString())
        end if.



clauses
    code_generate_csharpdb("") :-
        !.
    code_generate_csharpdb(FN) :-
        Out = outputStream_string::new(),
        Line1 = string::write("// File generated ", nowStr()," by EpDef/", getWindowsUserStr(), "  -  DO NOT EDIT MANUALLY"),
        Out:write(Line1,"\n"),
        Out:write("using System;\n\n"),
        Out:write("using DK.PDC.Staff.Utils;\n\n"),
        Out:write("namespace DK.PDC.Staff.Db\n{\n"),
        Out:write("   internal partial class DbConversions\n"),
        Out:write("   {\n"),
        foreach enum_def(EnumName, _,_,_) do
            Out:write("      /// <summary>\n"),
            Out:write("      /// Convert database value to ", csharpEnumName(EnumName),"\n"),
            Out:write("      /// </summary>\n"),
            Out:write("      /// <param name=\"obj\">Object from database</param>\n"),
            Out:write("      /// <returns>converted value</returns>\n"),
            Out:write("      public static ", csharpEnumName(EnumName)," Db", csharpEnumName(EnumName),"(object obj)\n"),
            Out:write("      {\n"),
            Out:write("            if (Convert.IsDBNull(obj))\n"),
            Out:write("            {\n"),
            Out:write("                return ", csharpEnumName(EnumName),".Undefined;\n"),
            Out:write("            }\n"),
            Out:write("            else\n"),
            Out:write("            {\n"),
            Out:write("                return (", csharpEnumName(EnumName),")System.Convert.ToInt32(obj);\n"),
            Out:write("            }\n"),
            Out:write("      }\n"),
            Out:write("      /// <summary>\n"),
            Out:write("      /// Convert ", csharpEnumName(EnumName)," to db-format value\n"),
            Out:write("      /// </summary>\n"),
            Out:write("      /// <param name=\"obj\">", csharpEnumName(EnumName)," from CSharp</param>\n"),
            Out:write("      /// <returns>Converted DB-value</returns>\n"),
            Out:write("      public static long ", csharpEnumName(EnumName),"Db(", csharpEnumName(EnumName)," obj)\n"),
            Out:write("      {\n"),
            Out:write("         return (long)obj;\n"),
            Out:write("      }\n"),
            Out:write("\n")
        end foreach,
        Out:write("   }\n"),
        Out:write("}\n"),
        StrList = string::split_delimiter(file::readString(FN),"\n"),
        if StrList = [_ | Rest] and string::concatWithDelimiter([Line1 | Rest],"\n") = Out:getString() then
            succeed % file is equal
        else
            l_make_writable(FN),
            file::writeStringUtf8_bom(FN, Out:getString())
        end if.

clauses
    domains_generate(FN) :-
        not(FN= ""),
        !,
        Out = outputStream_string::new(),
        version(Version,_),
        Out:write("class staffrel\n  open core, dataModelDomains\n\npredicates\n    tryGetDefaultEnumValue:(datamodelDomains::metavalueType, integer WrongValue) -> integer DefaultValue determ.\n\nconstants\n    version_",string::replaceAll(Version, ".", "_"),": string =\"", Version, "\".\n\n" ),
        foreach tuple(DomainName, CL) in list::sort([tuple(DomainName, CL) || domain_def(DomainName,_,_,_,_, CL)]) do
            Out:write("    ", lowerCap(DomainName), "DomainMetaType : metaValueType = domain(\"", string::toLowerCase(DomainName), "\") [used].  /* ",string::concatWithDelimiter(CL, "; "), " */\n")
        end foreach,

        SequenceList = list::sort([tuple(Sequence, SeqValueType) || sequence_def(Sequence, _, SeqValueType,_,_,_), not(SeqValueType = oldStyle)]),

        foreach tuple(Sequence, SeqValueType) in SequenceList do
            Out:write("    get", initCap(Sequence)," () -> "),
            if SeqValueType = stringType then
                file5x::write("string.\n\n")
            else
                file5x::write("integer.\n\n")
            end if
        end foreach,

        Out:write("predicates\n     optional_enum_nd:(string Domain [out], string Enum [out]) nondeterm.\n"),
        XL = [X || enum_def(X,_,_, _)],
        if not(XL = []) then
            Out:write("\nconstants\n  enumAllList : string* = ", list::removeDuplicates([Enum || enum_def(Enum, _,_,_)])," .\n\n"),
            Out:write("\npredicates\n  getEnum_nd:(string EnumName, integer DbValue [out], string TermName [out], string LanguageKey [out], string Text [out], boolean Hide [out]) nondeterm. /* get Any Domain Encoding*/\n\n"),
            foreach enum_def(Enum, FDList, EEList, CommentList) do
                Out:write("domains\n"),
                foreach  Comment in CommentList do
                        Out:write("        /*", Comment,   " */\n")
                end foreach,
                Out:write("    ", Enum, " = "),
                Out:write("\n"),
                enum_elem_generate(Out, EEList),
                Out:write("\n    ", Enum, "List = ", Enum, "*  [used].\n\n"),
                FunctorList = [Functor0 || ee(Functor0,_,_,_,_,_) in EEList],
                FunctorListShow = [Functor0 || ee(Functor0,_,_,false,_,_) in EEList],
                Out:write("constants\n    ",Enum,"_All : ", Enum, "* = [", string::concatWithDelimiter(FunctorList,", "),"] [used].\n    ", Enum, "EnumMetaType : metaValueType = enum(\"", string::toLowerCase(Enum), "\")  [used].\n\n"),
                if FunctorList <> FunctorListShow then
                    Out:write("constants\n    ",Enum,"_NotHiddenAll : ", Enum, "* = [", string::concatWithDelimiter(FunctorListShow,", "),"]  [used].\n\n")
                end if,
                Out:write("predicates\n"),
                enum_predicate_generate(Out, Enum, FDList),
                Out:nl
            end foreach
        end if,

        Out:write("predicates\n    toTermOptInteger_OptEnumDomain:(string EnumName, string Encoding) -> core::optional{integer EnumCode}.\n\n"),
        Out:write("predicates\n    toStrOptInteger_OptEnumDomain:(string EnumName,core::optional{integer EnumCode}) -> string EnumEncoding.\n\n"),


        foreach domain_def(DomainName, _,  _Manual, DomainDef, _Default, _) do
            if DomainDef = external(UseDomainName, _ ) then
                if _ = string::search(UseDomainName, "::") then
                    AsComment = true
                else
                    AsComment = false
                end if
            elseif DomainDef = optional(EnumName) then
                Out:write("domains\n    ", string::format("opt% = core::optional{%}", initCap(EnumName), lowerCap(EnumName)), ".\n"),
                UseDomainName = string::format("opt%", initCap(EnumName)),
                AsComment = false
            else
                exception::raise_error("logic error")
            end if,
            if AsComment = true then
                Out:write("\n% ")
            else
                Out:write("\npredicates\n")
            end if,
            Out:write("    toTerm",initCap(DomainName), ":(string) -> ", UseDomainName, ".\n\n")
        end foreach,
        Out:write("\n\n"),
        Out:write("\npredicates\n"),
        EnumListList1 = [ Enum0 ||  table_def(_,_,_,_,_,_,_,_,_,_, FDL0,_), FD0 = list::getMember_nd(FDL0), if dbtools::list(dbtools::enum(Enum0)) = dbtools::getMetaValueType(FD0) then elseif dbtools::set(dbtools::enum(Enum0)) = dbtools::getMetaValueType(FD0) then else fail end if],
        EnumListList2 = [ VEnum0 ||  table_def(_,_,_,_,_,_,_,_,_,_, _,VFDL0), VFD0 = list::getMember_nd(VFDL0), if dbtools::list(dbtools::enum(VEnum0)) = dbtools::getMetaValueType(VFD0) then elseif dbtools::set(dbtools::enum(VEnum0)) = dbtools::getMetaValueType(VFD0) then else fail end if ],
        foreach Enum = list::getMember_nd(list::removeDuplicates(list::append(EnumListList1,EnumListList2))) do
            Out:write("    toTerm", initCap(Enum),"List:(string Str)  -> ", lowerCap(Enum), "List.\n\n")
        end foreach,
        Out:write("\n"),
        Out:write("end class staffrel\n"),
        GeneratedFile = stripTrailingSpaces(Out:getString()),
        if file::existExactFile(FN) and GeneratedFile = file::readString(FN, _) then
            console::write("file ", FN, " is not changed\n")
        else
            writeFileIfChanged(FN, GeneratedFile)
        end if.
    domains_generate(_).

class predicates
    stripTrailingSpaces: (string) -> string.
    % remove spaces at end of line
clauses
     stripTrailingSpaces(String) = regEx::replace(String, " *$", "").

constants
    commentLine = "%======================================================================\n".


clauses
    constants_generate(FN) :-
        not(FN= ""),
        version_def(generatorScopeSimpleAdm, Version, Misc),
        !,
        Out = outputStream_string::new(),
        ClassName = lowerCap(filename::getName(FN)),
        Out:write("class ",ClassName,"\n\n"),
        FieldnameMap = list::sort([F|| fieldnamemap_db(F)]),
        if FieldnameMap<> [] then
            Out:write("constants\n    fieldnameMap : string* = ", toString(FieldnameMap),".\n\n")
        end if,
        Out:write("\nconstants\n    name_pdcDeleted = \"pdcdeleted\".\n    name_pdcLasttrans = \"pdclasttrans\".\n    name_pdcSession = \"pdcsession\".\n    pdcFieldnameList : string * = [name_pdcDeleted, name_pdcLasttrans, name_pdcSession].\n\n"),
        ObjectPropertyList = [ tuple(ObjectProperty, OC) || objectproperty_def(ObjectProperty, OC)],
        TableGrouppropertyList = [tuple(TableGroupproperty, TGC) || groupproperty_def(TableGroupproperty, TGC)],
        FieldpropertyList = [ tuple(Fieldproperty, FC) || fieldproperty_def(Fieldproperty, FC)],
        if generatorScope <> staffScope then % version not in datamodel
            Out:write("constants\n    ", string::replaceAll(toString(generatorScope), "scope", "", string::caseInsensitive), "Version : string = \"", Version, "\". % ", Misc, "\n\n")
        else
            Out:write("/* ",Version," - ", Misc," */\n")
        end if,

        Delim = varm{string}::new("\ndomains\n"),
        if perspective_def(_,_) then
            Out:write(Delim:value),
            Delim:value := "",
            Out:write("    perspectiveSliceId = \n        ", string::concatWithDelimiter([string::write(PN, "Perspective  /* ", PC, " */ ") || perspective_def(PN, PC)], ";\n        "), ".\n\n")
        end if,
        Delim:value := "\ndomains\n",
        if fieldconstraint_def(_,_) then
            Out:write(Delim:value),
            Delim:value := "",
            Out:write("    fieldConstraintId = \n        ", string::concatWithDelimiter([string::write(FCN, "Constraint  /* ", FCC, " */ ") || fieldconstraint_def(FCN, FCC)], ";\n        "), ".\n\n")
        end if,
        Out:write(Delim:value, "    databaseSequence = string.\n\n"),

        UsePropertyDomain = varM_boolean::new(false),
        foreach tuple(PropertyDomain, PropertyList) in [tuple("tableProperty", ObjectPropertyList), tuple("tableGroupProperty", TableGrouppropertyList),tuple("fieldProperty", FieldpropertyList)] do
            if not(PropertyList = []) then
                UsePropertyDomain:value := true,
                Out:write("domains\n    ", PropertyDomain, " =\n        ", string::concatWithDelimiter([string::format("%-25s /* %s */", string::concat(PN, "Property", if list::length(PropertyList) = 1 then "()" else "" end if), PC)  || tuple(PN,PC) in PropertyList], ";\n        "), ".\n"),
                Out:write("    ", PropertyDomain, "_List = ", PropertyDomain, "*.\n\n")
            end if
        end foreach,

        Delim:value := "\nconstants\n",
        OrderByTable = varm{tuple{string TableName_, string IndexName_, boolean PrimaryIndex_, string OrderBy_}*}::new([]),
        foreach  group_def(TableGroupName, Description, TGProperties) and UsePropertyDomain:value = true do
            Out:write(Delim:value, "    tablegroup_", TableGroupName, " :string= \"", string::toLowerCase(TableGroupName),"\" [used]. % ", string::replaceAll(Description, "\n", " - "), "\n"),
            Delim:value := "",
            TGPropertiesList = [string::concat(TGPropertyName, "Property") || tableGroupProperty(TGPropertyName) = list::getMember_nd(TGProperties)],
            Out:write("    tablegroup_", TableGroupName, "_properties : tableGroupProperty*  = [", string::concatWithDelimiter(TGPropertiesList, ", "),"] [used].\n\n")
        end foreach,

        SortedList = list::sort([tuple(Group, Table) || table_def(Table, _,_,Group,_,_,_,_,_,_,_,_)]),
        list::unzip(SortedList, _,  SortedTableList),
        LastGroup = varm{string}::new(""),

        Delim:value := "\nconstants\n",
        foreach  Table in SortedTableList and table_def(Table, tuple(TableNumber,_,Responsible),ObjectName, GroupX,_,_,lsrw(LockList, SliceList, RealSliceListList, _WebSliceListList),ObjectPropertyListX,_,_,_,_) do
            if not(string::equalIgnoreCase(LastGroup:value, GroupX)) then
                LastGroup:value := GroupX,
                TableYList = list::sort([string::write("%     ", TableY,"\n") || table_def(TableY, _,_,GroupY,_,_,_,_,_,_,_,_) and string::equalIgnoreCase(GroupY, GroupX)]),
                Out:write("\n", commentLine, "%\n% Group: ", string::toUpperCase(GroupX),"\n%\n", string::concatList(TableYList),"%\n", commentLine)
            end if,
            if FieldDef_List = fielddef_dt(Table, VFDL) then
                Out:write(Delim:value),
                Delim:value := "",
                if not(list::isMember(generatorScopeSimpleAdm, scopeList(Table))) then
                    Out:write("% staffadm table\n")
                end if,
                OBL = table_constant_generate(Out, Table, ObjectName, Responsible, LockList, SliceList, RealSliceListList, ObjectPropertyListX),
                if  hasObjectProperty("notStaffplanTable", ObjectPropertyListX) then
                    CommentOnly = true
                else
                    CommentOnly = toBoolean(not(generatorScopeSimpleAdm in scopeList(Table)))
                end if,
                if CommentOnly = false then
                    OrderByTable:value := list::append(OBL, OrderByTable:value)
                end if,
                field_constants_generate(Out, CommentOnly, Table, TableNumber, FieldDef_List, VFDL, " : integer ", "."),
                Out:write("\n\n")
            end if
        end foreach,

        OrderByConstantLines = [string::format("core::tuple(%s,%s,%s,%s)", TableNameConstant, IndexNameConstant, string::replaceAll(toString(PrimaryIndex), "()", ""), OrderByConstant) ||  tuple(TableNameConstant, IndexNameConstant,PrimaryIndex, OrderByConstant) = list::getMember_nd(list::reverse(OrderByTable:value))],
        if OrderByConstantLines <> []  then
            Out:write("predicates\n    getDefaultOrderBy:(string Table) -> order_by.\n\n"),
            Out:write("domains\n    order_by = string.\n\n"),
            Out:write("constants\n\n  order_by_list : core::tuple{string TableNameConstant, string IndexNameConstant, boolean PrimaryIndex, string OrderByConstant}* = [\n      "),
            Out:write(string::concatWithDelimiter(OrderByConstantLines, ",\n      ")),
            Out:write("\n    ].\n\n")
        end if,
        Delim:value :="% VIRTUALOBJECTS:\nconstants\n\n",
        foreach  object_def(ObjectName, Responsible, _,_,Properties,_,_, _, FDL, VFDL) do
            Out:write(Delim:value),
            Delim:value := "",
            object_constant_generate(Out, ObjectName, FDL, VFDL, Responsible, Properties)
        end foreach,

        Out:write("% SYSTEMTABLES:\nconstants\n\n"),
        foreach system_table_def(SystemTable,_, SystemScopeLIst, _, _, SystemFDL) and generatorScopeSimpleAdm in SystemScopeLIst do
            if table_comment(SystemTable, SysCommentList), not(string::trim(string::concatList(SysCommentList)) = ""), ! then
                SysCommentListStr = string::replaceAll(string::concatWithDelimiter(SysCommentList,"\n"),"\n", "\n% "),
                Out:writef("%% %\n", SysCommentListStr)
            end if,
            TableConstantName = string::format("systable_%s", SystemTable),
            Out:writef("%% %\n    %s : string = \"%\" [used].\n", string::toUpperCase(SystemTable), TableConstantName, string::toLowerCase(SystemTable)),
            field_constants_generate(Out, false, SystemTable, -1, SystemFDL, [], " : integer ", ".")
%            LenStream = outputStream_string::new(),
%            foreach SystemFD in SystemFDL do
%                SYSFN = getFieldName(SystemFD),
%                ExtraCommentList  = varM{string*}::new([]),
%                if FieldDefault = getDefault(SystemFD) and not(dbtools::none = FieldDefault) then
%                    ExtraCommentList:value := [if FieldDefault = dbtools::default(DefaultValue) then string::write("default: ", tools::tool_value_str(DefaultValue, dblquotes)) else toString(FieldDefault) end if |ExtraCommentList:value]
%                end if,
%                if getMandatory(SystemFD)=true and FieldMandatory = getMandatoryUI(SystemFD) and (getValueType(SystemFD) = strings or FieldMandatory <> mandatory) then
%                    ExtraCommentList:value := [toString(FieldMandatory) |ExtraCommentList:value]
%                end if,
%                CommentDelim = string::format(" */\n%45s/* ", " "),
%                delimlist(fieldComment(SystemTable, SystemFD), CommentDelim, CommentStr),
%
%                SysValueType = getValueType(SystemFD),
%                Out:writef("    name_%_% : string = \"%\" [used].%\n",SystemTable, SYSFN,string::toLowerCase(SYSFN), if CommentStr = "" then "" else string::concat(" /*", CommentStr, " */") end if),
%                if SysValueType = val::strings then
%                    LenStream:writef("    name_%_%_length : integer = %  [used].\n",SystemTable, SYSFN, getIndexLength(SystemFD))
%                end if
%            end foreach,
%            Out:write("\n", LenStream:getString()),
%            NoOfFields = list::length(SystemFDL),
%            if TableVersionChecksum = getTableChecksumString_dt(SystemTable) then
%                Out:writef("z_checksum_%s__%s__%d : integer = %d [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */\n",SystemTable, TableVersionCheckSum, NoOfFields, NoOfFields)
%            end if,
%           Out:writef("    z_no_of_fields_%s_%d : integer = %d [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */\n\n",SystemTable, NoOfFields, NoOfFields)
        end foreach,

        Out:write("end class  ", ClassName, "\n"),
        GeneratedFile = stripTrailingSpaces(Out:getString()),
        if file::existExactFile(FN) and  GeneratedFile = file::readString(FN, _) then
            console::write("file ", FN, " is not changed\n")
        else
            writeFileIfChanged(FN, GeneratedFile)
        end if.
    constants_generate(_).

clauses
    table_constant_generate(Out, Table, ObjectName, Responsible, LockList, SliceList, PerspectiveList, ObjectPropertyList) = OrderByData:value :-
        OrderByData = varm{tuple{string TableName_, string IndexName_, boolean PrimaryIndex_, string OrderBy_}*}::new([]),
        if table_comment(Table, CommentList), not(string::trim(string::concatList(CommentList)) = ""), ! then
            CommentListStr = string::replaceAll(string::concatWithDelimiter(CommentList,"\n"),"\n", "\n% "),
            Out:writef("%% %\n", CommentListStr)
        end if,
        TableConstantName = string::format("table_%s", Table),
        Out:writef("%s : string = \"%\" [used]. %% responsible %s%s\n",TableConstantName, string::toLowerCase(Table), Responsible, if ObjectName = "" then "" else string::concat("  ", lowerCap(ObjectName),"ObjRecord") end if),
        if index_nd(Table, _, true, KeyList) then
            Out:write("  % primary key :", KeyList, "\n")
        else
            Out:write("  % MISSING primary key\n")
        end if,
        if LockList <> [] then
            Out:write("  % lock :", LockList, "\n")
        end if,
        if SliceList <> [] then
            Out:write("  % full slice :", SliceList, "\n")
        end if,
        foreach perspective(Name,  Primary, FieldList) in PerspectiveList do
            Out:write("  % ", if Primary = true then "primary " else "" end if, "perspective ", Name, " :", FieldList, "\n")
        end foreach,
        if ObjectPropertyList<> [] then
            Out:write("  % properties: ", string::concatWithDelimiter([O || objectProperty(O) in ObjectPropertyList], ", "),"\n")
        end if,
        OrderBy = outputStream_string::new(),
        foreach index_def(Table, IndexName,  Primary_index, IFDL) do
            IndexFieldNames = indexfieldist_fieldNameList(IFDL),
            ConstantName = string::format("order_by_%s__%s", Table, string::concatWithDelimiter(IndexFieldNames, "_")),
            OrderBy:writef("    %s : order_by = \"%s\" [used]. \n", ConstantName,  string::toLowerCase(string::concatWithDelimiter(IndexFieldNames, ", "))),
            IndexConstantName = string::format("iindex_%s_%s", Table, if Table = IndexName then "primaryIndex" else IndexName end if),
            Out:writef("    %s : string = \"%s\" [used]. /* internal performance index : order by % */ \n", IndexConstantName,  string::toLowerCase(IndexName), string::concatWithDelimiter(IndexFieldNames, ", ")),
            OrderByData:value := [tuple(TableConstantName, IndexConstantName,Primary_index, ConstantName) |OrderByData:value]
        end foreach,
        Out:write(OrderBy:getString()).

clauses
    object_constant_generate(Out, ObjectName, FDL, VFDL, Responsible, Properties) :-
        if table_comment(ObjectName, CommentList), not(string::trim(string::concatList(CommentList)) = ""), ! then
            CommentListStr = string::replaceAll(string::concatWithDelimiter(CommentList,"\n"),"\n", "\n% "),
            Out:writef("%% %\n", CommentListStr)
        end if,
        TableConstantName = string::format("objectName_%s", ObjectName),
        Out:writef("%s : string = \"%\". %% responsible %s%s%s\n",TableConstantName, string::toLowerCase(ObjectName), Responsible, if Properties  = [] then "" else "  " end if, string::concatWithDelimiter([S || objectProperty(S) in Properties], ", ")),
        % copied from field_constants_generate(Out, Table,FieldDef_List, VFDL, IntegerType, Dot) :-
        IntegerType = ": integer", Dot=".",
        NameOut = outputStream_string::new(),
        foreach tuple(Virtual, FDL_INNER) in  [tuple(false, FDL), tuple(true, VFDL)] and FieldDef in FDL_INNER do
            FPropertyList = getProperties(FieldDef),
            FN = getFieldName(FieldDef),
            if FPropertyList = [] then
                FPropertyListStr = ""
            else
                FPropertyListStr = string::concat("[", string::concatWithDelimiter([FP||FP=list::getMember_nd(FPropertyList)],", "), "] ")
            end if,
            if tryGetFieldByName(FN, FDL_INNER, N, _) then
            else
                N = -1
            end if,
            PrologType = string::replaceAll(string::replaceAll(getPrologTypeStr(FieldDef),"/*", ""),"*/", ""),
            ExtraCommentList  = varM{string*}::new([]),
            if FieldDefault = getDefault(FieldDef) and not(dbtools::none = FieldDefault) then
                ExtraCommentList:value := [if FieldDefault = dbtools::default(DefaultValue) then string::write("default: ", tools::tool_value_str(DefaultValue, dblquotes)) else toString(FieldDefault) end if |ExtraCommentList:value]
            end if,
            CommentDelim = string::format(" */\n%45s/* ", " "),
            delimlist(fieldComment(ObjectName, FieldDef), CommentDelim, CommentStr),
            S = string::format("field_%_%_%",ObjectName,FN,N),
            L1 = math::max(0, 40 - string::length(S)),
            Space40 = string::format("%40s"," "),
            Spaces = string::subString(Space40,1 - 1, L1),
            strings::delimlist([PrologType| ExtraCommentList:value], "  ", PrologTypeStr),
            if  Virtual = false and not("virtual" in FPropertyList) then
                Out:writef("field_%s_%s %s = %d%s%s /* %-10s %s%s*/\n",ObjectName,FN,IntegerType, N, string::concat(" [used]", Dot), Spaces, PrologTypeStr, FPropertyListStr, CommentStr),
                NameOut:writef("name_%s_%s : string =\"%\"  [used].\n",ObjectName,FN,string::toLowerCase(FN))
            else
                NameOut:writef("name_%s_%s : string = \"%s\"%s%s /* %-10s %s%s*/\n",ObjectName,FN, string::toLowerCase(FN), string::concat(" [used]", Dot), Spaces, PrologTypeStr, FPropertyListStr, CommentStr)
            end if
        end foreach,
        Out:write(NameOut:getString(),"\n\n").

class facts
    writtenSequence:(string Sequence).
clauses
    field_constants_generate(Out, CommentOnly, Table, TableNumber, FieldDef_List, VFDL, IntegerType, Dot) :-
        NameOut = outputStream_string::new(),
        SeqDelim = varM{string}::new(""),
        foreach FD in FieldDef_List and Default = getDefault(FD) and (Default = sequence(SequenceName) or Default = manualsequence(SequenceName)) and not(writtenSequence(string::toLowerCase(SequenceName))) do
            assert(writtenSequence(string::toLowerCase(SequenceName))),
            Out:writef("    sequence_%s : databaseSequence= \"%\" [used].\n", SequenceName, string::toLowercase(SequenceName)),
            SeqDelim:value := "\n"
        end foreach,

       foreach tuple(Virtual, FDL) in  [tuple(false, FieldDef_List), tuple(true, VFDL)] and FieldDef in FDL do
            Out:write(SeqDelim:value),
            SeqDelim:value := "",
            FPropertyList = getProperties(FieldDef),
            FN = getFieldName(FieldDef),
            if FPropertyList = [] then
                FPropertyListStr = ""
            else
                FPropertyListStr = string::concat("[", string::concatWithDelimiter([FP||FP=list::getMember_nd(FPropertyList)],", "), "] ")
            end if,
            if tryGetFieldByName(FN, FieldDef_List, N, _) then
            else
                N = -1
            end if,
            PrologType = string::replaceAll(string::replaceAll(getPrologTypeStr(FieldDef),"/*", ""),"*/", ""),
            ExtraCommentList  = varM{string*}::new([]),
            if FieldDefault = getDefault(FieldDef) and not(dbtools::none = FieldDefault) then
                ExtraCommentList:value := [if FieldDefault = dbtools::default(DefaultValue) then string::write("default: ", tools::tool_value_str(DefaultValue, dblquotes)) else toString(FieldDefault) end if |ExtraCommentList:value]
            end if,
            if getMandatory(FieldDef)=true and FieldMandatory = getMandatoryUI(FieldDef) and (getValueType(FieldDef) = strings or FieldMandatory <> mandatory) then
                ExtraCommentList:value := [toString(FieldMandatory) |ExtraCommentList:value]
            end if,
            CommentDelim = string::format(" */\n%45s/* ", " "),
            delimlist(fieldComment(Table, FieldDef), CommentDelim, CommentStr),
            strings::delimlist([PrologType| ExtraCommentList:value], "  ", PrologTypeStr),
            S = string::format("field_%_%_%",Table,FN,N),
            L1 = math::max(0, 40 - string::length(S)),
            Space40 = string::format("%40s"," "),
            Spaces = string::subString(Space40,1 - 1, L1),
            tuple(NAME_, FIELD_, FTable_) == if CommentOnly = false then tuple("name_", "field_", string::concat(Table, "_")) else tuple("", "% ", "") end if,
            if  Virtual = false and not("virtual" in FPropertyList) then
                Out:writef("    %s%s%s %s = %d%s%s /* %-10s %s%s*/\n",FIELD_, FTable_,FN,IntegerType, N, string::concat(" [used]", Dot), Spaces, PrologTypeStr, FPropertyListStr, CommentStr),
                if NAME_<> "" then
                    NameOut:writef("    %s%s%s =\"%\" [used].\n",NAME_, FTable_,FN,string::toLowerCase(FN))
                end if
            else
                Out:writef("    %s%s%s : string = \"%s\"%s%s /* %-10s %s%s*/\n", NAME_, FTable_,FN, string::toLowerCase(FN), string::concat(" [used]", Dot), Spaces, PrologTypeStr, FPropertyListStr, CommentStr)
            end if
        end foreach,
        Out:write(NameOut:getString()),

       NoOfFields = list::length([1 || FieldDef in  FieldDef_List and FPropertyList = getProperties(FieldDef) and not("virtual" in FPropertyList)]),

        if TableNumber >= 0 then Out:writef("    tableNumber_%s : integer = %d [used].\n", Table, TableNumber) end if,
        if TableVersionCheckSum= getTableChecksumString_dt(Table) then
            Out:writef("    z_checksum_%s__%s__%d : integer = %d [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */\n",Table, TableVersionCheckSum, NoOfFields, NoOfFields),
            ReferenceList = list::sort([Ref || table_nd(RefTable,_,_,_,_,_,_,_,_,FDL,_) and FD in FDL and Reference = getReference(FD) and Ref = resolveRef_dt(Table, RefTable, getFieldName(FD), Reference)]),
            ReferenceCheckSum = getChecksumStringToken(string::toLowerCase(toString(ReferenceList))),
            ReferenceListLen = list::length(ReferenceList),
            Out:writef("    z_reference_checksum_%s_%s_%d : integer = %d [used]. /* % */\n\n",Table, ReferenceCheckSum, ReferenceListLen, ReferenceListLen, ReferenceList)
        end if,
        Out:writef("    z_no_of_fields_%s_%d : integer = %d [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */\n\n",Table, NoOfFields, NoOfFields),
        field_length_constants_generate(Out, CommentOnly, Table,FieldDef_List),
        field_default_constants_generate(Out, CommentOnly, Table, FieldDef_List).

class predicates
    resolveRef_dt:(string Table, string RefTable, string RefField, fieldreference Reference) -> tuple{string ReferingTable, string ReferingField} determ.
clauses
    resolveRef_dt(Table, Table, Field, father(_)) = tuple(Table, Field).
    resolveRef_dt(Table, Table, _, follows(FTable)) = tuple(FTable, PK) :-
        PK = list::nth(0, primary_key_fields(FTable)).
    resolveRef_dt(Table, RefTable, RefField, foreignkey(_,Table, _)) = tuple(RefTable, RefField).
    resolveRef_dt(Table, RefTable, RefField, embeddedReferences(List)) = Result :-
        Ref in List,
            Result = resolveRef_dt(Table, RefTable, RefField, Ref),
            !.

class predicates
  valuetype_prologtype : (valueType, string TypeStr)
  procedure(i,o).

clauses
  valuetype_prologtype(strings, "string") :-
    !.
  valuetype_prologtype(integers, "integer") :-
    !.
  valuetype_prologtype(reals, "real") :-
    !.
  valuetype_prologtype(datetime, "localTimeValue") :-
    !.
  valuetype_prologtype(ValueType, S) :-
    ValueTypeStr = toString(ValueType),
    S = string::format("No type for %s", ValueTypeStr).


clauses

  metavaluetype_prologtype(number) = "integer" :-
    !.
  metavaluetype_prologtype(enum(EnumName)) = string::concat("staffrel::", lowerCap(EnumName)) :-
    !.
  metavaluetype_prologtype(domain(DomainName)) = lowerCap(DomainName) :-
    _ = string::search(DomainName, "::"),
    !.
  metavaluetype_prologtype(domain(DomainName)) = string::concat("staffrel::", lowerCap(DomainName)) :-
    !.
  metavaluetype_prologtype(embeddedObjectList(EmbeddedObjectName)) = string::concat(EmbeddedObjectName, "ObjRecord") :-
    !.
  metavaluetype_prologtype(objectList(EmbeddedObjectName)) = string::concat(EmbeddedObjectName, "ObjRecord") :-
    !.
  metavaluetype_prologtype(list(ListMetaType)) = string::concat(metavaluetype_prologtype(ListMetaType), "*") :-
    !.
  metavaluetype_prologtype(set(ListMetaType)) = string::concat(metavaluetype_prologtype(ListMetaType), "*") :-
    !.
  metavaluetype_prologtype(float(_)) = "real" :-
    !.
  metavaluetype_prologtype(boolean) = "boolean" :-
    !.
  metavaluetype_prologtype(localTime) = "core::localtimeValue" :-
    !.
  metavaluetype_prologtype(text(_)) = "string" :-
    !.
  metavaluetype_prologtype(offset(minutoffset)) = "dt::minutOffset" :-
    !.
  metavaluetype_prologtype(offset(minutoffset_end)) = "dt::minutOffset" :-
    !.
  metavaluetype_prologtype(offset(minutoffset_startdate)) = "dt::minutOffset" :-
    !.
  metavaluetype_prologtype(offset(minutoffset_enddate)) = "dt::minutOffset" :-
    !.
  metavaluetype_prologtype(offset(dateoffset)) = "dt::dateOffset" :-
    !.
  metavaluetype_prologtype(offset(dateoffset_end)) = "dt::dateOffset" :-
    !.
  metavaluetype_prologtype(offset(timeoffset)) = "dt::timeOffset" :-
    !.
  metavaluetype_prologtype(offset(timeoffset_end)) = "dt::timeOffset" :-
    !.
  metavaluetype_prologtype(MetaValueType) = S :-
    MetaValueTypeStr = toString(MetaValueType),
    S = string::format("No type for %s", MetaValueTypeStr).


clauses
    field_length_constants_generate(_, true, _,_) :- !.
    field_length_constants_generate(Out, _, Table, FieldDef_List) :-
        LineList = [Line ||
                dbtools::field(FN,_, val::strings, Len,_, _,_, _,_,_,_,_,_) = list::getMember_nd(FieldDef_List),
                Line = string::format("    field_%s_%s_length : integer = %d [used].\n",Table,FN, Len)
            ],
        if LineList <> [] then
            Out:write(string::concatList(LineList), "\n")
        end if.
clauses
    field_default_constants_generate(_, true, _,_) :- !.
    field_default_constants_generate(Out, _, Table, FieldDef_List) :-
        LineList = [Line ||
                Field= list::getMember_nd(FieldDef_List),
                if Field = dbtools::field(FN,_,ValueType,_,_,_, _,_,default(DefaultValue),_,_,_,_) and not(DefaultValue=val::null_value) then
                else
                    fail
                end if,
                if ValueType = datetime then
                    valuetype_prologtype(strings, TypeStr)
                else
                    valuetype_prologtype(ValueType, TypeStr)
                end if,
                not(DefaultValue in [str("¤2"),str("*2")]),
                Line = string::format("field_%s_%s_default : %s = %s [used].  \n",Table,FN, TypeStr, tool_value_str(DefaultValue, dblquotes))],
        if LineList <> [] then
            Out:write("\n", string::concatList(LineList))
        end if.

% =================================================================================
% FORMAT - ORACLE, MS-SQL, ???

class facts - local_unique_number_generation
  current_number : integer := 0.

class predicates
getNewNumber : () -> integer.

  l_format_db_sql_upgrade : (database_output_format, string Path, string PostFix, tabledefType TabledefType).
  l_format_db_sql_ansipadding : (database_output_format, string Path, string PostFix, tabledefType TabledefType).
  l_format_db_sql_historic_triggers : (database_output_format, string Path, boolean Full, tabledefType TabledefType).
  l_format_db_sql_historic_triggers_grant : (database_output_format, string Path, tabledefType TabledefType).
  l_format_db_sql_historic_triggers_body : (database_output_format, boolean Full).
  l_format_db_sql_historic_triggers_body : (database_output_format, boolean Full, table Tablename).
  l_format_db_sql_null_default : (database_output_format, string Path, string PostFix, tabledefType TabledefType).
  l_format_db_sql_null_default1 : (database_output_format, string Path, string PostFix, boolean NumericTypes).

  l_format_db_sql_index : (database_output_format, string Path, string PostFix, tabledefType TabledefType).

  l_format_db_sql_index_inner : (database_output_format)
  procedure(i).
  write_validate_inner : (database_output_format, string FileName, boolean NumericTypes).
  write_validate_column_field : (database_output_format, boolean NumericTypes, table Table, boolean IsSystemTable, string FieldName, valueType,  integer Length, mandatoryUI Mandatory, field_default OptDefault).

clauses
    getNewNumber() = current_number :-
        current_number := current_number +1.

class predicates
    write_sqlfile_body : (database_output_format,  tabledefType TabledefType) .

class predicates
    writeFileIfChanged : (string FileName, string FileContent).
clauses
    writeFileIfChanged(Filename, FileContent) :-
        if file::existExactFile(Filename) and  FileContent = file::readString(Filename) then
        else
            l_make_writable(Filename),
            file::writeStringUtf8_bom(Filename, FileContent)
        end if.

clauses
    l_make_writable(Out) :-
        mainExe::getFileName(ProgramPath, _),
        string::frontToken(ProgramPath, Token1, _),
        string::frontToken(Out, Token2, _),
        if string::equalIgnoreCase(Token1, Token2) then
            NormalizedPath  = filename::getPath(Out)
        else
            NormalizedPath = fileName::normalize(string::concat(ProgramPath, @"\", Out))
        end if,
        Path = fileName::getPath(NormalizedPath),
        not(directory::existExactDirectory(Path)),
        !,
        try
            directory::makeDirectoryPath(Path)
        catch E do
            exception::continue_unknown(E, tuple(Out, ProgramPath, NormalizedPath, Path))
        end try.
    l_make_writable(Out) :-
        not(file::existExactFile(Out)),
        !.
l_make_writable(Out) :-
    fileName::getPathAndName(Out, Path, Name),
    file5x::filenameext(Name, MainPart, _),
    file5x::filenameext(NewName, MainPart, ".bak"),
    file5x::filenamepath(NewOut, Path, NewName),
    if file::existExactFile(NewOut) then
        file::setAttributes(NewOut, [fileSystem_api::readOnly()], false),
        file::delete(NewOut) % delete .bak file
    end if,
    file::move(Out, NewOut, file::errorIfExist()).

class facts
    simulationViewStream : outputStream_string := erroneous.
    tableVersionStream : outputStream_string := erroneous.
    simpleViewStream: outputStream_string := erroneous.
    oneRowSqlStream : outputStream_string := erroneous.

clauses
    format_db_sql(DBFm, Scope, PostFix, Out, TabledefType, Simulation) :-
        ScriptVersionComment = if version_def(generatorScopeSimpleAdm, Version, Misc) then string::write("-- ", Version,"\n  -- ", Misc, "\n\n") else "-- unknown version\n"  end if,
        simulation := Simulation,
        if DBfm = oracle_format then
            varcharLengthUnitProperty := " char",
            sqlTerminator := "\n/\n"
        else
            varcharLengthUnitProperty := "",
            sqlTerminator := ";"
        end if,
        generatorScope := Scope,
        generatorScopeSimpleAdm := if isAnyStaffAdmScope then staffadmScope else generatorScope end if,
        if isAnyStaffAdmScope() then
                staffdb_name  := "staffadmdb"
        end if,
        if simulation = true then
            simulationViewStream := outputStream_string::new(),
            simulationViewStream:write(ScriptVersionComment)
        else
            tableVersionStream:= outputStream_string::new()
        end if,
        oneRowSqlStream := outputStream_string::new(),
        if TabledefType = normal then
            simpleViewStream := outputStream_string::new(),
            simpleViewStream:write(ScriptVersionComment),
            oneRowSqlStream:write(ScriptVersionComment)
        end if,
        l_make_writable(Out),
        file5x::openwrite(fileSelector::out,Out),
        file5x::writedevice(OldDev),
        file5x::writedevice(fileSelector::out),
        write_sqlfile_body(DBFm, TabledefType),
        file5x::closefile(fileSelector::out),
        file5x::writedevice(OldDev),
        file5x::write("\nFormat was successfully written to ",Out,"\n"),

        if TabledefType = normal and not(isErroneous(oneRowSqlStream)) then % write oneRowSqlStream just after tabledef
            if DBFm = oracle_format then oneRowSqlStream:write("\ncommit;\nexit\n") end if,
            OneRowFilename =  filename::setPath(string::concat("tabledef1row", if simulation = true then "_simulation" else "" end if, ".sql"), fileName::getPath(Out)),
            writeFileIfChanged(OneRowFilename,  oneRowSqlStream:getString()),
            oneRowSqlStream := outputStream_string::new()
        end if,

        fileName::getPathAndName(Out, Path, _),
        l_format_db_sql_null_default(DBFm, Path, PostFix, TabledefType),
        l_format_db_sql_index(DBFm, Path, PostFix, TabledefType),
        l_format_db_sql_upgrade(DBFm, Path, PostFix, TabledefType),
        l_format_db_sql_ansipadding(DBFm, Path, if Simulation = true then "_simulation" else "" end if, TabledefType),
        l_format_db_sql_historic_triggers(DBFm, Path, true, TabledefType),
        l_format_db_sql_historic_triggers(DBFm, Path, false, TabledefType),
        l_format_db_sql_historic_triggers_grant(DBFm, Path, TabledefType),
        NameWithNoExtention = fileName::setPath(fileName::getName(Out), fileName::getPath(Out)),
        if simulation = true then
            SimViewFileName = string::concat(NameWithNoExtention, "_simview.sql"),
            writeFileIfChanged(SimViewFileName, simulationViewStream:getString())
        elseif generatorScope = staffScope then
            TableVersionViewFileName = string::concat(NameWithNoExtention, "_tableVersion.sql"),
            writeFileIfChanged(TableVersionViewFileName, tableVersionStream:getString())
        end if,
        if not(isErroneous(simpleViewStream)) then
            ViewFileName = string::concat(NameWithNoExtention, "_view.sql"),
            writeFileIfChanged(ViewFileName, simpleViewStream:getString())
        end if.





class predicates
    l_format_db_sql_tables   : (database_output_format, tabledefType TabledefType).
    l_format_db_sql_table_create : (database_output_format, table Table, tabledefType TabledefType).
    l_format_db_sql_upgrade_write_file_inner : (database_output_format, tabledefType TabledefType).
    l_format_db_sql_always_write_file : (database_output_format, tabledefType TabledefType).
    l_write_script_header : (database_output_format DBFm, tabledefType TabledefType).

class predicates
    write_sqlfile_version_header:(database_output_format).
clauses
    write_sqlfile_version_header(_) :-
        if version_def(generatorScopeSimpleAdm, Version, Misc) then
        else
            exception::raise_error("problems with version_def - Scope", isAnyStaffAdmScope)
        end if,
        if old_version_def(generatorScopeSimpleAdm, _OldVersion) then
        else
            exception::raise_error("problems with old_version_def - Scope", isAnyStaffAdmScope)
        end if,
        file5x::write("/* Script for database version ", Version, " - ", Misc, " */\n"),
        file5x::write("/* generated ", nowStr(), " by ", getWindowsUserStr(), " */\n"),
%        TableTupleList = list::sort(list::removeDuplicates([tuple(toBoolean(Changed = dbdeleted), Table) || changed_table_field(Table, Field, Changed, _), not(string::toLowerCase(Table) in ["index", "procedure","function","sequence", "dbtypes"]),
%                if Changed in [dbnew, dbchanged] then
%                    if _ = tablename_dt(Table) then
%                        succeed
%                    else
%                        fail
%                    end if
%                end if,
%                if Field <> "" and Changed in [dbnew,  dbdeleted, dbrenamed] then
%                    succeed
%                elseif Field = ""  then
%                    succeed
%                else
%                    fail
%                end if])),
        %TableList = [Table || tuple(false, Table) in TableTupleList],
        %DeletedTableList = [Table || tuple(true, Table) in TableTupleList],
        %file5x::write("-- version ",Version, " from ",OldVersion," tablesChanged ", string::concatWithDelimiter(TableList, " "), ".\n"),
        %if DeletedTableList <> [] then
            %file5x::write("-- version ",Version, " from ",OldVersion," tablesDeleted ", string::concatWithDelimiter(DeletedTableList, " "), ".\n")
        %end if.
        succeed.


clauses
    write_sqlfile_body(DBFm, TabledefType) :-
        if simulation = true then
            write_sqlfile_version_header(DBFm),
            if DBFm = ms_sql_format then
                file5x::write("/*\n\nhttp://technet.microsoft.com/en-us/library/ms189252(v=sql.105).aspx\n\n*/\n")
            else
                file5x::write("prompt user:\nshow user\nset timing off\nspool stop.sql\nselect 'exit' \"--system user\" from dual where user like 'SYSTEM%';\nspool off\n@stop.sql\nset timing on\n\n"),
                file5x::write("/*\n--run as system before running script:\nGRANT CREATE SESSION, create view, CREATE ANY CONTEXT  TO XXX;\n*/\n"),
                file5x::write("/*\n--when importing a database run drop context staff; as system user, and the rerun the entire context block\n"),
                file5x::write("--run as sys user :;\n\n"),
                file5x::write("--GRANT EXECUTE ON DBMS_SESSION TO XXX;\n */\n"),
                file5x::write("/*\nbegin\n  staff_simulation_pkg.set_simulation('1');\nend;\n*/\n\n"),

                file5x::write("\n--context block start\ncreate or replace context  staff using  staff_simulation_pkg;\n"),

                file5x::write("create or replace package staff_simulation_pkg as\n"),
                file5x::write("procedure set_simulation(simulation in varchar2);\n"),
                file5x::write("end;\n"),
                file5x::write("/\n\n"),

                file5x::write("create or replace package body staff_simulation_pkg as\n"),
                file5x::write("procedure set_simulation(simulation  in  varchar2)\n"),
                file5x::write("is\n"),
                file5x::write("begin\n"),
                file5x::write("    dbms_session.set_context('staff', 'simulation', simulation);\n"),
                file5x::write("end;\n"),
                file5x::write("end;\n/\n\n--context block end\n")
            end if
        end if,
        l_write_script_header(DBFm, TabledefType),
        l_format_db_sql_tables(DBFm, TabledefType),
        l_format_db_sql_always_write_file(DBFm, TabledefType).

class predicates
    l_format_db_sql_constraints_nd : (database_output_format DBFm,  table, boolean IsSystemTable,  fieldDef_List) -> string Out  nondeterm.

    write_table_prefix : (database_output_format, table).
    write_index_prefix : (database_output_format, table, boolean ExistsClause, string Index).
    write_il_index : (database_output_format, table, fieldDef_List, commonProperty_List TableProperties).
    write_il_index : (database_output_format, table FullTableName, string TableName27 , fieldDef_List, commonProperty_List TableProperties).
    write_nui_index : (database_output_format, table).
    write_identity_trigger : (database_output_format, table).
    write_nui_index : (database_output_format, table, string Index).
    l_format_db_sql_number : (database_output_format DBFm,integer Len, string FM [out]).

class predicates

    attrPdcDeleted:(database_output_format DBFm, table Table) -> string.
    attrPdcLasttrans:(database_output_format DBFm, table Table) -> string.
    attrPdcSession:(database_output_format DBFm, table Table) -> string.
clauses
    attrPdcDeleted(DBFM, Table) = formatSqlFieldDetails(DBFm, Table, "pdcdeleted", true, integers, number, free, default(int(0)), dbtools::none, "", "", "", normal).
    attrPdcLasttrans(DBFM, Table) = formatSqlFieldDetails(DBFm, Table, "pdclasttrans", true, integers, number, free, default(int(0)), dbtools::none, "", "", "", normal).
    attrPdcSession(DBFM, Table) = formatSqlFieldDetails(DBFm, Table, "pdcsession", true, integers, number, free, default(int(0)), dbtools::none, "", "", "", normal).

clauses
    l_write_script_header(oracle_format, _) :-
        file5x::write("-- this setting can be changed if neccesary\n"),
        file5x::write("define overflowTablespace = 'users'\n"),
        fail.
    l_write_script_header(DBFm, TabledefType) :-
        if simulation = false then
            write_sqlfile_version_header(DBFm)
        end if,
        if TabledefType = historic then
            file5x::write("/* Script for historic database */\n")
        elseif TabledefType = blob then
            file5x::write("/* Script for blob tables - for easier oracle import  */\n")
        end if,
        if DBFm = ms_sql_format then
            file5x::write("SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */\n")
        else
            file5x::write("prompt user:\nshow user\nset timing off\nspool stop.sql\nselect 'exit' \"--system user\" from dual where user like 'SYSTEM%';\nspool off\n@stop.sql\nset timing on\n\n")
        end if.

  clauses
  % Create
  l_format_db_sql_tables(DBFm,  _) :-
        file5x::write("\n/* sysversion table exists allready */\n"),
        generatorScope in [staffadmScope, admDBInStaffDBScope],
        sysversionInsert(DBFm, staffadmScope),
        generatorScope = staffadmScope,
        sysversionInsert(DBFm, admDBInStaffDBScope),
        fail.
  l_format_db_sql_tables(DBFm, TabledefType) :-
        tuple(_, Table)  in list::sort([tuple(TableNumber, Table) || table_def(Table, tuple(TableNumber,_,_), _, _, _,_,_,_,_,_,_,_)]),
            l_format_db_sql_table_create(DBFm, Table, TabledefType),
      fail.
  % interfaces
  l_format_db_sql_tables(_DBFm,  _) :-
%    file5x::write("\n/* Interfaces */\n"),
 %   file5x::write("\n/* Currently no body */\n"),
/*
    interface_def(Table, Read, InterfaceNumber, FieldNames),
    delimlist(FieldNames, ", ", FieldNamesStr),
    if Read = true then
        W = ""
    else
        W = "W"
    end if,
    file5x::write("create view I",Table,W, InterfaceNumber, " as\n  select ",FieldNamesStr,"\n  from ", Table,";\n\n"),
*/    fail.
  l_format_db_sql_tables(DBFm,  TableDefType) :-
    not(TableDefType=historic),
    if tableComment = true then
        file5x::write("\n/* System tables is created here. */\n")
    end if,
    ForeignConstraintsStream = outputStream_string::new(),
    SystemTableList = [tuple(Table, TableProperties, FDL) ||    system_table_def(Table, _,_,_, TableProperties, FDL)],
    SortedSystemTableList = if noSortSystemtableDef = true then SystemTableList else list::sort(SystemTableList) end if,
    foreach tuple(Table, TableProperties, FDL) in SortedSystemTableList do
        if TabledefType = blob and not(hasBlob(FDL)) then
             % whne blob, only blob tables
        elseif DBFm = oracle_format and hasObjectProperty("onlyMSSql", TableProperties) then
            file5x::write("-- ", tableNameWithPrefix(Table), " only exists on MS Sql Server\n")
        elseif DBFm = ms_sql_format and hasObjectProperty("onlyOracle", TableProperties) then
            file5x::write("-- ", tableNameWithPrefix(Table), " only exists on MS Sql Server\n")
        else
            file5x::write("\n\n"),
            l_format_db_sql_systemtable(ForeignConstraintsStream, DBFm,  TableDefType, Table)
        end if
    end foreach,
    file5x::write(ForeignConstraintsStream:getString()),
    fail.
  l_format_db_sql_tables(DBFM,  normal) :-
        SequenceList = list::sort([tuple(Sequence,StartWith, Factor, Cache) || sequence_def(Sequence, ScopeList,_, StartWith, Factor, Cache) , (list::isMember(generatorScope, ScopeList) or (generatorScope = dbtools::admDBInStaffDBScope and ScopeList =[staffadmScope]))]),
        foreach tuple(Sequence, StartWith, Factor, Cache) in SequenceList do
            write_create_sequence(DBFM,  Sequence, StartWith, Factor, Cache)
        end foreach,
        fail.
  l_format_db_sql_tables(ms_sql_format,   normal) :-
    file5x::write("SET QUOTED_IDENTIFIER ON\nGO\nSET ANSI_NULLS ON \nGO\n"),
    fail.
  l_format_db_sql_tables(oracle_format,   normal) :-
    file5x::write("/* The database types: */\n"),
    dbtype_def("oracle", DbTypeName, DbTypeScript),
      file5x::write("/* ", DbTypeName, " */\n"),
      file5x::write(DbTypeScript, "\n/\n"),
      fail.
  l_format_db_sql_tables(ms_sql_format,   normal) :-
    file5x::write("/* The database types: */\n"),
    dbtype_def("ms_sql", DbTypeName, DbTypeScript),
      file5x::write("/* ", DbTypeName, " */\n"),
      file5x::write(DbTypeScript, "\nGO\n"),
      fail.
  l_format_db_sql_tables(oracle_format,   normal) :-
    file5x::write("/* The database procedures: */\n"),
    foreach procedure_def("oracle", ProcedureName, ProcedureScript) do
        file5x::write("/* ", ProcedureName, " */\n"),
        file5x::write(ProcedureScript, "/\n\n")
    end foreach,
    fail.
  l_format_db_sql_tables(ms_sql_format,   normal) :-
    file5x::write("/* The database procedures: */\n"),
    List =  list::sort([tuple(ProcedureName, ProcedureScript) || procedure_def("ms_sql", ProcedureName, ProcedureScript)]),
    tuple(ProcedureName, ProcedureScript) in List,
        file5x::write("/* ", ProcedureName, " */\n"),
        file5x::write(ProcedureScript, "\nGO\n"),
      fail.
  l_format_db_sql_tables(DBFM,   normal) :-
        Format = if DBFM = oracle_format then "oracle" else "ms_sql" end if,
        foreach trigger_def(Format, TriggerName, Table, Type, Body) do
            formatTrigger(DBFM, TriggerName, Table, Type, Body)
        end foreach,
    fail.
  l_format_db_sql_tables(oracle_format,   normal) :-
    file5x::write("/* The database initialization: */\n"),
    initialize_def("oracle", InitializeName, InitializeScript),
      file5x::write("/* ", InitializeName, " */\n"),
      file5x::write(InitializeScript, "\n/\n"),
      fail.
  l_format_db_sql_tables(ms_sql_format,   normal) :-
    file5x::write("/* The database initialization: */\n"),
    initialize_def("ms_sql", InitializeName, InitializeScript),
      file5x::write("/* ", InitializeName, " */\n"),
      file5x::write(InitializeScript, "\nGO\n"),
      fail.
  l_format_db_sql_tables(ms_sql_format,  normal) :-
    file5x::write("SET QUOTED_IDENTIFIER OFF\nGO\n"),
    fail.
  l_format_db_sql_tables(_,_) :-
    file5x::write("\n").

class predicates
    l_format_db_sql_systemtable : (outputStream ForeignConstraintsStream, database_output_format, tabledefType TabledefType, dbtools::table TableName).
clauses
    l_format_db_sql_systemtable(ForeignConstraintsStream, DBFm,  _, Table) :-
        hasGeneratorScope(Table),
        system_table_def(Table,_,_, _, _, FDL),
        !,
        write_table_prefix(DBFm, Table),
        file5x::write("create table ",  Table,"(\n"),
        oneRowSqlStream:write("insert into ", tableNameWithPrefix(Table), " values ("),
        formatSqlFDL(DBFm, Table, FDL, normal, ColComments),
        oneRowSqlStream:write(");\n"),
        CSL = [CS || CS = l_format_db_sql_constraints_nd(DBFm,Table, true, FDL)],
        delimlist(CSL,",\n", S2),
        Komma = eq_if_then_else(S2, "", "", ","), % only , when constraints
        file5x::write(Komma, "\n", S2,")", sqlTerminator, "\n\n"),
        write_table_comment(DBFm, Table, ColComments),
        write_identity_trigger(DBFm, Table),
        write_nui_index(DBFm, Table),
        if DBFm = oracle_format and tableComment = true then
            file5x::write("/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */\nalter table ", Table, "  allocate extent",sqlTerminator,"\n")
        end if,
        if sysversion_table_name_fact(TableSysversion) and string::equalIgnoreCase(Table, TableSysversion) then
            sysversionInsert(DBFm, generatorScope)
        end if,
        generateForeignConstraints(ForeignConstraintsStream, DBFm, Table, FDL).
    l_format_db_sql_systemtable(_, _,_,_).

class predicates
    generateForeignConstraints:(outputStream, database_output_format, string Table, fieldDef_list).
clauses
    generateForeignConstraints(_, _,_,_) :-
        generateSqlForeignConstraints = false,
        !.
    generateForeignConstraints(ForeignConstraintsStream, _Format, Table, FDL) :-
        Foreign_key_counter = varM_integer::new(0),
        Skip  = varm{string}::new(""),
        foreach FD in FDL and dbtools::hasForeignKey(FD, FKPL, ForeignTable, ForeignField) do
            Foreign_key_counter:inc(),
            %Check = if Format = ms_sql_format then "with nocheck " else "" end if,
            Check = "",
            Sql= string::format("alter table %s %sadd constraint %_%_ref foreign key(%) references %s(%s);\n" , Table, Check, Table, Foreign_key_counter:value, getFieldName(FD), ForeignTable, ForeignField),
            if FKPL <> [] then
                ForeignConstraintsStream:write("-- ", FKPL, "  / properties \n")
            end if,
            ForeignConstraintsStream:write(Sql),
            Skip:value := "\n"
        end foreach,
        ForeignConstraintsStream:write(Skip:value).

class predicates
    formatTrigger:(database_output_format DBFM, string TriggerName, string Table, triggerType, string Body).
clauses
    formatTrigger(oracle_format, TriggerName, Table, TriggerType, Body) :-
        !,
        file5x::write("/* ", Table," ", TriggerType, " trigger */\ncreate or replace trigger ",TriggerName, "\nbefore ", strings::toStringNoEmptyParenthesis(TriggerType), " for each row\nbegin\n", Body,"\nend;\n/\n").
    formatTrigger(ms_sql_format, TriggerName, Table, TriggerType, Body) :-
        !,
        file5x::write("/* ", Table," ", TriggerType, " trigger */\nif exists (select * from dbo.sysobjects where id = object_id('",TriggerName,"')\ndrop trigger ", TriggerName,";\n create  trigger ", TriggerName, " on ", Table, "\n",  Body,"\n").

class predicates
    write_create_sequence:(database_output_format DBFM, string Sequence, integer StartWith, integer Factor, integer Cache).

clauses
    write_create_sequence(oracle_format, Sequence, StartWith, Factor, Cache) :-
        CacheStr = if Cache=1 then " nocache" else string::write(" Cache ", Cache) end if,
        file5x::write("create sequence seq_", Sequence, "  increment by ", Factor, CacheStr, " Start With ",StartWith, sqlTerminator,"\n"),
        file5x::write("--alter sequence seq_", Sequence, "  increment by ", Factor, CacheStr,"\n").
    write_create_sequence(ms_sql_format, Sequence, StartWith, Factor, _) :-
        file5x::write("insert into table_sequence select 'seq_",string::toLowerCase(Sequence),"',", Factor, ",0, ", StartWith, " where not exists(select * from table_sequence  where sequence_name = 'seq_",Sequence,"')\n"),
        file5x::write("--update  table_sequence set increment_by = ", Factor, " where  sequence_name = 'seq_",Sequence,"'\n").

class predicates
    hasBlob:(fieldDef_List) determ.
clauses
    hasBlob(FDL) :-
        dbtools::field(_, _, strings, 0, _,_,_,_,_,_,_,_,_) = list::getMember_nd(FDL),
        !.
    hasBlob(FDL) :-
        dbtools::field(_, _, binaries, 0, _,_,_,_,_,_,_,_,_) = list::getMember_nd(FDL),
        !.


class predicates
    writeIndexOrganizedTableClause:(database_output_format DBFm, string Table).
clauses
    writeIndexOrganizedTableClause(oracle_format, Table) :-
        table_nd(Table, _,_,_,_,PL,_,_,_,_,_) ,
            P in PL ,
                string::equalIgnoreCase(tableIsIndexOrganizedProperty, P),
                !,
                file5x::write("\n        organization index overflow tablespace &overflowTablespace ").
    writeIndexOrganizedTableClause(_,_).


class predicates
    writeLobStorageClause:(database_output_format DBFm, string Table, fieldDef_List FDL, boolean Simple).
clauses
    writeLobStorageClause(oracle_format, Table, FDL, Simple) :-
        hasBlob(FDL),
        !,
        S = outputStream_string::new(),
        SMove = outputStream_string::new(),
        foreach FD in FDL and getValueType(FD) in [strings, binaries] and getIndexLength(FD)=0 do
            CacheStr = if FP  in getProperties(FD) and string::equalIgnoreCase("noLobCache", FP) then " (nocache)" else "(cache reads)" end if,
            FieldName = fieldname_map(oracle_format, getFieldName(FD)),
            file5x::write("\n    lob(", FieldName,") store as securefile   " ,CacheStr),
            S:write("--alter table ", Table, " modify lob(", FieldName, ") ",CacheStr,";\n"),
            SMove:write(" lob(", FieldName, ") store as securefile")
        end foreach,
        S:write("--alter table ", Table, " move ", SMove:getString(), ";\n"),
        foreach Index in list::removeDuplicates([string::concat("pk_", Table), string::concat("il_", Table) | [I || databaseindex_def(Table, I, _,_,_,_)]]) do
            S:write("--alter index ",Index," rebuild;\n")
        end foreach,
        if Simple = false then
            file5x::write(sqlTerminator,"\n"),
            file5x::write(S:getString(),"\n\n")
        end if.
    writeLobStorageClause(_, _,_,true) :-
        !.
    writeLobStorageClause(_, _,_,_) :-
        file5x::write(sqlTerminator,"\n\n").

clauses
  l_format_db_sql_table_create(_, Table, _) :-
        not(hasGeneratorScope(Table)),
        !.
  l_format_db_sql_table_create(DBFm, TableIn, TabledefType) :-
    not(TabledefType=historic),
    Table = tablename_dt(TableIn),
    FDL = fielddef_dt(Table, _),
    if system_table_def(SystemTable,_,_,_,_,_) and string::equalIgnoreCase(SystemTable, Table) then
        ForeignConstraintsStream = outputStream_string::new(),
        l_format_db_sql_systemtable(ForeignConstraintsStream, DBFM,  TableDefType, Table),
        file5x::write(ForeignConstraintsStream:getString())
    else
        TableProperties= properties_dt(Table),
        if TabledefType = blob and not(hasBlob(FDL)) then
            fail % whne blob, only blob tables
        end if,
        if DBFm = oracle_format and tableComment = true then
            file5x::write("\n\nprompt creating table ", Table, "\n")
        elseif tableComment = true then
            file5x::write("\n\nprint 'creating table ", Table, "'\n")
        end if,
        write_table_prefix(DBFm, Table),
        file5x::write("create table ",tableNameWithPrefix(Table), "(\n", extraFirstFieldCreate(Table)),
        if Table = "sysversion" then oneRowSqlStream:write("-- ") end if,
        oneRowSqlStream:write("insert into ", tableNameWithPrefix(Table), " values ("),
        formatSqlFDL(DBFm, Table, FDL, normal, ColComments),
        oneRowSqlStream:write(",0,0,0);\n"),
        file5x::write(","),
        l_format_db_sql_number(DBFm, 1, NumDefDeleted),

        CSL = [CS || CS = l_format_db_sql_constraints_nd(DBFm,Table, false, FDL)],

        file5x::writef("\n  %-14s %-12s%s","pdcdeleted", NumDefDeleted, attrPdcDeleted(DBFm, Table)),
        l_format_db_sql_number(DBFm,10, NumDefLastTrans),
        file5x::writef(",\n  %-14s %-12s%s","pdclasttrans", NumDefLastTrans, attrPdcLasttrans(DBFm, Table)),
            l_format_db_sql_number(DBFm,10, NumDefSession),
            file5x::writef(",\n  %-14s %-12s%s","pdcsession", NumDefSession, attrPdcSession(DBFm, Table)),
        delimlist(CSL,",\n", S2),
        if not (S2 = "") then
            file5x::write(",\n")
        end if,
        file5x::write(S2,")"),
        writeIndexOrganizedTableClause(DBFm, Table),
        writeLobStorageClause(DBFm, Table, FDL, false),
        write_simulation_view(DBFm, Table, FDL, false),
        write_table_comment(DBFm, Table, ColComments),
        write_il_index(DBFm, Table, FDL, TableProperties),
        write_nui_index(DBFm, Table),
        if TableDefType = normal then
            write_simpleview(DBFm, Table, FDL, true),
            write_simpleview(DBFm, Table, FDL, false)
        end if,
        if DBFm = oracle_format and tableComment = true then
            file5x::write("/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */\nalter table ", tableNameWithPrefix(Table),  "  allocate extent", sqlTerminator,"\n")
        end if,
        TabledefType = normal,
        if string::equalIgnoreCase(Table, "sysversion") then
            sysversionInsert(DBFm, generatorScope)
        end if
    end if,
    fail.
  l_format_db_sql_table_create(DBFm, Table, historic) :-
    file5x::write("\n\nprompt creating table ", Table, "\n"),
    FDL = fielddef_dt(Table, _),
    write_table_prefix(DBFm, Table),
    file5x::write("create table ",Table,"(\n"),
      formatSqlFDL(DBFm, Table, FDL, historic, _),
      file5x::write(","),

      AttrsStFrom = formatSqlFieldDetails(DBFm, Table, "pdclasttransfrom", true, integers, number, free, dbtools::none/*noDefault*/, dbtools::none, "", "", "", normal),
      AttrsStrTo = formatSqlFieldDetails(DBFm, Table, "pdclasttransto", true, integers, number, dbtools::null, dbtools::none/*noDefault*/, dbtools::none, "", "", "", normal),
      AttrsDateFrom = formatSqlFieldDetails(DBFm, Table, "pdcwhenhist", true, datetime, offset(minutoffset), dbtools::null,dbtools::none/*noDefault*/, dbtools::none, "", "", "", normal),
      AttrsConnectionid = formatSqlFieldDetails(DBFm, Table, "pdcsession", true, integers, number, dbtools::null, dbtools::none/*noDefault*/, dbtools::none, "", "", "", normal),


      l_format_db_sql_number(DBFm,10, NumDefLastTrans),
      PdcWhenDBType = l_format_db_sql_type(DBFm, Table, "pdcwhenhist", datetime, 10, []),

      file5x::writef("\n  %-14s %-12s%s,","pdclasttransfrom", NumDefLastTrans, AttrsStFrom),
      file5x::writef("\n  %-14s %-12s%s,","pdclasttransto", NumDefLastTrans, AttrsStrTo),
      file5x::writef("\n  %-14s %-12s%s,","pdcwhenhist", PdcWhenDBType, AttrsDateFrom),
      file5x::writef("\n  %-14s %-12s%s","pdcsession", NumDefLastTrans, AttrsConnectionid),
      file5x::write(")", sqlTerminator,"\n\n"),
      string::equalIgnoreCase(Table, "sysversion"),
      l_format_db_sql_number(DBFm, 1, NumDefDeleted),

      file5x::write("create table sysversion_hist(\n"),
      formatSqlFDL(DBFm, Table, FDL, normal,  _),

      file5x::writef(",\n  %-14s %-12s%s","pdcdeleted", NumDefDeleted,attrPdcDeleted(DBFm, Table)),
      file5x::writef(",\n  %-14s %-12s%s","pdclasttrans", NumDefLastTrans, attrPdcLasttrans(DBFm, Table)),
      file5x::writef(",\n  %-14s %-12s%s","pdcsession", NumDefLastTrans, attrPdcSession(DBFm, Table)),
      file5x::writef(")\n/\n"),

      version_comment_def(staffScope, Version, _),
      file5x::write("\ninsert into sysversion_hist(name, version, pdcdeleted, pdclasttrans) values('staffdb', '", Version, "',0,0)", sqlTerminator,"\ncommit", sqlTerminator,"\n"),

      TableNameType = l_format_db_sql_type(DBFm, "historic_on", "table_name", strings, 30, []),
      TablenameAttr = formatSqlFieldDetails(DBFm, "historic_on", "table_name", true, strings, text(30), mandatory,dbtools::none/*noDefault*/, dbtools::none, "", "",  "", normal),
      file5x::write("\ncreate table ","historic_on","(\n"),
      file5x::writef("  %-14s %-12s%s","table_name", TableNameType, TablenameAttr),
      file5x::write(")\n/\n"),

    fail.
  l_format_db_sql_table_create(_,_,_).

class predicates
    sysversionInsert:(database_output_format, scope GeneratorScope).
clauses
    sysversionInsert(_, admDBInStaffDBScope) :-
        !,
        if version_def(staffScope, Version, _) then else Version = "#insert staff version#" end if,
        file5x::write("\ninsert into sysversion (name, version, pdcdeleted, pdclasttrans) values('", staffForAdmDbScope_name, "','", Version, "', 0,0)",sqlTerminator," /* used by the web */\n").
    sysversionInsert(DBFM, GeneratorScope) :-
        version_def(GeneratorScope, Version, _),
        !,
        if sysversion_table_name_fact(SysversionTable) and system_table_def(SysversionTable,_,_,_,_, FDL) then
            file5x::write("\ninsert into ",SysversionTable,"(",string::concatWithDelimiter([fieldname_map(DBFM, dbtools::getfieldname(FD))|| FD in FDL],","),") values('",
                    Version, "'", if list::length(FDL) > 1 then "," else "" end if, string::concatWithDelimiter([defaultValueStr(DBFM, getValueType(FDR), dbtools::getDefault(FDR), dbtools::getfieldname(FDR), getMandatoryUI(FDR))|| list::memberIndex_nd(FDR, Index, FDL) and Index > 0], ","),")",sqlTerminator, "\n") % only version
        else
            file5x::write("\ninsert into sysversion (name, version, pdcdeleted, pdclasttrans, pdcsession) values('", string::replaceAll(string::toLowerCase(strings::toStringNoEmptyParenthesis(GeneratorScope)),"scope","db") , "','", Version, "', 0,0,0)",sqlTerminator,"\n")
        end if.
    sysversionInsert(_,GeneratorScope) :-
            file5x::write("## no sysversion for scope: ", GeneratorScope,"\n").

class predicates
      l_format_db_sql_table_constr : (
          database_output_format DBFm,table,fieldDef_List,dbconstraint, string)
       determ(i,i,i,i,o).
      indexstr_generate : (database_output_format DBFm, string S1, string S2)
      procedure (i,i,o).
      index_maxlen : (database_output_format DBFm, integer MaxLen)
      procedure (i,o).
   class predicates
          l_format_fieldlist : (
              fielddef_list, field_list, string Inp, string Outp)
           determ(i,i,i,o).


    clauses
    l_format_db_sql_constraints_nd(DBFm,Table,IsSystemTable, _) = S3 :-
      index_def(Table,Index,true, IFDL),
       IndexFieldNames = indexfieldist_fieldNameList(IFDL),
       Table == Index,
        not(databaseindex_def(Table,_, _, true,_, _)),
        PKName = string::concat("pk_", Table),
        indexstr_generate(DBFm,PKName, IndexPrefix),
        S1 = string::format(" constraint %\n        primary key (", IndexPrefix),
        IF = string::concatWithDelimiter(fieldname_map_list(DBFm, IndexFieldNames), ", "),
        S3 = string::concat(S1, extraFirstFieldName(Table, IsSystemTable), IF,")").
    l_format_db_sql_constraints_nd(DBFm,Table,IsSystemTable, _) = S3:-
        databaseindex_def(Table,PKName,_, true,_,FL),
        indexstr_generate(DBFm,PKName, IndexPrefix),
        delimlist(fieldname_map_list(DBFm, Fl),", ",FLStr),
        S3 = string::format(" constraint %\n        primary key (%s%s) %", IndexPrefix, extraFirstFieldName(Table, IsSystemTable), FLStr, if tableComment = true then " /* defined as databasekey */ " else "" end if).
    l_format_db_sql_constraints_nd(DBFm,Table,_,FDL) = S3 :-
      constraint_def(Con),
        l_format_db_sql_table_constr(DBFm,Table,FDL,Con, S3).
/*
    l_format_db_sql_constraints_nd(DBFm,Table,FDL, S3) :-
    fail,
      index_def(_DbSh,Table, Index,false,false,IFL,_),
        not(databaseindex_def(Table,Index, _, _,_)),
        UniqueIndexName = string::concat("ui_", Index),
        indexstr_generate(DBFm,UniqueIndexName, IndexPrefix),
        S1 = string::format("  constraint %\n        unique (",IndexPrefix),
        IF = string::concatWithDelimiter(fieldname_map_list(DBFM, index_fieldname_list(FDL,IFL)), ", "),
        S3 = string::concat(S1, IF,")\n").
*/

  clauses
    write_il_index(DBFM, Table, FDL, TableProperties) :-
        if string::length(Table) > 27 and string::front(Table, 27, IndexTableName27, _) then
        else
            IndexTableName27 = Table
        end if,
        write_il_index(DBFM, Table, IndexTableName27, FDL, TableProperties).


  clauses
    write_il_index(DBFM, Table, _, _, _) :-
        IndexName = string::concat("il_", Table),
        write_index_prefix(DBFM, Table, false, IndexName),
        fail.
    write_il_index(_, Table, IndexTableName27, _, TableProperties) :-
        hasObjectProperty("simpleIL", TableProperties),
        !,
        Sql = string::format("create index il_%s on %s(%spdclasttrans);", IndexTableName27, tableNameWithPrefix(Table), extraFirstFieldName(Table)),
      file5x::write(Sql,"\n").
    write_il_index(DBFM, Table, IndexTableName27, FieldDef_List, _) :-
      member_nd(FieldName, ["personid","status"]),
        tryGetFieldByName(FieldName, FieldDef_List, Field, _),
        Field = 1,
        !,
        Sql = string::format("create index il_%s on %s(%spdclasttrans, %s)%", IndexTableName27, tableNameWithPrefix(Table), extraFirstFieldName(Table), fieldname_map(DBFM, FieldName), sqlTerminator),
        file5x::write(Sql,"\n").
    write_il_index(DBFM, Table, IndexTableName27, FieldDef_List, _) :-
      member_nd(FieldName, ["personid","status"]),
        tryGetFieldByName("planid", FieldDef_List, PlanIdField, _),
        PlanIdField = 1,
        tryGetFieldByName(FieldName, FieldDef_List, Field, _),
        Field = 2,
        !,
        Sql = string::format("create index il_%s on %s(%spdclasttrans, %s)%", IndexTableName27, tableNameWithPrefix(Table), extraFirstFieldName(Table), fieldname_map(DBFM, FieldName), sqlTerminator),
        file5x::write(Sql,"\n").
    write_il_index(_, Table, IndexTableName27, _, _) :-
      Sql = string::format("create index il_%s on %s(%spdclasttrans)%", IndexTableName27, tableNameWithPrefix(Table), extraFirstFieldName(Table), sqlTerminator),
      file5x::write(Sql,"\n").


      index_maxlen(oracle_format, 30) :-
        !.
      index_maxlen(_, 50).

      class predicates
        indexstr_generate2 : (string S1, integer Len, integer MaxLen, string S2)
        procedure (i,i,i,o).

      clauses
      indexstr_generate(DBFm,S1, S2) :-
        Len = string::length(S1),
        index_maxlen(DBFm, MaxLen),
        indexstr_generate2(S1, Len, MaxLen, S2).

        indexstr_generate2(S, Len, MaxLen, S) :-
          Len <= MaxLen,
          !.
        indexstr_generate2(S1, _, MaxLen, S3) :-
          N = getNewNumber(),
          SN = toString(N),
          LenN = string::length(SN),
          LenN <= MaxLen,
          LenFront = MaxLen - LenN,
          string5x::frontstr(LenFront, S1, S2, _),
          !,
          S3 = string::concat(S2, SN).
        indexstr_generate2(S1, _, MaxLen, _) :-
          exception::raise_error(S1, MaxLen).

        clauses
        l_format_db_sql_table_constr(DBFm,Table,FDL,foreign_key(FKName,Table,FL,ForTable,ForFL), S4) :-
          !,
          indexstr_generate(DBFm,FKName, FKNamePrefix),
          concatlist([",\n","  constraint ",FKNamePrefix,"\n    foreign key ("], S1),
          l_format_fieldlist(FDL, FL, S1, S2),
          ForFDL = fielddef_dt(ForTable,_),
          !,
          concatlist([S2,")\n    references ",ForTable,"("], S3),
          l_format_fieldlist(ForFDL,ForFL,S3, S4),
          S4 = string::concat(S3,")").
        % So far other constraints are not handled
        l_format_db_sql_table_constr(_DBFm,_Table,_FDL,_Constraint, "").


          class predicates
            l_format_fieldlist1 : (
                fielddef_list, field_list, string, string)
             determ(i,i,i,o).

          clauses
          l_format_fieldlist(FDL,[I1|IL],S1, S3) :-
            getFieldInfo(FN,_,_, FDL,I1),
            S2 = string::concat(S1,Fn),
            l_format_fieldlist1(FDL,IL,S2, S3).
          l_format_fieldlist(_,[],S, S).

            l_format_fieldlist1(_,[],S, S) :-
              !.
            l_format_fieldlist1(FDL,L,S1, S3) :-
              S2 = string::concat(S1,", "),
              l_format_fieldlist(FDL,L,S2, S3).

class predicates
    oneRowSqlValue:(database_output_format DBFm, fielddef) -> string.
clauses
    oneRowSqlValue(Format, FD) = Str :-
        Type=getValueType(FD),
        Str =
            if Type = strings then "'x'"
            elseif Type = binaries then if Format= oracle_format then "'F0'" else "0xF0" end if
            elseif Type = datetime then if Format= oracle_format then "sysdate" else "GETDATE()" end if
            else "0"
            end if.

class predicates
    formatSqlFDL : (database_output_format DBFm, table Table, fielddef_list, tabledefType TabledefType, string* ColComments [out]).
clauses
    formatSqlFDL(DBFm, Table, [F], TabledefType, [Comment]) :-
        !,
        if TabledefType = normal then oneRowSqlStream:write(oneRowSqlValue(DBFm, F)) end if,
        Comment = formatSqlFD(DBFm, Table, true, F, TabledefType, false, false).
    formatSqlFDL(DBFm, Table, [F|Tl], TabledefType, [Comment|CommentList]) :-
        !,
        if TabledefType = normal then oneRowSqlStream:write(oneRowSqlValue(DBFm, F),",") end if,
        Comment = formatSqlFD(DBFm, Table, true, F, TabledefType, true, true),
        file5x::write("\n"),
        formatSqlFDL(DBFm, Table, Tl, TabledefType, CommentList).
    formatSqlFDL(_,_, [], _, []).

class predicates
    formatSqlFD : (database_output_format DBFm, table Table, boolean WithNotNull, fielddef FD, tabledefType TabledefType, boolean WithComma, boolean WithComment) -> string Comment.
clauses
    formatSqlFD(DBFm, Table, WithNotNull, FD, TabledefType, WithComma, WithComment) = Comment :-
        OT = l_format_db_sql_type(DBFm, Table, FD),
        FN = getFieldName(FD),
        l_format_field_comment(DBFm, Table, FD, Comment, LineComment),
        file5x::writef("  %-14s %-12s",fieldname_map(DBFM, FN), OT),
        WithCommaStr = if WithComma	= true then "," else "" end if,
        UseLineComment = if WithComment = true then LineComment else "" end if,
        OptionsStr = formatSqlFieldDetails(DBFm, Table, FD, WithNotNull, UseLineComment, "", WithCommaStr, TabledefType),
        file5x::write(OptionsStr).

class predicates
    varchar: (database_output_format) -> string.
clauses
    varchar(DBFormat) = Varchar :-
        varchar_db(DBFormat, Varchar),
        !.
    varchar(oracle_format) = "varchar2".
    varchar(ms_sql_format) = "varchar".

class predicates
    getIntegerType: (database_output_format) -> string.
clauses
    getIntegerType(DBFormat) = IntegerType :-
        integer_db(DBFormat, IntegerType),
        !.
    getIntegerType(DBFm) = FM :-
        l_format_db_sql_number(DBFm,10, FM).


class predicates
    l_format_db_sql_type : (database_output_format DBFm, string Table, fieldDef) -> string FM.
clauses
    l_format_db_sql_type(DBFm,Table,dbtools::field(FN, _, Type,ILen, _PrologType, _, _, _, _,_,_, FPL,_)) = l_format_db_sql_type(DBFm,Table,FN, Type, ILen, FPL).

class predicates
    l_format_db_sql_type : (database_output_format DBFm, string Table, string FieldName, valuetype VT, integer Len, dbtools::commonProperty_List) -> string FM.
clauses
      l_format_db_sql_type(DBFm,_,_,integers, Len, _) = getIntegerType(DBFm) :-
        Len > 5,
        !.
      l_format_db_sql_type(DBFm,_,_,integers,_Len, _) = FM :-
        !,
        l_format_db_sql_number(DBFm,5, FM).
      l_format_db_sql_type(DBFm,_,_,VT,_, _) = getIntegerType(DBFm):-
        VT in [ulongs],
        !.
      % Oracle
      l_format_db_sql_type(oracle_format,_,_,reals, _, _) ="number(20,5)" :-
        !.
      l_format_db_sql_type(oracle_format,_,_,datetime,  _,_) ="date" :-
        !.
      l_format_db_sql_type(ms_sql_format,_,_,datetime, _, _) ="datetime" :-
        !.
      l_format_db_sql_type(oracle_format,_,_, strings, 0, _) = OT :-
        !,
        OT = "clob".
      l_format_db_sql_type(oracle_format,_,_, strings, L0,  FPL) = OT :-
        L0 <= 4000,
        Is4Kfield = if dbtools::fieldProperty(S) in FPL and string::equalIgnoreCase(crypt_property, S) then true else false end if,
        L = if Is4Kfield = true then 3999 else L0 end if,
        !,
        OT = string::format("%(%d%s)", varchar(oracle_format), L, varcharLengthUnitProperty).
      l_format_db_sql_type(oracle_format,_,_, binaries, L,  _ ) = string::write("raw(", L,")") :-
        (L>0 and L<=2000),
        !.
      l_format_db_sql_type(oracle_format,_,_, binaries, _,  _ ) = "blob" :-
        !.
      % MYSQL
      % MS SQL
      l_format_db_sql_type(ms_sql_format,_,_, strings, 0,  _ ) = string::format("%(max)", varchar(ms_sql_format)) :-
        !.
      l_format_db_sql_type(ms_sql_format,_,_, strings, L0, FPL)=  OT :-
        L0 <= 4000,
        Is4Kfield = if dbtools::fieldProperty(S) in FPL and string::equalIgnoreCase(crypt_property, S) then true else false end if,
        L = if Is4Kfield = true then 3999 else L0 end if,
        !,
        OT = string::format("%(%)",varchar(ms_sql_format), L).
      l_format_db_sql_type(ms_sql_format, _,_FieldName,binaries,L,  _)=string::write("varbinary(", L,")") :-
        (L>0 and L<=8000),
        !.
      l_format_db_sql_type(ms_sql_format, _,_FieldName,binaries,_,  _)="varbinary(max)" :-
        !.
      % MS SQL and other
      l_format_db_sql_type(_,_,_,reals,_, _) ="float":-
        !.
      l_format_db_sql_type(DBFm, Table, FieldName, VT, L,  _) = _:-
        DBFmStr = toString(DBFm),
        VTStr = toString(VT),
        Length = string::format("length : %", L),
        file5x::write("Illegal type: ",VTStr,"(",Length,") for field ",FieldName," in table ",Table," using ",DBFmStr," format\n"),
        exception::raise_error( Table, FieldName,DBFmStr,VTStr, Length).

clauses
    l_format_db_sql_number(oracle_format,Len, FM) :-
        !,
        FM = string::format("number(%)",Len).
    l_format_db_sql_number(_,Len, FM) :-
        FM = string::format("numeric(%,0)",Len).
class predicates
    formatFieldDefault:(database_output_format, string Table, string FieldName, valueType, field_default OptDefault) -> string.
clauses
    formatFieldDefault(_, _, _, _, default(val::null_value)) = "" :-
        !.
    formatFieldDefault(ms_sql_format, Table, FieldName, ValueType, OptDefault) = Result :-
        if OptDefault = default(Default) and not(ValueType = datetime) then
            DefaultStr = tool_value_str(Default,quotes)
        elseif ValueType = datetime and OptDefault = function(Function) and _ = string::search(Function, "now") then
            DefaultStr = "GETDATE()"
        else
            fail
        end if,
        !,
        C = string::format(" constraint %_%_default", Table, fieldname_map(ms_sql_format, FieldName)),
        concatlist([C, " default ",DefaultStr], Result).
    formatFieldDefault(oracle_format, _, _, ValueType, OptDefault) = Result :-
        if OptDefault = default(Default) and not(ValueType = datetime) then
            DefaultStr = tool_value_str(Default,quotes)
        elseif ValueType = datetime and OptDefault = function(Function) and _ = string::search(Function, "now") then
            DefaultStr = "sysdate"
        else
            fail
        end if,
        !,
        concatlist([" default ",DefaultStr], Result ).
    formatFieldDefault(_,_, _,_,_) = "" :-
        !.

class predicates
    formatSqlFieldDetails : (database_output_format DBFm, table, fielddef, boolean WithNotNull, string LineComment, string Inp, string WithComma, tabledefType TabledefType) -> string.
clauses
    formatSqlFieldDetails(DBFm, Table, dbtools::field(FieldName, _, ValueType,_, PrologValueType, _, OptMandatory, _, OptDefault, Reference, _, _,_), WithNotNull, LineComment, Inp, WithComma, TabledefType) =
            formatSqlFieldDetails(DBFm, Table, FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, OptDefault, Reference, LineComment, INP, WithComma, TabledefType) .


class predicates
    formatSqlFieldDetails : (database_output_format DBFm, table, string FieldName, boolean WithNotNull, valueType, metaValueType, mandatoryUI Mandatory, field_default OptDefault, fieldreference, string LineComment, string Inp, string WithComma, tabledefType TabledefType) -> string.
clauses
        formatSqlFieldDetails(oracle_format, Table,FieldName, _,_,_,_, identity(Sequence), _,_,_,_,_) = _ :-
            assert(identity_trigger(Table,FieldName, Sequence)),
            fail.
        formatSqlFieldDetails(ms_sql_format, Table,FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, identity(_), Reference, LineComment, S1, WithComma, TabledefType) = S4 :-
            !,
            concatlist([S1," identity(1,1) "], S3),
            S4 = formatSqlFieldDetails(ms_sql_format,Table,FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, sequence("")/*noDefault*/, Reference, LineComment, S3, WithComma, TabledefType).
      % add default
        formatSqlFieldDetails(DBFm,Table, FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, OptDefault, Reference, LineComment, S1, WithComma, TabledefType) = S4 :-
            if OptDefault = sequence(_) or OptDefault = manualsequence(_) or OptDefault = dbtools::none then
                fail
            end if,
            !,
            S4 = formatSqlFieldDetails(oracle_format,Table,FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, if OptDefault = function(_) then sequence("") else dbtools::none end if/*noDefault*/, Reference, LineComment, string::concat(S1, formatFieldDefault(DBFm,Table, FieldName, ValueType, OptDefault)), WithComma, TabledefType).
        formatSqlFieldDetails(DBFm, Table,FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, function(_), Reference, LineComment, S1, WithComma, TabledefType) = X :-
            !,
            X = formatSqlFieldDetails(DBFm, Table,FieldName, WithNotNull, ValueType, PrologValueType, OptMandatory, dbtools::none, Reference, LineComment, S1, WithComma, TabledefType).
        % add null
        formatSqlFieldDetails(_,_,_, _, _, _, dbtools::null, _, _, LineComment, S1, WithComma, _) = S4 :-
            !,
            concatlist([S1," null", WithComma, LineComment], S4).
        formatSqlFieldDetails(_,_,_, _, FType, _, free, Default, Reference, LineComment, S1, WithComma, _) = S2 :-
            if Default = sequence(_) or Default = manualsequence(_) then
                fail
            end if,
            FType in [strings, binaries],
            (Reference in [dbtools::none] or Reference = dbtools::embeddedReferences(_)),
            !,
            concatlist([S1, WithComma, LineComment], S2).
        formatSqlFieldDetails(_,_, _,_, _, _, _, _, _, LineComment, S1, WithComma, historic) = S2 :- % default null in historic tables
            !,
            concatlist([S1," null", WithComma, LineComment], S2).
        formatSqlFieldDetails(_, _,_, false, _, _, _, _, _, LineComment, S1, WithComma, _) = S2 :- % dont return Not NULL
            !,
            concatlist([S1, WithComma, LineComment], S2).
        formatSqlFieldDetails(_, _,_, _, _, _, _, _, _, LineComment, S1, WithComma, _) = S2 :- % default is not null
            concatlist([S1," not null", WithComma, LineComment], S2).

clauses
  write_identity_trigger(oracle_format, Table) :-
    retract(identity_trigger(Table, Field, Sequence)),
    retract(identity_def(Sequence)),
    !,
    file5x::write("create sequence seq_", Sequence, " Start With 3601",sqlTerminator,"\n\n"),
    file5x::write("create or replace trigger trg_id_", Table, "\n"),
    file5x::write("  before insert on ", Table, "\n"),
    file5x::write("  for each row\n"),
    file5x::write("  begin\n"),
    file5x::write("    select seq_", Sequence, ".nextval into :new.", Field, " from dual;\n"),
    file5x::write("  end;\n/\n\n").
  write_identity_trigger(_,_).

% write_nui_index ------------------------------------------------------------------


clauses
  write_index_prefix(oracle_format, _, _, _) :-
    !.
  write_index_prefix(_, TableName, ExistsClause, IndexName) :-
    if ExistsClause = true then
        Not = ""
    else
        Not = "not"
    end if,
    file5x::write("if ", Not," exists (select * from dbo.sysindexes where name = '", IndexName, "'  and id = object_id('", tableNameWithPrefix(TableName), "'))\n"),
    if ExistsClause = false then
        file5x::write("if exists (select * from dbo.sysobjects where id =  object_id('", tableNameWithPrefix(TableName), "')) -- test that table exists\n")
    end if.

clauses
  write_table_prefix(oracle_format, _) :-
    !.
  write_table_prefix(_, TableName) :-
    file5x::write("if not exists (select * from dbo.sysobjects where id = object_id('", tableNameWithPrefix(TableName), "'))\n").

clauses
    write_nui_index(DBFM, Table) :-
        databaseindex_def(Table, Index, _, false, _, _),
          write_nui_index(DBFM, Table,  Index),
          fail.
    write_nui_index(_, _).
clauses
    write_nui_index(DBFM, Table, Index) :-
        databaseindex_def(Table, Index, CommentList, false, UniqueIndex, IFL),
          delimlist(CommentList, " */\n/* ", Comment),
          CommentStr = string::format("/* % */\n", Comment),
          delimlist(fieldname_map_list(DBFm, IFL),",", IFLStr),
          TheCommentStr = eq_if_then_else(Comment, "", "", CommentStr),
        if tableComment = true then
            file5x::write(TheCommentStr)
        end if,
        IsSystemTable = if system_table_def(Table, _,_,_,_,_) then true else false end if,
        UniqueIndexStr = if UniqueIndex = true then "unique " else "" end if,
        IndexText = string::write("create ",UniqueIndexStr, "index ", Index," on ", tableNameWithPrefix(Table), "(", extraFirstFieldName(Table, IsSystemTable), IFLStr, ")"),
        if DBFM = oracle_format then
            file5x::write("begin\n  execute immediate '",IndexText, "';\nexception when others then null;\nend;\n/\n")
        else
            write_index_prefix(DBFM, Table, false, Index),
            file5x::write(IndexText, ";\n\n")
        end if,
        fail.
    write_nui_index(_,_,_).

% ---------------------------------------------------------------------------------

% END =============================================================

class predicates
  l_format_db_sql_upgrade_write_file : (database_output_format, string FileName, string OldVersion, string NewVersion, string Comment, string OldVersionNoDot, string VersionNoDot, tabledefType TabledefType).

clauses
  l_format_db_sql_index(DBFM, Path, PostFix, normal) :-
    DBFM = oracle_format,
    !,
    file5x::filenamepath(FullFilename, Path, string::format("indexdef%s.sql", PostFix)),
    l_make_writable(FullFilename),
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),

    l_format_db_sql_index_inner(DBFM),

    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n").
  l_format_db_sql_index(_,_, _,_).

clauses
    l_format_db_sql_index_inner(oracle_format) :-
      file5x::write("create or replace procedure pdc_create_index(indexname in varchar2, uniq in varchar2, tablename in varchar2, columnlist in varchar2) is\n"),
      file5x::write("  ic number;\n"),
      file5x::write("  C2 INTEGER := DBMS_SQL.OPEN_CURSOR;\n"),
      file5x::write("  fdbk INTEGER;\n"),
      file5x::write("  uniquetxt varchar2(20);\n"),
      file5x::write("begin\n"),
      file5x::write("  if uniq is not null then\n"),
      file5x::write("    uniquetxt := ' UNIQUE ';\n"),
      file5x::write("  else\n"),
      file5x::write("    uniquetxt := ' ';\n"),
      file5x::write("  end if;\n"),
      file5x::write("  select count(*) into ic from user_indexes where index_name = UPPER(indexname) ;\n"),
      file5x::write("  if (ic = 0) then\n"),
      file5x::write("    DBMS_SQL.PARSE(C2, 'create'|| uniquetxt||'index ' || indexname|| ' on ' || tablename || '('||columnlist||')', DBMS_SQL.NATIVE);\n"),
      file5x::write("    fdbk := DBMS_SQL.EXECUTE (C2);\n"),
      file5x::write("    DBMS_SQL.CLOSE_CURSOR (C2);   \n"),
      file5x::write("    DBMS_OUTPUT.PUT_LINE(uniquetxt||upper(indexname)||' CREATED');\n"),
      file5x::write("  ELSE\n"),
      file5x::write("    DBMS_OUTPUT.PUT_LINE(uniquetxt||upper(indexname)||' EXISTS');\n"),
      file5x::write("  end if;\n"),
      file5x::write("end;\n"),
      file5x::write("/\n"),
      file5x::write("\n"),
      fail.
    l_format_db_sql_index_inner(oracle_format) :-
        databaseindex_def(Table, Index, CommentList, false, _, IFL),
          delimlist(CommentList, " */\n/* ", Comment),
          CommentStr = string::format("/* % */\n", Comment),
          delimlist(fieldname_map_list(oracle_format, IFL),",", IFLStr),
          TheCommentStr = eq_if_then_else(Comment, "", "", CommentStr),
    file5x::write(TheCommentStr, "EXEC PDC_CREATE_INDEX('",Index,"','','",tableNameWithPrefix(Table),"','", IFLStr, "');\n\n"),
	fail.
    l_format_db_sql_index_inner(_).

clauses
  l_format_db_sql_null_default(oracle_format, Path, PostFix, normal) :-
    !,
    l_format_db_sql_null_default1(oracle_format, Path, PostFix, true),
    l_format_db_sql_null_default1(oracle_format, Path, PostFix, false).
  l_format_db_sql_null_default(ms_sql_format, Path, PostFix, normal) :-
    !,
    l_format_db_sql_null_default1(ms_sql_format, Path, PostFix, true),
    l_format_db_sql_null_default1(ms_sql_format, Path, PostFix, false).
  l_format_db_sql_null_default(_,_,_,_).

clauses
  l_format_db_sql_null_default1(DBFM, Path, PostFix, NumericTypes) :-
    Prefix2 = eq_if_then_else(NumericTypes, true, "", "char_"),
    Filename = string::format("%sdefault_and_null%s.sql", Prefix2, PostFix),
    file5x::filenamepath(FullFilename, Path, FileName),
    l_make_writable(FullFilename),
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),
    write_validate_column(DBFM),
    write_validate_inner(DBFM, FileName, NumericTypes),
    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n").

clauses
    write_validate_inner(oracle_format, _, _) :-
        file5x::write("CREATE OR REPLACE PROCEDURE update_database(cDoIt in varchar2) IS\n"),
        file5x::write("begin\n"),
        fail.
write_validate_inner(DBFM, _, NumericTypes) :-
     Table = tablename_nd(),
        list::isMember(generatorScope, scopeList(Table)),
            FielddefList = fielddef_dt(Table, _),
            member_nd(Field, FielddefList),
                Field = dbtools::field(FieldName, _, ValueType, Length, _, _, OptMandatory, _, OptDefault,_, _,_,_),
                    write_validate_column_field(DBFM, NumericTypes, Table, false, FieldName, ValueType, Length, OptMandatory, OptDefault),
                fail.
write_validate_inner(DBFM, _, NumericTypes) :-
   system_table_def(Table, _, ScopeList, _, TableProperties, FielddefList),
       list::isMember(generatorScope, ScopeList),
      if DBFm = oracle_format and hasObjectProperty("onlyMSSql", TableProperties) then
        file5x::write("-- ", tableNameWithPrefix(Table), " only exists on MS Sql Server\n"),
        fail
     end if,
     member_nd(Field, FielddefList),
       Field = dbtools::field(FieldName, _, ValueType, Length, _, _, OptMandatory, _, OptDefault,_,_,_,_),
       write_validate_column_field(DBFM, NumericTypes, Table, true, FieldName, ValueType, Length, OptMandatory, OptDefault),
       fail.
write_validate_inner(oracle_format, _, _) :-
        !,
        file5x::write("end;\n/\nset serveroutput on size 60000\nexec update_database('N');\n-- use 'Y' for immidate changes\n").
write_validate_inner(ms_sql_format, _, _) :-
  file5x::write("/* not implementet  full for ms sql server */\n").


class predicates
  getNull: (valueType, mandatoryUI Mandatory) -> string.
clauses
    getNull(strings, free) = "Y" :-
        !.
    getNull(strings, dbtools::null) =  "Y" :-
        !.
    getNull(_, _) =  "N".

class predicates
    getDefaultString:(field_default OptDefault) -> string.
clauses
    getDefaultString(default(Value)) = tool_value_str(Value,noquotes) :-
        !.
    getDefaultString(_) = "null".
clauses
  write_validate_column_field(_,_,_,_,_, datetime, _, _, _) :-
    !.
  write_validate_column_field(_,true,_,_,_, strings, _, _, _) :-
    !.
  write_validate_column_field(_,false,_,_,_, ValueType, _, _, _) :-
    not(ValueType = strings),
    !.
  write_validate_column_field(oracle_format, _, Table, IsSystemTable, FieldName, ValueType, Length, OptMandatory, OptDefault) :-
    !,
    Null = getNull(ValueType, OptMandatory),
    Default = getDefaultString(OptDefault),
    if IsSystemTable	= true then
        file5x::write("--")
    end if,
    file5x::write("    validateColumn(cDoIt, '",  tableNameWithPrefix(Table), "','", fieldname_map(oracle_format, FieldName), "', ",Length, ", '", Null, "', ", Default, ");\n").
  write_validate_column_field(_,_,_,_, _, _, _,free, dbtools::none/*noDefault*/) :-
    !.
  write_validate_column_field(_,_,_,_,_,_,_,_,_).


clauses

  l_format_db_sql_upgrade(_,_,_, blob) :-
    !.
  l_format_db_sql_upgrade(DBFM, Path, PostFix, TabledefType) :-
    old_version_def(generatorScopeSimpleAdm, OldVersion),
    version_comment_def(generatorScopeSimpleAdm, Version, Comment),
    replace_char_string('.', "", OldVersion, OldVersionNoDot),
    replace_char_string('.', "", Version, VersionNoDot),
    !,
    if TabledefType = historic then
        TabledefPostfix = "_hist"
    elseif TabledefType = blob then
        TabledefPostfix = "_blob"
    else
        TabledefPostfix = filenameSuffix
    end if,
    Filename = string::format("%sto%s%s%s.sql", OldVersionNoDot, VersionNoDot, PostFix, TabledefPostfix),
    file5x::filenamepath(FullFilename, Path, FileName),
    l_make_writable(FullFilename),
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),
    l_format_db_sql_upgrade_write_file(DBFM, FileName, OldVersion, Version, Comment, OldVersionNoDot, VersionNoDot, TabledefType),
    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n"),
    if warning_Line(_), ! then
        FileData = file::readString(FullFilename, IsUnicode),
        Warnings = string::concatWithDelimiter([L|| retract(warning_Line(L))], "\n"),
        file::writeString(FullFilename, string::concat(Warnings, "\n", FileData), IsUnicode)
    end if.
  l_format_db_sql_upgrade(_,_,_,_).

clauses
  l_format_db_sql_ansipadding(DBFM, Path, PostFix, TabledefType) :-
    if TabledefType = historic then
        TabledefPostfix = "_hist"
    elseif TabledefType = blob then
        fail
    else
        TabledefPostfix = ""
    end if,
    Filename = string::format("table_change%s%s.sql", PostFix, TabledefPostfix),
    file5x::filenamepath(FullFilename, Path, Filename),
    l_make_writable(FullFilename),
    !,
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),
    file5x::write("--", PostFix, "\n"),
    l_format_changed_tables(DBFM, TabledefType),
    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n").
  l_format_db_sql_ansipadding(_,_,_,_).

clauses
  l_format_db_sql_historic_triggers(DBFM, Path, FULL, historic) :-
    if Full = true then
        Filename = "tabledef_historytriggers.sql"
    else
        Filename = "tabledef_history_diff_triggers.sql"
    end if,
    file5x::filenamepath(FullFilename, Path, Filename),
    l_make_writable(FullFilename),
    !,
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),
    l_format_db_sql_historic_triggers_body(DBFM, FULL),
    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n").
  l_format_db_sql_historic_triggers(_,_,_,_).

class predicates
 l_format_db_sql_historic_triggers_grant_inner : ()  procedure().
clauses
  l_format_db_sql_historic_triggers_grant_inner() :-
    file5x::write("/* script for granting staff schema access to history schema *\n"),
    file5x::write("/* to be runned in history schema */\n"),
    file5x::write("select '&&StaffSchema' from dual;\n"),
    file5x::write("\nset verify off\n"),

    file5x::write("set timing off\nspool stop.sql\nselect 'exit'  \"--nothist\"  from dual where not exists(select * from user_tables where table_name = 'SYSVERSION_HIST');\nspool off\n@stop.sql\nset timing on\n\n"),
    file5x::write("grant select on historic_on to &&StaffSchema;\n"),
    file5x::write("grant select on sysversion_hist to &&StaffSchema;\n\n"),
    TableName = tablename_nd(),
       file5x::write("grant insert on ", Tablename, " to &&StaffSchema;\n"),
       fail.
  l_format_db_sql_historic_triggers_grant_inner() :-
    file5x::write("/* end script for granting staff schema access to history schema */\n").

clauses
  l_format_db_sql_historic_triggers_grant(oracle_format, Path, historic) :-
    file5x::filenamepath(FullFilename, Path, "history_grant.sql"),
    l_make_writable(FullFilename),
    !,
    file5x::openwrite(fileSelector::out,FullFilename),
    file5x::writedevice(OldDev),
    file5x::writedevice(fileSelector::out),
    l_format_db_sql_historic_triggers_grant_inner(),
    file5x::closefile(fileSelector::out),
    file5x::writedevice(OldDev),
    file5x::write(FullFilename, " written!\n").
  l_format_db_sql_historic_triggers_grant(_,_,_).

class predicates
    changed_or_new_or_deleted_tables : (changed_dom, boolean ONLYTables) -> string*.

clauses
    changed_or_new_or_deleted_tables(ChangedOp, true) = TableList :-
        !,
        BruttoList = [X || changed_table_field(X, "", ChangedOp, _)],
        TableList = list::removeDuplicates(BruttoList).
    changed_or_new_or_deleted_tables(ChangedOp, _) = FieldOnlyList :-
        FieldOnlyList = list::removeDuplicates([X || changed_table_field(X,FieldName, ChangedOp, _) and FieldName<> ""]).

class predicates
    write_alter_table_oracle : (table Table, fielddef FD, changed_dom, string DefaultStr, tabledefType TabledefType).
clauses
    write_alter_table_oracle(Table, Fielddef, dbnew, DefaultStr, TabledefType) :-
        Fielddef = dbtools::field(FieldName, _, ValueType, Index_field_length, MetaValueType, _ , Mandatory, _, OptDefault,_,_,_,_), % not null
        UseDefaultStr = if DefaultStr = "" and initialField(Table, FieldName, DefaultValue) then tool_value_str(DefaultValue, quotes) else DefaultStr end if,
        not(UseDefaultStr = ""),
        not(OptDefault = default(_)), % No default
        !, % null column without default value
        FielddefWithNull = dbtools::field(FieldName, "", ValueType, Index_field_length, MetaValueType, fieldInfo(false,false,false), dbtools::null, ui(hide), OptDefault, dbtools::none, dbtools::none, [],dbtools::none),
        file5x::write("alter table ", tableNameWithPrefix(Table), " add "),
        _ = formatSqlFD(oracle_format, Table, true, FielddefWithNull, TabledefType, false, false),
        file5x::write("\n/\n"),
        if UseDefaultStr <> "''" then
            file5x::write("update ", tableNameWithPrefix(Table), " set ", fieldname_map(oracle_format, FieldName), " = ", UseDefaultStr, " where ",fieldname_map(oracle_format, FieldName)," is null;\n")
        end if,
        if (Mandatory = mandatory or (not(ValueType = strings) and not(Mandatory = dbtools::null))), ! then
            file5x::write("alter table ", tableNameWithPrefix(Table), " modify "),
            _ = formatSqlFD(oracle_format, Table, true,  Fielddef, TabledefType, false, false),
            file5x::write("\n/\n")
        end if,
        if getValueType(Fielddef) in [strings, binaries] and getIndexLength(Fielddef) = 0 then
            CacheStr = if FP  in getProperties(Fielddef) and string::equalIgnoreCase("noLobCache", FP) then "(nocache)" else "(cache reads)" end if,
            file5x::write("alter table ", tableNameWithPrefix(Table), " modify lob(", fieldname_map(oracle_format, FieldName), ") ", CacheStr, ";\n"),
            file5x::write("alter table ", tableNameWithPrefix(Table), " move lob(", fieldname_map(oracle_format, FieldName), ") store as secure file;\n")
        end if.
    write_alter_table_oracle(Table, Fielddef, dbnew, _, TabledefType) :-
        !,
        Fielddef = dbtools::field(FieldName, _, ValueType,_,_, _, Mandatory, _, OptDefault,_,_,_,_), % not null
        file5x::write("alter table ", tableNameWithPrefix(Table), " add "),
        if (Mandatory = mandatory or not(list::isMember(ValueType,[strings, binaries]))), ! then % field is Not Null
            if OptDefault = dbtools::none and not(initialField(Table, FieldName, _)), ! then
                assert(warning_Line(string::format("Not Null column: %s.%s has neither default or initial value", Table, FieldName))),
                GenerateNotNull = false
            else
                GenerateNotNull = true
            end if
        else
                GenerateNotNull = true
        end if,
        _ = formatSqlFD(oracle_format, Table, GenerateNotNull, Fielddef, TabledefType, false, false),
        file5x::write("\n/\n"),
        if getValueType(Fielddef) in [strings, binaries] and getIndexLength(Fielddef) = 0 then
            CacheStr = if FP  in getProperties(Fielddef) and string::equalIgnoreCase("noLobCache", FP) then "(nocache)" else "(cache reads)" end if,
            file5x::write("alter table ", tableNameWithPrefix(Table), " modify lob(", fieldname_map(oracle_format, FieldName), ") ", CacheStr, ";\n"),
            file5x::write("alter table ", tableNameWithPrefix(Table), " move lob(", fieldname_map(oracle_format, FieldName), ") store as secure file;\n")
        end if.
    write_alter_table_oracle(Table, Fielddef, dbrenamed, OldName, _) :- % rename before change
        !,
        OldNameMap = fieldname_map(oracle_format, Oldname),
        NewNameMap = fieldname_map(oracle_format, dbtools::getFieldName(Fielddef)),
        if OldNameMap = NewNameMap then file5x::write("-- ") end if,
        file5x::write("alter table ", tableNameWithPrefix(Table), " rename column ", OldNameMap, " to ", NewNameMap, ";\n").
    write_alter_table_oracle(Table, Fielddef, dbchanged, _, TabledefType) :-
        !,
        file5x::write("alter table ", tableNameWithPrefix(Table), " modify "),
        _ = formatSqlFD(oracle_format, Table, false, Fielddef, TabledefType, false, false),
        file5x::write("\n/\n").
    write_alter_table_oracle(_,_,_,_,_).

class predicates
   write_drop_index : (database_output_format, table Table, string Index).
clauses
    write_drop_index(oracle_format, _, Index) :-
        !,
        file5x::write("begin\n  execute immediate 'drop index ", Index, "';\nexception when others then null;\nend;\n/\n").
    write_drop_index(DBFM, Table, Index) :-
        write_index_prefix(DBFM, Table, true, Index),
        file5x::write("drop index ", Table, ".", Index, ";\n\n").

class facts
    delim : string := "".

class predicates
    write_Recreate_pk_index_Oracle:(table Table).
clauses
    write_Recreate_pk_index_Oracle(Table) :-
        FieldDef_List1 = fielddef_dt(Table, _),
        !,
        if changed_table_field(Table, "", dbrenamed, UseTable) then else UseTable = Table end if,
        file5x::write("alter table ", tableNameWithPrefix(Table), " drop constraint  pk_", UseTable, "\n/\n"),
        file5x::write("begin\n  execute immediate 'drop index pk_", UseTable, "';\nexception when others then null;\nend;\n/\n"),
        if NewConstraintSql = l_format_db_sql_constraints_nd(oracle_format, Table, false, FieldDef_List1) then
            file5x::write("alter table ", tableNameWithPrefix(Table), " add ", NewConstraintSql,"\n/\n")
        end if.
    write_Recreate_pk_index_Oracle(Table) :-
        file5x::write("\n-- error creating pk_", Table,"\n\n").

clauses
    l_format_db_sql_upgrade_write_file_inner(oracle_format, _) :-
        delim := "--------- RENAMED TABLES  ------------------------------------\n",
        RenamedTables = changed_or_new_or_deleted_tables(dbrenamed, true),
        foreach Table in RenamedTables do
            foreach changed_table_field(Table, "", dbrenamed, Default) do  % Changed or new Field - deleted are excluded because the fields doesnt exists anymore
                file5x::write(delim),
                delim := "",
                file5x::write("rename ", tableNameWithPrefix(Default)," to ", tableNameWithPrefix(Table), sqlTerminator),
                file5x::write("-- handling pk_ index an constraint moved to after new fields and renamed fields\n"),
                file5x::write("drop index il_", Default, sqlTerminator),
                if FDL = fielddef_dt(Table, _) and TPL = properties_dt(Table) then
                    write_il_index(oracle_format, Table, FDL, TPL)
                end if
            end foreach,
            file5x::write("\n")
        end foreach,
        fail.
    l_format_db_sql_upgrade_write_file_inner(oracle_format, TabledefType) :-
        NewTables = changed_or_new_or_deleted_tables(dbnew, false),
        ChangedTables = changed_or_new_or_deleted_tables(dbchanged, false),
        RenamedTablesWithFIelds = changed_or_new_or_deleted_tables(dbrenamed, false),
        RenamedTables = changed_or_new_or_deleted_tables(dbrenamed, true),
        NewOrChangedOrRenamedTables = list::append(NewTables, ChangedTables, RenamedTablesWithFIelds, RenamedTables),
        TableList = list::removeDuplicates(NewOrChangedOrRenamedTables),
        not(TableList = []),
        delim := "--------- New or changed(renamed) table fields ------------------------------------\n",
        foreach Table = list::getMember_nd(TableList) do
            VTable = varm{string}::new(string::write("prompt alter table ", Table,"\n")),
            foreach changed_table_field(Table, Fieldname, ChangedOrNewORDeleted, Default) do  % Changed or new Field - deleted are excluded because the fields doesnt exists anymore
                if FieldDef_List = fielddef_dt(Table, _), FieldDef = list::getMember_nd(FieldDef_List), string::equalIgnoreCase(FieldName, getFieldName(FieldDef)), ! then
                    file5x::write(delim, VTable:value),
                    delim := "",
                    VTable:value := "",
                    write_alter_table_oracle(Table, FieldDef, ChangedOrNewORDeleted, Default, TabledefType)
                elseif FieldName="" and Default="" and ChangedOrNewORDeleted = dbchanged then /* only on mssqlserver */
                elseif FieldName="" and Default<>"" and ChangedOrNewORDeleted = dbrenamed then /* tables is renamed above */
                else
                    file5x::write("-- not found ", Table, ": ", tuple(Table, Fieldname, ChangedOrNewORDeleted, Default), "\n")
                end if
            end foreach,
            FieldList = [ F1 || changed_table_field(Table, F1, _, _)],
            if  index_def(Table, _, true, IFDL) then
                IndexFieldNames = indexfieldist_fieldNameList(IFDL),
                ChangedIndexFields = list::intersection(IndexFieldNames, FieldList),
                if not(ChangedIndexFields = []) or Table in RenamedTables then
                    write_Recreate_pk_index_Oracle(Table)
                end if
            end if
        end foreach,
        fail.
    l_format_db_sql_upgrade_write_file_inner(oracle_format, _) :-
        Tables = changed_or_new_or_deleted_tables(dbdeleted, false),
        not(Tables = []),
        delim := "--------- Deleted Fields ------------------------------------\n",
        Table in Tables,
            Table <> "index",
            changed_table_field(Table, Fieldname, dbdeleted, _),
            not(Fieldname = ""),
            file5x::write(delim),
            delim := "",
            file5x::write("alter table ", tableNameWithPrefix(Table), " drop column ", fieldname_map(oracle_format, Fieldname)),
            file5x::write(";\n\n"),
            fail.
    l_format_db_sql_upgrade_write_file_inner(Format, normal) :-
        delim := "---------Deleted Settings ------------------------------------\n",
        foreach deletesetting_db(DeletedSetting) do
            file5x::write(delim, "update setting set pdcdeleted=1 where lower(name) ='", string::toLowerCase(DeletedSetting), "';\n"),
            delim := ""
        end foreach,
        delim := "---------Added Settings ------------------------------------\n",
        foreach addsetting_db(AddSetting, AddValue, AddComment) do
            file5x::write(delim, "delete setting where lower(name) = '", string::toLowerCase(AddSetting), "' and  pdcdeleted=1;\n"),
            delim := "",
            file5x::write("insert into setting(name,", fieldname_map(Format, "value"), ", configComment) select '",AddSetting,"', '",AddValue,"', '",AddComment,"' ",if Format = oracle_format then "from dual" else "" end if," where not exists(select * from setting where lower(name) = '", string::toLowerCase(AddSetting), "');\n\n")
        end foreach,
        if delim = "" then file5x::write("\n") end if,
        delim := "---------Deleted Procedures ------------------------------------\n",
        foreach Procedure in deletedProcedures do
            file5x::write(delim, "drop procedure ", Procedure, ";\n"),
            delim := ""
        end foreach,
        delim := "---------Deleted Ffunctions ------------------------------------\n",
        foreach Function in deletedFunctions do
            file5x::write(delim, "drop function ", Function, ";\n"),
            delim := ""
        end foreach,
        Tables = changed_or_new_or_deleted_tables(dbdeleted, true),
        not(Tables = []),
        delim := "---------Deleted Tables ------------------------------------\n",
        member_nd(Table, Tables),
            changed_table_field(Table, "", dbdeleted, _), % New Table
            file5x::write(delim),
            delim := "",
            if Format = ms_sql_format then
                file5x::write("if exists (select * from dbo.sysobjects where id = object_id('", tableNameWithPrefix(Table), "'))\n")
            end if,
            file5x::write("drop table ", tableNameWithPrefix(Table), ";\n"),
            fail.
    l_format_db_sql_upgrade_write_file_inner(Format, normal) :-
        ObjList = list::removeDuplicates(list::append(changed_or_new_or_deleted_tables(dbnew, true), changed_or_new_or_deleted_tables(dbchanged, true))),
        not(ObjList = []),
        FormatStr = if Format = oracle_format then "oracle" else  "ms_sql" end if,
        Sep = "\n",
        delim := "---------new and changed dbTyped  ------------------------------------\n",
        foreach ObjName in ObjList do
            foreach dbtype_def(FormatStr, DbTypeName, DbTypeScript) do
                if string::equalIgnoreCase(DbTypeName, ObjName) or ObjName = "dbtypes" then
                    file5x::write(delim, "/* ", DbTypeName, " */\n"),
                    delim :="",
                    file5x::write(DbTypeScript, "\n", Sep)
                end if
            end foreach
        end foreach,
        if Format = oracle_format then
            writeChangedProcedures(Format)
        end if,
        fail.
    l_format_db_sql_upgrade_write_file_inner(Format, _) :-
        Tables = changed_or_new_or_deleted_tables(dbdeleted, false),
        not(Tables = []),
        delim := "--------- Deleted Indexes ------------------------------------\n",
        changed_table_field("index", Fieldname, dbdeleted, _),
            not(Fieldname = ""),
            file5x::write(delim),
            delim := "",
            expr_table_fieldname(Fieldname, NewTable, NewIndex),
            if NewIndex = "" then
                write_drop_index(Format, "", Fieldname)
            else
                write_drop_index(Format, NewTable, NewIndex)
            end if,
            file5x::write("\n"),
            fail.
    l_format_db_sql_upgrade_write_file_inner(DBFormat, TabledefType) :-
        Tables = [T || T = list::getMember_nd(changed_or_new_or_deleted_tables(dbnew, true)),  _ = tablename_dt(T) ],
        not(Tables = []),
        delim := "---------New Tables ------------------------------------\n",
        member_nd(Table, Tables),
            changed_table_field(Table, "", dbnew, _), % New Table
            TableName = tablename_dt(Table),
            file5x::write(delim),
            delim := "",
            l_format_db_sql_table_create(DBFormat, TableName, TabledefType),
            fail.
    l_format_db_sql_upgrade_write_file_inner(DBFormat,  normal) :-
        Indexes = changed_or_new_or_deleted_tables(dbnew, true),
        not(Indexes = []),
        delim := "---------New Indexes ------------------------------------\n",
        member_nd(IndexX, Indexes),
            databaseindex_def(Table, Index, _, false, _, _),
            TableIndex = string::concat(Table, ".", Index),
            if string::equalIgnoreCase(Index, IndexX) or string::equalIgnoreCase(TableIndex, IndexX)  then
                file5x::write(delim),
                delim := "",
                write_nui_index(DBFormat, Table, Index)
            end if,
            fail.
    l_format_db_sql_upgrade_write_file_inner(DBFormat,  normal) :-
        Indexes = changed_or_new_or_deleted_tables(dbnew, true),
        not(Indexes = []),
        delim := "---------New IL_Indexes ------------------------------------\n",
        Index = list::getMember_nd(Indexes),
            string::front(Index, 3, IL_, Table),
            string::equalIgnoreCase(IL_, "il_"),
            file5x::write(delim),
            delim := "",
            if FDL = fielddef_dt(Table, _) then
                    write_il_index(DBFormat, Table, FDL, [])
            end if,
            fail.
    l_format_db_sql_upgrade_write_file_inner(DBFormat, normal) :-
        Indexes0 = changed_or_new_or_deleted_tables(dbchanged, true),
        IndexList = [Index || databaseindex_def(_, Index, _, false, _,_), Index in Indexes0],
        not(IndexList = []),
        delim := string::concat(delim, "--  ", toString(list::length(IndexList)), " CHANGED INDEXES\n------------------------------\n  --  " , string::concatWithDelimiter(IndexList, "\n  --  "), "\n------------------------------\n\n"),
        foreach IndexX in IndexList do
            if databaseindex_def(Table, Index, _, false, _,_)  and string::equalIgnoreCase(Index, IndexX) then
                file5x::write(delim),
                delim := "",
                write_drop_index(DBFormat, Table, Index),
                write_nui_index(DBFormat, Table, Index)
            end if
        end foreach,
        fail.
    l_format_db_sql_upgrade_write_file_inner(DBFormat, normal) :-
        SequenceList = [Seq || Seq = list::getMember_nd(changed_or_new_or_deleted_tables( dbnew, true)), sequence_def(SeqX,_, _, _, _,_), string::equalIgnoreCase(Seq, SeqX)],
        not(SequenceList = []),
        delim := "---------New/Changed Sequences ------------------------------------\n",
        foreach SequenceX = list::getMember_nd(SequenceList) do
            if sequence_def(Sequence, _,_, StartWith, Factor, Cache), string::equalIgnoreCase(Sequence, SequenceX), ! then
                file5x::write(delim),
                delim := "",
                write_create_sequence(DBFormat, Sequence, StartWith, Factor, Cache)
            end if
        end foreach,
        fail.
    l_format_db_sql_upgrade_write_file_inner(ms_sql_format, TabledefType) :-
        % fields only
        NewTables = changed_or_new_or_deleted_tables(dbnew, false),
        ChangedTables = list::append( changed_or_new_or_deleted_tables(dbchanged, false), changed_or_new_or_deleted_tables(dbchanged, true)),
        DeletedTables = changed_or_new_or_deleted_tables(dbdeleted, false),
        RenamedTables = changed_or_new_or_deleted_tables(dbrenamed, false),
        NewOrChangedOrRenamedTables = list::append(NewTables, ChangedTables, RenamedTables),
        NewOrChangedOrDeletedTables = list::append(NewOrChangedOrRenamedTables, DeletedTables),
        TableList = [Table || Table in list::removeDuplicates(NewOrChangedOrDeletedTables),  not(databaseindex_def(_, Table, _, false,_, _)) and not(string::toLowerCase(Table) in pseudoTableList)],
        not(TableList = []),
        delim := string::concat("------------------------------\n  --  ", toString(list::length(TableList)), " CHANGED TABLES\n------------------------------\n  --  " , string::concatWithDelimiter(TableList, "\n  --  "), "\n------------------------------\n\n"),
        old_version_def(generatorScopeSimpleAdm, OldVersion),
        replace_char_string('.', "", OldVersion, OldVersionNoDot),
        member_nd(Table, TableList),
            TableName = tablename_dt(Table),
            file5x::write(delim),
            delim := "",
            l_format_changed_table(ms_sql_format, TableName, OldVersionNoDot, TabledefType),
            file5x::nl,
            fail.
    l_format_db_sql_upgrade_write_file_inner(DatabaseFormat, _TabledefType) :-
        DefaultChangedList = list::sort([string::concat(DT, ".", DF) ||updateDefault_db(DT, DF)]),
        delim := string::concat("------------------------------\n  --  ", toString(list::length(DefaultChangedList)), " UPDATED FIELD DEFAULTS\n------------------------------\n  --  " , string::concatWithDelimiter(DefaultChangedList, "\n  --  "), "\n------------------------------\n\n"),
        foreach updateDefault_db(T, FieldName) and FDL = fielddef_dt(T, _) and FD in FDL and string::equalIgnoreCase(dbtools::getFieldName(FD), FieldName)  do
            file5x::write(delim),
            delim := "",
            F = string::toLowerCase(fieldname_map(DatabaseFormat, FieldName)),
            DefaultStr = defaultValueStr_dt(DatabaseFormat, getValueType(FD), dbtools::getDefault(FD), F, getMandatoryUI(FD)) otherwise "NULL",
            if DatabaseFormat = ms_sql_format then
                file5x::writef("if exists (select * from dbo.sysobjects where id = object_id('%_%_default'))\nEXEC sp_executesql N'alter table % drop constraint %_%_default';\n", T,F,tableNameWithPrefix(T),T,F),
                if DefaultStr = "NULL" then file5x::write("    -- ") end if,
                file5x::writef("alter table % add constraint %_%_default default %  for %;\n\n", tableNameWithPrefix(T),T,F, DefaultStr, F)
            else
                file5x::writef("begin\n  execute immediate 'alter table % modify % default %';\n  exception when others then null;\nend;\n/\n\n", tableNameWithPrefix(T), F, string::replaceAll(DefaultStr, "'","''")) % ' -> ' '
            end if
        end foreach,
        fail.
    l_format_db_sql_upgrade_write_file_inner(oracle_format, normal) :-
        simulation = true,
        file5x::write("\n--  SIMULATION VIEWS \n\n"),
        foreach Table in list::removeDuplicates([T|| changed_table_field(T, _, _,_)]) and  table_def(Table, _,_,_,_,_,_,_,_,_,FDL,_) do
            write_simulation_view(oracle_format, Table, FDL, true)
        end foreach,
        file5x::write("\n--  END SIMULATION VIEWS \n\n"),
        fail.
    l_format_db_sql_upgrade_write_file_inner(_, _) :-
        file5x::write("---------------------------------------------\n\n").

class properties
    tableNameListString : string(o).
clauses
    tableNameListString() = Stream:getString() :-
        TableList = list::sort(list::removeDuplicates([Table || table_def(Table, _,_,_,_,_,_,_,_,_,_,_)])),
        TableList<> [],
        !,
        Stream = outputStream_string::new(),
        Stream:write("(\n   "),
        Varm = varM_integer::new(0),
        Comma = varM{string}::new(""),
        foreach Table in TableList do
            Stream:write(Comma:value),
            Comma:value := ",",
            if Varm:value mod 6 = 0 and Varm:value > 0 then
                Stream:write("\n    ")
            else
                Stream:write(" ")
            end if,
            Stream:write("'", string::toUpperCase(Table), "'"),
            Varm:add(1)
        end foreach,
        Stream:write("\n)").
    tableNameListString() = "".

clauses
    l_format_db_sql_always_write_file(oracle_format, normal) :-
        tableNameListString <> "",
        file5x::write("insert into Last_Table_Commit(Table_Name,lastcommit)\n"),
        if simulation = true then
            A_TABLE_NAME = "case A.Table_Name when 'SYSVERSION' then 'SYSVERSION' else substr(A.Table_Name,3) end "
        else
            A_TABLE_NAME = "A.Table_Name"
        end if,
        file5x::write("   select ", A_TABLE_NAME, ",0\n"),
        file5x::write("   from User_Tables A, User_Tab_Columns B\n"),
        file5x::write("   where A.Table_Name = B.Table_Name\n"),
        file5x::write("         and B.Column_Name = 'PDCLASTTRANS'\n"),
        file5x::write("         and ", A_TABLE_NAME, " not in(select table_name from Last_Table_Commit) and ",A_TABLE_NAME," in ", tableNameListString,";"),
        file5x::nl,
        fail.
    l_format_db_sql_always_write_file(oracle_format, blob) :-
        tableNameListString <> "",
        !,
        file5x::write("\ncommit;\n").
    l_format_db_sql_always_write_file(ms_sql_format, normal) :-
        tableNameListString <> "",
        if simulation = true then
            A_TABLE_NAME = "case o.name when 'SYSVERSION' then 'SYSVERSION' else substring(o.name,3,len(o.name)-2) end "
        else
            A_TABLE_NAME = "o.name"
        end if,
        file5x::write("---------------------------------------------\n\n"),
        file5x::write("insert into  last_table_commit\n"),
        file5x::write("  select upper(cast(", A_TABLE_NAME, " as varchar(30))), 0\n"),
        file5x::write("  from dbo.sysobjects o,  dbo.syscolumns c\n"),
        file5x::write("  where o.type = 'U'\n"),
        file5x::write("    and o.id = c.id\n"),
        file5x::write("    and len(o.name) <= 30\n"),
        file5x::write("    and c.name = 'pdclasttrans'\n"),
        file5x::write("    and upper(cast(", A_TABLE_NAME, " as varchar(30))) not in\n"),
        file5x::write("  (select table_name  from last_table_commit) and upper(cast(", A_TABLE_NAME, " as varchar(30)))  in ",tableNameListString,"\n"),file5x::nl,
        file5x::write("  -- exec sp_addapprole app_pdc_staff , N'pdc'\n\n"),
        file5x::write("  -- exec sp_addrolemember N'db_owner', N'app_pdc_staff'\n\n"),
        fail.
%    l_format_db_sql_always_write_file(_, normal) :-
%        generatorScope = staffScope,
%        file5x::write("\ndelete from Last_Table_Commit where Table_Name not in ", tableNameListString, ";\n\n"),
%        fail.
    l_format_db_sql_always_write_file(DBFm, normal) :-
        simulation=false,
        generatorScope = staffScope,
            file5x::write("\ndelete tableNumber;\ndelete enumTable;\n"),
            DBFm = oracle_format,
            file5x::write("commit;\n\n"),
        fail.
    l_format_db_sql_always_write_file(_,_).

class predicates
  primary_key_fields : (table Tablename) -> string*   procedure(i).

clauses
  primary_key_fields(Tablename) = IndexFieldnames :-
    databaseindex_def(Tablename,_, _, true, _, IndexFieldnames),
    !.
  primary_key_fields(Tablename) = IndexFieldnames :-
    index_def(Tablename, _Index, true, IFDL),
    IndexFieldNames = indexfieldist_fieldNameList(IFDL),
    !.
  primary_key_fields(Tablename) = _ :-
    exception::raise_error( Tablename, "has no key").

  clauses
  l_format_db_sql_historic_triggers_body(ms_sql_format, _) :-
    !,
    file5x::write("/* trigger script implementing historic data NOT implementet for ms sql server */\n").
  l_format_db_sql_historic_triggers_body(oracle_format, Full) :-
    file5x::write("/* trigger script implementing historic data */\n"),
    if Full = true then
        Text = "All historic records are full record copies"
    else
        Text =  "All historic records contains only changed fields"
    end if,
    file5x::write("/* ", Text, " */\n"),
    file5x::write("/* script must run in the staff database */\n"),
    file5x::write("set timing off\nspool stop.sql\nprompt does the sysversion_hist table exists => wrong schema\nselect 'exit'  \"--history\" from user_tables where table_name = 'SYSVERSION_HIST';\nspool off\n@stop.sql\nset timing on\n\n"),
    file5x::write("set timing off\nspool stop.sql\nprompt does the historic_schema setting exists - if not then no triggers\nselect 'exit' \"--setting\" from dual where not exists(select * from setting where name = 'historic_schema');\nspool off\n@stop.sql\nset timing on\n\n"),

    file5x::write("declare \n"),
    file5x::write("  no_historic_setting EXCEPTION;    \n"),
    file5x::write("  sqltext varchar(16000);\n"),
    file5x::write("  historic_schema varchar(100);\n"),
    file5x::write("  table_name varchar(100);\n"),
    file5x::write("  C_HO integer;\n"),
    file5x::write("  cursor HS is\n"),
    file5x::write("    select value from setting where name ='historic_schema';\n"),
    file5x::write("begin\n"),
    file5x::write("  open HS;\n"),
    file5x::write("  fetch HS into historic_schema;\n"),
    file5x::write("  if HS%NOTFOUND then\n"),
    file5x::write("    raise no_historic_setting; /* setting is missing*/\n"),
    file5x::write("  end if;\n"),
    file5x::write("  close HS;\n"),
    file5x::write("\n"),

    Table = tablename_nd(),
      l_format_db_sql_historic_triggers_body(oracle_format, Full, Table),
    fail.
  l_format_db_sql_historic_triggers_body(_,_) :-
    file5x::write("EXCEPTION\n"),
    file5x::write("    WHEN no_historic_setting THEN\n"),
    file5x::write("      DBMS_OUTPUT.PUT_LINE('historic_setting  is missing');\n"),
    file5x::write("end;\n"),
    file5x::write("/\n\n"),
    if isAnyStaffAdmScope() then
        file5x::write("--") % no exit in adm script
    end if,
    file5x::write("exit\n").

class predicates
  delimlist6 : ( string* Elements, string Delim, string LineSep, string Output)
  procedure (i,i,i,o).
  prefix_list : (string Prefix, string* FieldNameList) -> string*   procedure(i,i).

clauses
    prefix_list(_, []) = [] :-
        !.
    prefix_list(Prefix, [H|T]) = [NewH|NewT] :-
      NewH = string::concat(Prefix, H),
      NewT = prefix_list(Prefix, T).

class predicates
      write_db_sql_historic_triggers_field_declare : (string Name, valueType, integer Length)  procedure(i,i,i).

clauses
    write_db_sql_historic_triggers_field_declare(Name, strings, Length) :-
        !,
        file5x::write("    v_", Name, " varchar(", Length, ");\n").
    write_db_sql_historic_triggers_field_declare(Name, datetime, _) :-
        !,
        file5x::write("    v_", Name, " date;\n").
    write_db_sql_historic_triggers_field_declare(Name, _, _) :-
        file5x::write("    v_", Name, " number;\n").


class predicates
  write_db_sql_historic_triggers_body_declare : (database_output_format, fieldDef_List, string* NonIndexList).

clauses
    write_db_sql_historic_triggers_body_declare(_, [], _) :-
        !.
    write_db_sql_historic_triggers_body_declare(DBFM, [FD | _], NonIndexList) :-
      Name = fieldname_map(DBFM, getFieldname(FD)),
      not(list::isMember(Name, NonIndexList)),
      ValueType = getValueType(FD),
      Length = getIndexLength(FD),
      write_db_sql_historic_triggers_field_declare(Name, ValueType, Length),
      fail.
    write_db_sql_historic_triggers_body_declare(DFBM,  [_ | FDL], NonIndexList) :-
        write_db_sql_historic_triggers_body_declare(DFBM, FDL, NonIndexList).

clauses

  l_format_db_sql_historic_triggers_body(oracle_format, Full, Tablename) :-
    FieldDef_List = fielddef_dt(Tablename,_),
    IndexFieldnameList = fieldname_map_list(oracle_format, primary_key_fields(Tablename)),
    !,
    FieldNameList = [fieldname_map(oracle_format, FieldNameRaw) || fieldname_member_nd(FieldNameRaw, FieldDef_List)],
    NonIndexList = list::difference(FieldNameList, IndexFieldnameList),
    delimlist6(IndexFieldnameList,", ",    "\n             ", IndexFieldnameListStr),
    delimlist6(NonIndexList,", ",    "\n             ", NonIndexListStr),
    OldIndexFieldnameList = prefix_list(":old.", IndexFieldnameList),
    OldNonIndexList = prefix_list(":old.", NonIndexList),
    V_NonIndexList = prefix_list("v_", NonIndexList),
     delimlist6(OldIndexFieldnameList,", ", "\n             ", OldIndexFieldnameListStr),
    delimlist6(OldNonIndexList,", ", "\n             ", OldNonIndexListStr),
    delimlist6(V_NonIndexList,", ", "\n             ", V_NonIndexListStr),

    if Full = true then
        NonIndexStr = OldNonIndexListStr
    else
        NonIndexStr = V_NonIndexListStr
    end if,
    delimlist([IndexFieldnameListStr, NonIndexListStr] , ", ", FieldListStr),
    delimlist([OldIndexFieldnameListStr, NonIndexStr] , ", ", OldFieldListStr),

    L = string::length(TableName),
    Rest = 30 - L,
    frontstring("_hist", Rest, TriggerSuffix, _),
    Triggername = string::concat(Tablename, TriggerSuffix),
    file5x::write("  /* ", Tablename, " */\n"),
    file5x::write("  sqltext := 'select 1 from '|| historic_schema || '.historic_on where lower(table_name) = ''", TableName, "'' ';\n"),
    file5x::write("  \n"),
    file5x::write("  C_HO := DBMS_SQL.OPEN_CURSOR;\n"),
    file5x::write("  DBMS_SQL.PARSE(C_HO, sqltext, DBMS_SQL.NATIVE);\n"),
    file5x::write("  DBMS_SQL.DEFINE_COLUMN (C_HO, 1, 1);\n"),
    file5x::write("  if DBMS_SQL.EXECUTE_and_fetch (C_HO) > 0 then     /**/\n"),
    file5x::write("    sqltext :=\n"),
    file5x::write("    'CREATE OR REPLACE TRIGGER ", Triggername, "\n"),
    file5x::write("    BEFORE UPDATE or DELETE\n"),
    file5x::write("    ON ", TableName, "\n"),
    file5x::write("    REFERENCING NEW AS New OLD AS Old\n"),
    file5x::write("    FOR EACH ROW\n"),
    if Full = false then
        file5x::write("    declare\n"),
        write_db_sql_historic_triggers_body_declare(oracle_format, FieldDef_List, IndexFieldnameList)
    end if,
    file5x::write("    BEGIN\n"),
    file5x::write("      if updating then\n"),
    file5x::write("        if :old.pdcdeleted = 0 then \n"),
    file5x::write("          insert into '|| historic_schema || '.", TableName, "\n"),
    file5x::write("            (", FieldListStr,",\n"),
    file5x::write("             pdclasttransfrom, pdclasttransto, pdcwhenhist, pdcsession)\n"),
    file5x::write("            values\n"),
    file5x::write("            (", OldFieldListStr,",\n"),
    file5x::write("             :old.pdclasttrans, :new.pdclasttrans, sysdate, "),
    file5x::write(":old.pdcsession);\n"),
    file5x::write("        end if;\n"),
    file5x::write("      end if;\n"),
    file5x::write("      if deleting then\n"),
    file5x::write("        if :old.pdcdeleted = 0 then \n"),
    file5x::write("          insert into '|| historic_schema || '.", TableName, "\n"),
    file5x::write("            (", FieldListStr,",\n"),
    file5x::write("             pdclasttransfrom, pdclasttransto, pdcwhenhist, pdcsession)\n"),
    file5x::write("            values\n"),
    file5x::write("            (", OldFieldListStr,",\n"),
    file5x::write("             :old.pdclasttrans, 0, sysdate, "),
    file5x::write(":old.pdcsession);\n"),
    file5x::write("        end if;\n"),
    file5x::write("      end if;\n"),
    file5x::write("    END ;';\n"),
    file5x::write("     DBMS_OUTPUT.PUT_LINE('Execute: '|| sqltext);\n"),
    file5x::write("     execute immediate sqltext;\n"),
    file5x::write("  else\n"),
    file5x::write("    begin\n"),
    file5x::write("          execute immediate 'drop trigger ", Triggername, "';\n"),
    file5x::write("     exception\n"),
    file5x::write("        when others then sqltext := '-'; \n"),
    file5x::write("      DBMS_OUTPUT.PUT_LINE('", Triggername, " didnt exists');\n"),
    file5x::write("     end;     \n"),
    file5x::write("  end if;\n"),
    file5x::write("  DBMS_SQL.CLOSE_CURSOR (C_HO);\n"),
    file5x::write("\n").
  l_format_db_sql_historic_triggers_body(_,_,_).

class predicates
  l_format_changed_tables_drop_constraints : (database_output_format DBFM, table ChangedTable, table  ChangedTableOldName, tabledefType TabledefType, string PrimaryKeyConstraint).
  l_format_changed_tables_copy_data : (database_output_format DBFM, table  ChangedTable, table  ChangedTableOldName, tabledefType TabledefType)
  procedure (i,i,i,i).

class predicates
    l_format_changed_tables : (database_output_format, tabledefType TabledefType).

  clauses
    l_format_changed_tables(DBFM, TabledefType) :-
        l_write_script_header(DBFm, TabledefType),
        old_version_def(_, OldVersion),
        !,
        replace_char_string('.', "", OldVersion, OldVersionNoDot),
        foreach (Table = tablename_nd() or system_table_def(Table,_,_,_,_,_)) and hasGeneratorScope(Table) do
            l_format_changed_table(DBFM, Table, OldVersionNoDot, TabledefType)
        end foreach,
        file5x::write("\n", string::create(60, "-"), "\n-- COLUMN DEFAULT AND NULL\n", string::create(60, "-"), "\n\n"),
        file5x::write("\n", string::create(60, "-"), "\n-- TABLES\n", string::create(60, "-"), "\n"),
        foreach Table = tablename_nd() and hasGeneratorScope(Table) do
            l_format_defaultcolumns_table(DBFM, Table)
        end foreach,
        file5x::write("\n", string::create(60, "-"), "\n-- SYSTEMTABLES\n", string::create(60, "-"), "\n"),
        foreach system_table_def(Table,_,_,_,_,_) and hasGeneratorScope(Table) do
            l_format_defaultcolumns_table(DBFM, Table)
        end foreach,
        if DBFM = oracle_format then
            file5x::write("\n", string::create(60, "-"), "\n-- INDEX ORGANIZED TABLES\n", string::create(60, "-"), "\n"),
            foreach Table = tablename_nd() and FDL = fielddef_dt(Table, _) and objectProperty(OP) in properties_dt(Table) and string::equalIgnoreCase("tableIsIndexOrganized", OP) and hasGeneratorScope(Table) do
                l_format_changed_table_iot(Table, FDL, OldVersionNoDot, TabledefType)
            end foreach
        end if.
    l_format_changed_tables(_,_).

class predicates
    l_format_changed_table : (database_output_format, table Table, string OldVersionNoDot, tabledefType TabledefType).
clauses
    l_format_changed_table(DBFM, Table, OldVersionNoDot, TabledefType) :-
        PDCTable = tableNameWithPrefix(Table),
        TableOldName = string::format("%s_%s", PDCTable, OldVersionNoDot),
        file5x::write("\n/* ", PDCTable, "*/\n"),
        if changed_table_field(Table, "", dbrenamed, OldName) then
            UseTableName = tableNameWithPrefix(OldName)
        else
            UseTableName = Table
        end if,
        RenameStr = if  DBFM =oracle_format then "rename % to %s;" else "EXEC sp_executesql N'sp_rename ''%s'', ''%s'''" end if,
        Sql = string::format(RenameStr, UseTableName,TableOldName),
        if DBFM = ms_sql_format then
            file5x::write("if exists (select * from dbo.sysobjects where id = object_id('",UseTableName,"'))\n")
        end if,
        file5x::write(Sql),file5x::nl,
        l_format_changed_tables_drop_constraints(DBFM, Table, TableOldName, TabledefType, string::concat("pk_", UseTableName)),
        l_format_db_sql_table_create(DBFM, Table, TabledefType),
        l_format_changed_tables_copy_data(DBFM, Table, TableOldName, TabledefType),
        file5x::nl.

class predicates
    l_format_changed_table_iot : (table Table, fieldDef_List, string OldVersionNoDot, tabledefType TabledefType).
clauses
    l_format_changed_table_IOT(Table, FDL, OldVersionNoDot, TabledefType) :-
        DBFm = oracle_format,
        TableOldName = string::format("%s_%s", Table, OldVersionNoDot),
        file5x::write("\n/* ", Table, " IOT */\n"),
        file5x::write(string::format("rename %s to %s;\n", Table,TableOldName)),
        l_format_changed_tables_drop_constraints(DBFM, Table, TableOldName, TabledefType, string::concat("pk_", Table)),
        file5x::write("create table ", Table, "("),
        Count = varM_integer::new(0),
        foreach FD in FDL do
            Count:inc(),
            if Count:value mod 6 = 0 then file5x::write("\n        ") end if,
            file5x::write(fieldname_map(oracle_format, getFieldName(FD)), " ", formatFieldDefault(DBFM, Table, getFieldName(FD), getValueType(FD), getDefault(FD)) , ", ")
        end foreach,
        file5x::write("pdcdeleted, pdclasttrans, pdcsession, "),
        PK = l_format_db_sql_constraints_nd(DBFM, Table, false, FDL) otherwise "#error#",
        file5x::write("\n        ", PK, ")\n        organization index overflow tablespace &overflowTablespace"),
        writeLobStorageClause(DBFM, Table, FDL, true),
        file5x::write("\n        parallel\n        nologging\nas select "),
        Count:value := 0,
        foreach FD in FDL do
            Count:inc(),
            if Count:value mod 6 = 0 then file5x::write("\n        ") end if,
            file5x::write(fieldname_map(oracle_format, getFieldName(FD)), ", ")
        end foreach,
        file5x::write("pdcdeleted, pdclasttrans, pdcsession"),
        file5x::write("\nfrom ", TableOldName,";\n\nprompt add logging\nalter table ",Table," logging;\n\n"),
        write_simulation_view(DBFm, Table, FDL, false),
        write_il_index(DBFm, Table, FDL, []),
        write_nui_index(DBFm, Table),
        file5x::nl.

class predicates
    l_format_defaultcolumns_table : (database_output_format, table Table).
clauses
    l_format_defaultcolumns_table(DBFM, Table) :-
        PDCTable = tableNameWithPrefix(Table),
        file5x::write("\n-- ", PDCTable, "\n"),
        FDL = getFielddef(Table),
        foreach FD in FDL and FIeldDefault = getDefault(FD) and ValueType = getValueType(FD) and (FIeldDefault = default(_)  or FIeldDefault = function(_) and ValueType = val::datetime) do
            FieldName = getFieldName(FD),
            FD =  dbtools::field(_, _, _,_,_, _, Mandatory, _, _, _,_,_,_),
            Str = defaultValueStr_dt(DBFM, ValueType, getDefault(FD), FieldName, Mandatory) otherwise "NULL",
            NotStr = if Mandatory = dbtools::null or ValueType = val::strings and Mandatory = dbtools::free then "" else " NOT" end if,
            if DBFM = oracle_format then
                file5x::write("alter table ", PDCTable, " modify ", fieldname_map(DBFM, FieldName), " default ", Str, ";\n"),
                file5x::write("begin\n  execute immediate 'alter table ", PDCTable, " modify ", fieldname_map(DBFM, FieldName), NotStr,  " NULL';\nexception when others then null;\nend;\n/\n\n")
            else
                DefaultCName = string::write(Table, "_", fieldname_map(DBFM, FieldName), "_default"),
                file5x::write("if exists (select * from dbo.sysobjects where id = object_id('",DefaultCName,"'))\nalter table ", PDCTable, "  drop constraint ",DefaultCName,"\n"),
                if Str = "NULL" then file5x::write("    -- ") end if,
                file5x::write("alter table ", PDCTable, "  add constraint ",DefaultCName," default ", Str," for ",fieldname_map(DBFM, FieldName),"\n\n")
            end if
        end foreach,
        file5x::nl.

clauses
  l_format_changed_tables_drop_constraints(DBFM, ChangedTable, ChangedTableOldName, normal, PrimaryKeyConstraint) :-
    index_def(ChangedTable,_Index, true,  _),
    if DBFM = ms_sql_format then
        file5x::write("if exists (select * from dbo.sysobjects where id = object_id('",tableNameWithPrefix(ChangedTableOldName),"'))\n")
    end if,
    file5x::write("alter  table ", tableNameWithPrefix(ChangedTableOldName), " drop constraint ",PrimaryKeyConstraint,";\n\n"),
    DBFM = oracle_format,
    file5x::write("begin\n  execute immediate 'drop index pk_", ChangedTable, "';\nexception when others then null;\nend;\n/\n"),
    fail.
  l_format_changed_tables_drop_constraints(ms_sql_format, _, ChangedTableOldName, normal,_) :-
      file5x::write("print 'this block drops all indexes and constraints on ", ChangedTableOldName, "'\n"),
      file5x::write("declare @command_", ChangedTableOldName,  " as nvarchar(200);\n"),
      file5x::write("declare dropCursor_", ChangedTableOldName,  " cursor for select 'drop index ", ChangedTableOldName, ".' + name  from dbo.sysindexes where  id = object_id('", ChangedTableOldName, "') union\n"),
      file5x::write("    select 'alter table ", ChangedTableOldName, " drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('", ChangedTableOldName, "');\n"),
      file5x::write("open dropCursor_", ChangedTableOldName,  ";\n"),
      file5x::write("fetch next from dropCursor_", ChangedTableOldName,  " into @command_", ChangedTableOldName,  ";\n"),
      file5x::write("while @@fetch_status = 0\nbegin\n"),
      file5x::write("  EXEC sp_executesql @command_", ChangedTableOldName,  ";\n"),
      file5x::write("  print  @command_", ChangedTableOldName,  ";\n"),
      file5x::write("  fetch next from dropCursor_", ChangedTableOldName,  " into @command_", ChangedTableOldName,  ";\n"),
      file5x::write("end\nclose dropCursor_", ChangedTableOldName,  ";\n\n"),
      fail.
  l_format_changed_tables_drop_constraints(oracle_format, ChangedTable, _, normal,_) :-
     T = tablename_nd(), % not system table
        string::equalIgnoreCase(T, ChangedTable),
        PDCTable = fieldname_map(oracle_format, ChangedTable),
        file5x::write("begin\n  execute immediate 'drop index il_", PDCTable, "';\nexception when others then null;\nend;\n/\n"),
      fail.
  l_format_changed_tables_drop_constraints(oracle_format, ChangedTable, _, normal,_) :-
    databaseindex_def(ChangedTable, Index, _, false, _,_FieldNames),
      file5x::write("begin\n  execute immediate 'drop index ", Index, "';\nexception when others then null;\nend;\n/\n"),
      fail.
  l_format_changed_tables_drop_constraints(_,_,_,_,_).

clauses
  delimlist6([E1, E2, E3, E4, E5, E6 |Elements], Delim, LineSep, Out) :-
    not(Elements = []),
    !,
    delimlist([E1, E2, E3, E4, E5, E6], Delim, Out1),
    delimlist6(Elements, Delim, LineSep, Out2),
    concatlist([Out1, Delim, LineSep, Out2], Out).
  delimlist6(Elements, Delim, _, Out) :-
    delimlist(Elements, Delim,  Out).

clauses
    l_format_changed_tables_copy_data(DBFM, ChangedTable, ChangedTableOldName, TabledefType) :-
        FieldDef_List = fielddef_dt(ChangedTable,_),
        FieldNameList = [fieldname_map(DBFM, FieldName0) || fieldname_member_nd(FieldName0, FieldDef_List)],
        FieldOrFuntionNameList =[FieldName1|| fieldnametrim_member_nd(DBFM, ChangedTable, FieldName1, FieldDef_List)],
        if TabledefType = historic then
            PDCFieldList =  ["pdclasttransfrom", "pdclasttransto", "pdcwhenhist", "pdcsession"]
        elseif system_table_def(C,_,_,_,_,_)  and string::equalIgnoreCase(C, ChangedTable) then
            PDCFieldList = []
        else
            PDCFieldList = ["pdcdeleted","pdclasttrans", "pdcsession"]
        end if,
        FullFieldNameList = list::append(FieldNameList, PDCFieldList),
        FullFieldOrFuntionNameList = list::append(FieldOrFuntionNameList, [PDCFN || PDCFN0 in PDCFieldList, if PDCFN0  = "pdcsession" then PDCFN = "coalesce(pdcsession,0)" else PDCFN = PDCFN0 end if]),
        delimlist6(FullFieldNameList, ", ", "\n  ", FullFieldNameListStr),
        delimlist6(FullFieldOrFuntionNameList, ", ", "\n  ", FullFieldOrFuntionNameListStr),
        file5x::write("insert into ", fieldname_map(DBFM, ChangedTable), "(\n  ", FullFieldNameListStr, "\n  ) select\n  ", FullFieldOrFuntionNameListStr, "\n from ", ChangedTableOldName, ";\n\n\n"),
        fail.
    l_format_changed_tables_copy_data(ms_sql_format,ChangedTable, ChangedTableOldName,_) :-
        file5x::write("PRINT 'verifying the copy of ", ChangedTable, "'\n"),
        file5x::write("declare @test_",fieldname_map(ms_sql_format, ChangedTable)," numeric(10)\n"),
        file5x::write("declare @test_",ChangedTableOldName," numeric(10)\n"),
        file5x::write("select @test_",fieldname_map(ms_sql_format, ChangedTable)," = (Select count(*) from ",fieldname_map(ms_sql_format, ChangedTable),")\n"),
        file5x::write("select @test_",ChangedTableOldName," = (Select count(*) from ",ChangedTableOldName,")\n"),
        file5x::write("IF @test_",fieldname_map(ms_sql_format, ChangedTable)," = @test_",ChangedTableOldName,"\n"),
        file5x::write("BEGIN\n  EXEC sp_executesql N'sp_rename ''",ChangedTableOldName, "'', ''x", ChangedTableOldName, "'\''\n  PRINT 'copying ended ok'\nEND\n\n"),
        file5x::write("if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))\n"),
        file5x::write("EXEC sp_executesql N'drop table x", ChangedTableOldName,"'\n"),
        fail.
    l_format_changed_tables_copy_data(oracle_format,ChangedTable, ChangedTableOldName,_) :-
        file5x::write("set timing off\nspool rename.tql\nselect 'rename ",ChangedTableOldName, " to x", ChangedTableOldName,";'  \"--\" from dual\n  "),
        file5x::write("where not exists(select rownum from ", fieldname_map(oracle_format, ChangedTable), " minus select rownum from ", ChangedTableOldName, ")\n"),
        file5x::write("  and exists(select * from ", fieldname_map(oracle_format, ChangedTable), ");\n"),
        file5x::write("spool off\nset timing on\n@rename.tql\n\n"),
        fail.
    l_format_changed_tables_copy_data(_,_,_,_).


clauses
    l_format_db_sql_upgrade_write_file(oracle_format, FileName, OldVersion, Version, Comment, _OldVersionNoDot, _VersionNoDot, TabledefType) :-
        !,
        file5x::write("-- this setting can be changed if neccesary\n"),
        file5x::write("define overflowTablespace = 'users'\n"),
        file5x::write("prompt -----------------------  updating from version ", OldVersion, " to ", Version), file5x::nl,
        file5x::write("/* script body generated by EPDef */\n"),
        file5x::write("exit;\n--script not validated yet!\n"),
            file5x::write("/*\n  ", Comment, "\n*/\n\n"),
        file5x::write("\nprompt user:\nshow user\nset sqlprompt \"--\"\nset feedback off\nset heading off\nprompt sysversion:\nselect *  from sysversion;\nset heading on\n\n"),
        file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--system user\" from dual where user like 'SYSTEM%';\nspool off\n@stop.sql\nset timing on\n\n"),
        if TabledefType = normal then
                file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--sysversion\" from sysversion where name = '",staffdb_name,"' and version <> '", OldVersion,"';\nspool off\n@stop.sql\nset timing on\n\n"),
                file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--history\" from user_tables where table_name = 'SYSVERSION_HIST';\nspool off\n@stop.sql\nset timing on\n\n"),
                SettingTableNot = if simulation=true then "not " else "" end if,
                file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--simulation\" from dual where ",SettingTableNot,"exists(select * from user_tables where table_name = 'S_SETTING');\nspool off\n@stop.sql\nset timing on\n\n"),
                if generatorScope  = staffScope then
                    file5x::write("prompt lock out any running users\n"),
                    file5x::write("insert into session_blacklist(pdcsession_id,blacklisterid,info, message, pdcwhen) -- lock out any running users\n"),
                    file5x::write("select distinct pdcsession_id, 0, 'systemuser' ,'system update', dt_minut_offset(sysdate,0)\n"),
                    file5x::write("  from lock_table\n"),
                    file5x::write("  where pdcsession_id not in (select pdcsession_id from session_blacklist)\n"),
                    file5x::write("/\n"),
                    file5x::write("insert into session_blacklist(pdcsession_id,blacklisterid,info, message, pdcwhen) -- lock out any running users\n"),
                    file5x::write("select distinct ", fieldname_map(oracle_format, "id"),", 0, 'systemuser' ,'system update', dt_minut_offset(sysdate,0)\n"),
                    file5x::write("  from pdcsession\n"),
                    file5x::write("  where startat > sysdate-7 and endat > sysdate and ",fieldname_map(oracle_format, "id")," not in (select pdcsession_id from session_blacklist)\n/\n")
                end if,
                file5x::write("\n"),
                file5x::write("update sysversion set version = '", OldVersion,"LOCKED' where name = '",staffdb_name,"';\ncommit;\n\nset timing on\n")
        end if,
        if TabledefType = historic then
                file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--versionhist\" from sysversion_hist where name = '",staffdb_name,"' and version <> '", OldVersion,"';\nspool off\n@stop.sql\nset timing on\n\n"),
                file5x::write("set timing off\nspool stop.sql\nselect 'exit' \"--nothist\" from dual where not exists(select * from user_tables where table_name in( 'SYSINFO_HIST','SYSVERSION_HIST'));\nspool off\n@stop.sql\nset timing on\n\n")
        end if,

        file5x::write("\ntruncate table transactioncommit;\ninsert into transactioncommit(pdcSession,pdcLasttrans,commitId,committed) select pdcSession,pdcLasttrans,commitId,committed from transactioncommitlog where committed > sysdate-3;\ncommit;\n\n"),
        file5x::write("\n/* insert the nessesary  modifying sql here. Dont use default when adding columns */\n\n /* alter table dutyadjustments modify (servicecode varchar2(8)); */\n",
                "  /* alter table staffuser add(protected NUMBER(5) NULL);\n     update staffuser set protected = 0;\n     commit;\n     alter table staffuser modify(protected NOT NULL);\n  */ \n\n"),
        l_format_db_sql_upgrade_write_file_inner(oracle_format, TabledefType),
        file5x::write("\nset timing off\n\n"),
        l_format_db_sql_always_write_file(oracle_format, TabledefType),


        if TabledefType = normal then
            frontstring(Comment, 150, ShortComment,_),
            FromToStr = string::format("%s to %s", OldVersion, Version),
            file5x::write("\ninsert into ", tableNameWithPrefix("database_change"), "(", extraFirstFieldName("database_change"), "changeuser, changetime, changeindex, changeid, changedescription, changeinternal, changevss, pdcdeleted, pdclasttrans) \n"),
            file5x::write("   select\n"),
            if simulation = true then
                file5x::write("        -1,\n")
            end if,
            file5x::write("        user || '/' || sys_context ('USERENV', 'OS_USER') ,\n    to_char(sysdate,'YYYY-MM-DD HH24:MI:SS'),\n"),
            file5x::write("      seq_database_change.nextval,\n    '", OldVersion, "' ScriptNummer,\n"),
            file5x::write("      'Database version updated from ", OldVersion, " to ", Version, "' EksternBeskrivelse,\n"),
            file5x::write("      'Database version updated from ", FromToStr, " - ", ShortComment, "' InternBeskrivelse,\n"),
            file5x::write("     '$","Date: 2010-07-26 13:32:25+02:00 $, $Author: leo_schou-jensen $, $","Workfile: " ),
            file5x::write(  FileName," $, $", "Revision: 78 $',\n"),
            file5x::write("         0,\n    0\n  from sysversion where name = '",staffdb_name,"' and version in('", OldVersion, "','", OldVersion, "LOCKED')", sqlTerminator, "\n\n"),

            file5x::write("prompt update sysversion to ",Version,"\n"),
            file5x::write("update sysversion set version = '",Version,"' where name ='", staffdb_name,"'", sqlTerminator, "\n\n"),
            if generatorScope = admDBInStaffDBScope then
                file5x::write("update sysversion set version =  #insert staff version# where name = '", staffForAdmDbScope_name,"'", sqlTerminator, "\n")
            end if
        end if,

        if TabledefType = historic then
                file5x::write("prompt update sysversion_hist to ",Version,"\n"),
                file5x::write("update sysversion_hist set version = '",Version,"' where name ='",staffdb_name,"';\n\n")
            end if,

        file5x::write("commit;\n\n"),

        file5x::write("prompt -----------------------  updating from version ", OldVersion," to ", Version, " ended\nexit\n"),
        succeed.
    l_format_db_sql_upgrade_write_file(ms_sql_format, FileName, OldVersion, Version, Comment, _OldVersionNoDot, _VersionNoDot, TabledefType) :-
        !,
        file5x::write("-- prompt -----------------------  updating from version ", OldVersion, " to ", Version), file5x::nl,
        file5x::write("-- script body generated by EPDef \n"),
        file5x::write("begin transaction\n\n"),
        file5x::write("if not exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))\n"),
        file5x::write("EXEC sp_executesql N'truncate table transactionCommit'\n"),
        file5x::write("if not exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))\n"),
        file5x::write("EXEC sp_executesql N'insert into transactioncommit(pdcSession,pdcLasttrans,commitId,committed) select pdcSession,pdcLasttrans,commitId,committed from transactioncommitlog where committed > getdate()-3'\n"),
        file5x::write("commit transaction;\n\n"),

        file5x::write("begin transaction\nset ansi_padding off;\n\ndeclare @test numeric(1)\ndeclare @testtext varchar(100)\n\n"),

        file5x::write("PRINT 'Updating from version ", OldVersion, " to ", Version, "(", FileName,")'\n"),
        Suffix = varM{string}::new(""),
        if TabledefType = historic then
            Suffix:value := "_hist",
            file5x::write("select @test = (Select count(*) from sysversion_hist where version <> '", OldVersion,"' and name = '",staffdb_name,"')\n")
        end if,
        if TabledefType = normal then
            file5x::write("select @test = (Select count(*) from sysversion where version <> '", OldVersion,"' and name = '",staffdb_name,"')\n")
        end if,

        file5x::write("IF @test > 0\n"),
        file5x::write("BEGIN\n	select @testtext = (select max(version) from sysversion",Suffix:value," where name = '",staffdb_name,"')\nPRINT 'Database version is not ", OldVersion, " it''s ' +  @testtext\n   	PRINT ' '\nEND\nELSE\nBEGIN\n-- no go statements in the BEGIN END BLOCK\n\n-- insert the nessesary  modifying sql here. Dont use default when adding columns\n\n",
                "  -- alter table shifttype add availregreq numeric(5,0) null\n\n",
                "  -- EXEC sp_executesql N'update shifttype set availregreq = 0'\n\n",
                "  -- alter table shifttype alter column availregreq numeric(5,0) not null\n\n\n",
                "  -- alter table staffuser alter column protected numeric(5,0) not null\n\n\n--  Here goes ordanary sql ' it must be dynamic parsed if it changed new fields\n",
                "  -- EXEC sp_executesql N'update shifttype set availregreq=1 where substring(shifttypelabel,1,2) in (''Sy'',''SY'')'\n\n",
                "  delete setting where name = 'databasepath'\n"
                "  if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))\n",
                "  insert into setting values('databasepath', '$(DatabasePath)', '', 0,0,0)\n"),
        file5x::nl,
        l_format_db_sql_upgrade_write_file_inner(ms_sql_format, TabledefType),
        l_format_db_sql_always_write_file(ms_sql_format,TabledefType),


        file5x::write("insert into table_sequence select 'seq_database_change',1,0,10000  where not exists(select * from table_sequence  where sequence_name = 'seq_database_change')\n"),

        file5x::write("update table_sequence set last_number=(last_number+1) where sequence_name='seq_database_change'\n\n\n"),

        file5x::write("insert into database_change(changeuser, changetime, changeindex, changeid, changedescription, changeinternal, changevss, pdcdeleted, pdclasttrans) \n"),
        file5x::write("    select\n        SYSTEM_USER,\n    convert(varchar,getdate()),\n"),
        file5x::write("      last_number,\n    '", OldVersion, "' ScriptNummer,\n"),
        file5x::write("      'Database version updated from ", OldVersion, " to ", Version, "' EksternBeskrivelse,\n"),
        frontstring(Comment, 150, ShortComment,_),
        file5x::write("      'Database version updated from ", OldVersion, " to ", Version, " - ", ShortComment, "' InternBeskrivelse,\n"),
        file5x::write("     '$","Date: 2010-07-26 13:32:25+02:00 $, $Author: leo_schou-jensen $, $","Workfile: ",FileName," $, $", "Revision: 78 $',\n"),
        file5x::write("         0,\n    0\n  from table_sequence, sysversion \n  where name = '",staffdb_name,"' and version = '", OldVersion, "'  \n    and sequence_name='seq_database_change' ;\n\n"),

        file5x::write("update sysversion set version = '",Version,"' where name = '", staffdb_name,"';\n\n"),

        file5x::write("END\n\n"),

        file5x::write("SET ANSI_PADDING ON;\ncommit transaction;\n"),
        file5x::write("print ' -----------------------  updating from verion ", OldVersion," to ", Version, " ended'\n"),
        writeChangedProcedures(ms_sql_format).

class predicates
    writeChangedProcedures:(database_output_format).
clauses
    writeChangedProcedures(Format) :-
        delim := "---------new and changed procedures ------------------------------------\n",
        if Format = oracle_format then
            FormatStr = "oracle",
            Sep = "/\n"
        else
            FormatStr = "ms_sql",
            Sep = "\n"
        end if,
        foreach ObjName in list::sortBy(string::compareIgnoreCase, [O||changed_table_field(O, _, Changed, _) ,not(Changed = dbdeleted)]) do
            foreach procedure_def(FormatStr, ProcedureName, ProcedureScript) do
                if string::equalIgnoreCase(ProcedureName, ObjName)  or ObjName = "procedures"  then
                    file5x::write(delim, "/* ", ProcedureName, " */\n"),
                    delim := "",
                    file5x::write(ProcedureScript, "\n", Sep)
                end if
            end foreach
        end foreach.

class predicates
    catenate : (Elem* Front, Elem* Tail, Elem* List[out]).
clauses
    catenate(Front, Tail, List) :-
        List = list::append(Front, Tail).
class predicates
    eq_if_then_else : (Elem, Elem, Elem2, Elem2) -> Elem2.
clauses
    eq_if_then_else(E, E, E2, _) = E2 :-
        !.
    eq_if_then_else(_,_,_, E2) = E2.

clauses
    nowStr() = TimeStr :-
        Time = time::now(),
        TimeStr = string::concat(Time:formatDate("yyyy.MM.dd"), " ", Time:formatTime("HH:mm")).
clauses
    getWindowsUserStr() =  systemInformation_api::getUserNameEx(systemInformation_native::nameDisplay).


class predicates
    concatlist:(string*, string [out]).
clauses
    concatlist(EL, E) :-
        E = string::concatList(EL).

/*******************************************************/

class predicates
    getReferenceComment:(fieldreference, string* CurrentCommentList) -> string* CommentList. /* 0 or 1 element*/
clauses
    getReferenceComment(Reference, CurrentCommentList) = list::append(ReferenceList, CurrentCommentList) :-
        if Reference = father(Table) then
            ReferenceList = [string::concat("father ", Table, " " )]
        elseif Reference = follows(Table) then
            ReferenceList = [string::concat("follows ", Table)]
        elseif Reference = foreignkey(ForeignKeyPropertyList, RefTable, Field) then
            ReferenceList = [string::write("foreign key to ", RefTable, ".", Field, if not(ForeignKeyPropertyList = []) then toString(ForeignKeyPropertyList)  else "" end if)]
        elseif Reference = embeddedReferences(EL) then
            ReferenceList = [string::concat("Embedded references: ", string::concatWithDelimiter([FT||foreignkey(_,FT,_) in EL], "; "))]
        else
            ReferenceList = []
        end if.

clauses
    fieldComment(_, FieldDef) = [] :-
        dbtools::none = getComment(FieldDef),
        !.
    fieldComment(_, FieldDef) = [Comment] :-
        comment(Comment) = getComment(FieldDef),
        !.
    fieldComment(_, FieldDef) = CommentList :-
        commentlist(CommentList) == getComment(FieldDef).

clauses
    version(Version, Comment) :-
        version_def(staffScope, Version, Comment),
        !.
    version("unknown", "").

clauses
group_nd(Group, GroupComment, [P || tableGroupProperty(P) = list::getMember_nd(Properties)])  :-
    group_def(Group, GroupComment, Properties).
clauses
    table_nd(TablenameX, Responsible, Objectname, Group, ReferenceList, [P || objectProperty(P) = list::getMember_nd(ObjectPropertyList)], Validity, SliceFieldListList, PPL, FieldDef_list, VirtualFielddefList) :-
        table_def(Tablename, tuple(_,_,Responsible),Objectname, Group, ScopeList, validity_relevance_tablereference(Validity,_,_,_,ReferenceList),lsrw(_,_,SliceFieldListList,_), ObjectPropertyList,  _, PPL0,FieldDef_List, VirtualFielddefList),
        list::isMember(staffScope, ScopeList),
        TablenameX = Tablename,
        PPL = list::append(getVirtual_PrologProperties(Tablename, VirtualFielddefList), PPL0).

clauses
    object_nd(ObjectNameX, Responsible, Group, ReferenceList, [P || objectProperty(P) = list::getMember_nd(ObjectPropertyList)], Validity, PPL, FieldDef_list, VFieldDef_List) :-
        object_def(ObjectName, Responsible, Group, ReferenceList,ObjectPropertyList, Validity, _, PPL, FieldDef_List,VFieldDef_List),
        ObjectNameX = ObjectName.

clauses
    index_nd(TableI, IndexI, Primary_index, IndexFieldNameList) :-
        index_def(Table, Index, Primary_index, IFDL),
        TableI = Table,
        IndexI = Index,
        IndexFieldNameList = indexfieldist_fieldNameList(IFDL).


clauses
    external_domain_dt(DomainName, Manual) = if QualifiedDomainName = "" then ExternalQualifiedDomainName else QualifiedDomainName end if:-
        domain_def(DomainNameX,_, Manual, external(ExternalQualifiedDomainName, QualifiedDomainName), _, _),
        string::equalIgnoreCase(DomainName, DomainNameX),
        !.
    external_domain_dt(DomainName, false) = string::format("staffrel::opt%", initCap(EnumName)) :-
        domain_def(DomainNameX,_,_, optional(EnumName), _, _),
        string::equalIgnoreCase(DomainName, DomainNameX),
        !.

clauses
    external_domain_classname_dt(DomainName) = FieldDomainNameClassname :-
        domain_def(DomainNameX,_,_, external(QualifiedDomainName, _), _, _),
        string::equalIgnoreCase(DomainName, DomainNameX),
        [FieldDomainNameClassname, _] = string::split_delimiter(QualifiedDomainName, "::"),
        !.
    external_domain_classname_dt(DomainName) = "staffrel" :-
        domain_def(DomainNameX,_,_, optional(_), _, _),
        string::equalIgnoreCase(DomainName, DomainNameX),
        !.

clauses
    table_comment_dt(TableIn, CommentList) :-
        table_comment(Table, CommentList),
        string::equalIgnoreCase(TableIn, Table),
        !.

/*******************************************************/
class predicates
    write_validate_column:(database_output_format).
clauses
    write_validate_column(ms_sql_format) :-
        !.
    write_validate_column(_) :-
      file5x::write("CREATE OR REPLACE procedure validateColumn(doIt in varchar2, tName IN varchar2, cName IN varchar2, cLength IN number, cNull In varchar2, cDefault IN varchar2)\n"),
      file5x::write(" IS\n"),
      file5x::write("  sqltext varchar(16000);\n"),
      file5x::write("  aDataType varchar(100);\n"),
      file5x::write("  aDataLength number;\n"),
      file5x::write("  aDataPrecision number;\n"),
      file5x::write("  aNullable varchar(100);\n"),
      file5x::write("  aDataDefault varchar(1000);\n"),
      file5x::write("  no_col EXCEPTION;    \n"),
      file5x::write("cursor COL is\n"),
      file5x::write("    select data_type, data_length, data_precision, nullable, data_default from user_tab_columns where table_name = upper(tName) and column_name = upper(cName);\n"),
      file5x::write("BEGIN\n"),
      file5x::write("  open Col;\n"),
      file5x::write("  fetch Col into aDataType, aDataLength, aDataPrecision, aNullable, aDataDefault ;\n"),
      file5x::write("  if Col%NOTFOUND then\n"),
      file5x::write("       DBMS_OUTPUT.PUT_LINE('-- no data for '|| tName || '.' ||cName || ';');\n"),
      file5x::write("  else\n"),
      file5x::write("        if aDataLength < cLength and aDataType = 'VARCHAR2' then\n"),
      file5x::write("            sqlText := 'alter table '|| tName || ' modify ' || cName || ' varchar2(' || to_char(cLength) || ')';\n"),
      file5x::write("             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("             if doIt = 'Y' then\n"),
      file5x::write("                execute immediate sqltext;\n"),
      file5x::write("            end if;\n"),
      file5x::write("        end if;\n"),
      file5x::write("      \n"),
      file5x::write("        if aDataPrecision < cLength and aDataType = 'NUMBER' then\n"),
      file5x::write("          if cLength <= 10 then            \n"),
      file5x::write("            sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(' || to_char(cLength) || ')';\n"),
      file5x::write("          else\n"),
      file5x::write("            if cLength = 20 then\n"),
      file5x::write("              sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(20,5)';\n"),
      file5x::write("            else\n"),
      file5x::write("              sqlText := '-';\n"),
      file5x::write("            end if;\n"),
      file5x::write("          end if;\n"),
      file5x::write("           if sqlText <> '-' then\n"),
      file5x::write("             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("             if doIt = 'Y' then\n"),
      file5x::write("               execute immediate sqltext;\n"),
      file5x::write("            end if;\n"),
      file5x::write("          end if;\n"),
      file5x::write("      end if;\n"),
      file5x::write("      \n"),
      file5x::write("        if aNullable <> cNull then\n"),
      file5x::write("            if cNull = 'Y' then\n"),
      file5x::write("                sqlText := 'alter table '|| tName || ' modify ' || cName || ' null';\n"),
      file5x::write("            else\n"),
      file5x::write("                sqlText := 'alter table '|| tName || ' modify ' || cName || ' not null';\n"),
      file5x::write("            end if;\n"),
      file5x::write("             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("             if doIt = 'Y' then\n"),
      file5x::write("                execute immediate sqltext;\n"),
      file5x::write("            end if;\n"),
      file5x::write("      end if;\n"),
      file5x::write("        \n"),
      file5x::write("      if aDataDefault is null and  cDefault is not null  then\n"),
      file5x::write("          if lower(cDefault) <> 'null' then\n"),
      file5x::write("            if aDataType = 'VARCHAR2' or aDataType = 'CLOB'  then\n"),
      file5x::write("                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';\n"),
      file5x::write("            else\n"),
      file5x::write("                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';\n"),
      file5x::write("            end if;            \n"),
      file5x::write("             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("             if doIt = 'Y' then\n"),
      file5x::write("                execute immediate sqltext;\n"),
      file5x::write("            end if;\n"),
      file5x::write("          end if;\n"),
      file5x::write("         end if;\n"),
      file5x::write("      \n"),
      file5x::write("      if aDataDefault is not null and cDefault is null  then\n"),
      file5x::write("          if lower(aDataDefault) <> 'null' then\n"),
      file5x::write("            sqlText := 'alter table '|| tName || ' modify ' || cName || ' default null';\n"),
      file5x::write("             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("                 if doIt = 'Y' then\n"),
      file5x::write("                    execute immediate sqltext;\n"),
      file5x::write("                end if;\n"),
      file5x::write("            end if;\n"),
      file5x::write("      end if;\n"),
      file5x::write("      \n"),
      file5x::write("      if aDataDefault is not null and cDefault is not null  then\n"),
      file5x::write("        if aDataDefault <> cDefault then\n"),
      file5x::write("            if aDataType = 'VARCHAR2'  or aDataType = 'CLOB'  then\n"),
      file5x::write("                if aDataDefault = ''''|| cDefault ||'''' then\n"),
      file5x::write("                    sqlText := '-';\n"),
      file5x::write("                else\n"),
      file5x::write("                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';\n"),
      file5x::write("                end if;\n"),
      file5x::write("            else\n"),
      file5x::write("                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';\n"),
      file5x::write("            end if;            \n"),
      file5x::write("            if sqlText <> '-' then\n"),
      file5x::write("                DBMS_OUTPUT.PUT_LINE(sqltext|| ';');\n"),
      file5x::write("                if doIt = 'Y' then\n"),
      file5x::write("                    execute immediate sqltext;\n"),
      file5x::write("                end if;\n"),
      file5x::write("            end if;\n"),
      file5x::write("         end if;\n"),
      file5x::write("      end if;\n"),
      file5x::write("      end if;\n"),
      file5x::write("    \n"),
      file5x::write("  close Col;\n"),
      file5x::write("  END;\n"),
      file5x::write("/\n"),
      file5x::write("\n").


class predicates
    getChecksumStringToken:(string String) -> string ChecksumString.
clauses
    getChecksumStringToken(String) = ChecksumString :-
        TableVersionMD5Checksum = cryptography::md5(binary::mkBinary(string8::toCodePage(String, codepageid::codePage_usascii))),
        ChecksumString = string::replaceAll(string::replaceAll(string::replaceAll(cryptography::base64_encode(TableVersionMD5Checksum),"+", ""),"/", ""),"=", "").

class predicates
    getTableChecksumString_dt:(table TableName) -> string ChecksumString determ.
clauses
    getTableChecksumString_dt(TableName) = getChecksumStringToken(toString(FieldNameListType)) :-
        FDL = fielddef_dt(TableName, _),
        FieldNameListType = [tuple(FN, dbtools::getValueType(FD), dbtools::getIndexLength(FD))  || FD  in FDL, FNLower = string::toLowerCase(dbtools::getFieldName(FD)), if string::hasPrefix(FNLower, "pdc", FN) then else FN = FNLower end if].

end implement parse

