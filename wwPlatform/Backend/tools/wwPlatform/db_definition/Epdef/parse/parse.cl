class parse
    open core

/*

<DBDef>    ::= (<Decl>|<Version>|<PropertiesDefinition>|<Table>|<Object>|<Index>|<Enum>| <Domain>|<Constraint>)+|<Procedure>|<Sequence>|<fieldConstraintsDefinition> <TablegroupsDefinition>|<FunctionsDefinition>|<Perspectives>

<Scope> ::= "staff" | "staffadm"  | "ww"
--the scope of the object - this allows that tables can be defined in severel scopes at once

<Decl>     ::= define <Constant> = <Token> "finish" define
-- a simple litteral substitution - used for "types" and constants

<Version> ::= "database" "version" <Scope> Version "old" OldVersion <Comment>
-- version for current datamodel. OldVersion and Version are used for genererating update script names

<Sequence> ::= "sequence" <name> <scope>* : ["manual" ["string"] ] [ <sequencetimes>] [<sequencecache>] "finish" "sequence"
-- Oracle or MSSQL Sequence  or MSSqlServer tablebases equivalent
<sequencetimes> ::= "times" <number>
-- increment == step between gotten numbers
<sequencecache> ::= cache <number>
-- sequence cache - how big a cache does the database server used


<PropertiesDefinition> ::= "properties" <"table"|"group"|"field"> <Property>+ "finish" "properties"
-- properties are used to add functionality to tables(and objects), tablegroups and fields. Properties my be used by the code generator or by the program
<Property> ::= PropertyName Remark

<TablegroupsDefinition> ::= "tablegroups" (Groupname Remark <Properties>)+ "finish" "tablegroups"
-- any table must belong to a tablegroup - the generator can iterate over tablegroups - these are for structure only

<FieldConstraintsDefinition> ::= "fieldconstraints" (Name Remark )+ "finish" "fieldconstraints"
-- name constraint to be used for table fields. Adds validations "is_lowercase" "name_token"

<Perspectives> ::= "perspectives" (Perspective Remark )+ "finish" "perspectives"
-- a perspective is a special named slice - used for generating different where clauses - database index must exists

<FunctionDefinition> ::= "functions" (Functionname Remark)+ "finish" "functions"
-- a function is a special way to produce default values for field


<Table>    ::= table  <TableScope>* :   <Tablename> <TableVersion><TableNumber>  <Responsible> <ObjectName> <Comment>+  group <tablegroup> is <TableProperties> <Fields> <Constraints> <ExtendedInfo> <References> <LabelInfo>  "finish" table
<Responsible> = "responsible" Name "updated" YYYYMMDD
<Object>    ::= object  <ObjectName> <Responsible> <Comment>+  group <tablegroup> is <TableProperties> <Fields> <References> <LabelInfo> "finish" object
<SystemTable>    ::= systemtable   <TableScope>* : <Tablename> <Comment>+ group <tablegroup> is <TableProperties> <Fields> <Constraints> "finish" systemtable
<LocalTable>    ::= localtable <LocalTablename> <Comment>+ group <tablegroup> functor FunctorName is <TableProperties> <CodePlace><Fields> "finish" localtable

<Properties> ::= ( <none> | '(' <Property>+ ')' )

<Interface>::= interface <Tablename> (read |  write) <InterfaceIndex>  <Comment>+ is (<Fieldname>[,<Fieldname>]*) "finish" interface

  <PATH> is relative to .. : Bizlogic
  <Field>  ::= <Fieldname> [/SerializeName] : <Fieldtype>[(<MaxLength>)] <FieldAttbrs> <Properties> <Comment>+
    <Fieldtype> ::= ... | (list|set) of localTable [(<FieldLength>)] | (list|set) of Domain  [(<FieldLength>)]  | (list|set) of Enum  [(<FieldLength>)]

    <FieldAttbrs>::= <OptMandatoryOrNull> <OptMetaType> <OptVirtual> <OptShow><OptDefault> <OptReference> <OptObject>
    <OptMandatoryOrNull>::= free | mandatory | null
    <OptMetaType>::= <nothing> | <MetaType>
    <OptVirtual> ::= <nothing> | "virtual" | "virtualread"
     <OptShow>::= <nothing> | <show> | <noShow>
    <OptDefault>::= <nothing> | default <Value> | function Name|manual | sequence <Name>|manualsequence <Name> | identity <Name>
    <OptReference>::= <nothing> | follows <Tablename>; "foreignkey" ForeignKeyPropertyList Tablename.Fieldname  | father
    ForeignKeyPropertyList =  ["(" ForeignkeyProperties* ")"]
    ForeignkeyProperties =  all ; null ; time; noValidate.
    <OptObject>::= <nothing> | "as" "object" <ObjectName> <ManualPrologObjectName>



  <LabelInfo> ::=   <ShortLabel> <Label> <DefaultFields>
  <ExtendedInfo> ::=   <Lockfields> <FULLSliceSet><SliceSet>*
  <Constraints> ::= <PrimaryKey> <Validity> <Relevance> <Snapshot> <Erase><References>* <PrimaryDatabaseKey>* <Constraint>*

  <Comment> ::= "/ *" comment "* /"       Comment is a token incapsulated in {  } this is done by the parser
                 Not space between / and *

    <PrimaryKey>::= primary key (<Fieldname>[,<Fieldname>]*)
    <Validity> ::= "validity" "relevance" ("none" | "unknown" | "complex" Comment) | "validty" "table"  <TableName> | "validity" <Fieldname> | "validity" "(" <Fieldname> "," <Fieldname> ")"
    <Relevance> ::= "relevance" <Fieldname> | "relevance" ("full" | "unknown" | "complex" Comment) | "relevance" "table" <TableName>
    <Snapshot> ::= "snapshot" (<Fieldname>[,<Fieldname>]*) | "snapshot" ("unknown" | "full" | "complex" Comment) | "snapshot" "table" <TableName>
    <Erase> ::= "erasemodule"  ("unknown" | <FieldExpr> | "none" | "complex" Comment)
    <References> ::= "reference" ForeignKeyPropertyList  "(" <FieldName>+")" to <Tablename> "(" <FieldName>+")" <OptObject>

    <Lockfields>::= lock on (<Fieldname>[,<Fieldname>]*)  | no lock
    <FULLSliceSet>::= full slice (<Fieldname>[,<Fieldname>]*) | no slice
    <SliceSet>::= (web | [boolean]perspective <Name>) slice (<Fieldname>[,<Fieldname>]*)
    <ShortLabel>::= shortlabel <FieldnameExpr> | shortlabel (<FieldnameExpr>[,<FieldnameExpr>]*)
    <Label>::= label <FieldnameExpr> | label (<FieldnameExpr>[,<FieldnameExpr>]*)
    <DefaultFields>::= defaultfields (<Fieldname>[,<Fieldname>]*)


    <Constraint>::= foreign <ForeignType> <Constraintname> (<FieldnameIntv>[,<FieldnameIntv>]*)
                    -> <Table> : (<FieldnameIntv>[,<FieldnameIntv>]*)
      <ForeignType>  ::= key | relation1n | relation101
      <FieldnameIntv>::= <Fieldname> [ - <Fieldname>]

<Index>    ::= index <Indexname> on <Tablename> is [private]
               (<Fieldname>[[-](<Unsigned>)])[,+] "finish" index
<Enum>    ::= "enum"  <enumname> is
               (<functorname> <integerValue>   <LanguageKey> <hide> <Comment>) +
              "finish" enum
<EnumTable>    ::= "enumtable"  <enumname> is
                "fields" "(" (<FieldName> <MetaValueType> ")"
               (<functorname> <integerValue>   <LanguageKey> <hide> <FieldValueList> <Comment>) +
              "finish" enum
<Domain> ::= "domain" <DomainName> <CodedLLength> (automatic |manual)  ["default" <defaultvalue>"](( "<qualified domainname>"  * ) |   ( optional "enumname")) "finish" domain

<DatabaseIndex>    ::= databaseindex <Indexname> <Comment>+ on <Tablename> is
               (<Fieldname>)[,+] "finish" databaseindex
<Procedure> ::= procedure <DatabaseType> <ProcedureName> <tokenlist> "finish" procedure
<DbType> ::= dbtype <DatabaseType> <TypeName> <tokenlist> "finish" dbtype
<Initialize> ::= procedure <DatabaseType> <BlockName> <tokenlist> "finish" procedure
*/


domains
    database_output_format =
        oracle_format;
        ms_sql_format.

 domains
        tabledefType = normal; historic; blob.

        perspectiveSlice = perspective(string Name,  boolean Primary, string* FieldList).

        prologProperty = pp(string Name, string Type, string* TableList, string Comment, dbtools::commonProperty_List).


properties
    generatorScope : dbtools::scope.
    varcharLengthUnitProperty : string.
    filenameSuffix : string.



constants
   generated_section_indicator : string ="% These clauses are maintained automatically, do not update them manually.".

 predicates
    format_db_sql : (
        database_output_format,
        dbtools::scope,
        string PostFix,
        string OutputFileName,
        tabledefType TabledefType,
        boolean Simulation).

parse_epdblist_dt: (string* FileList, string ProFile) determ.

% Filename = "" means no generation
constants_generate : (string FileName).
domains_generate : (string FileName).

code_generate : (string FileName).

code_generate_csharp : (string FileName).

code_generate_csharpdb : (string FileName).

code_generate_tablefieldlist : (string FileName).

predicates % for file generation
    fieldComment:(string Table,  dbtools::fieldDef) -> string*.
    version:(string Version [out], string Comment [out]).
    group_nd:(string Name, string GroupDescription, string* Properties ) nondeterm(o,o,o).
    table_nd:(string Tablename, string Responsible, string Objectname, string Group, dbtools::tablereference* ReferenceList, string* Properties, dbtools::timeDimension, perspectiveSlice*SliceFieldListList, prologProperty*, dbtools::fieldDef_list, dbtools::fieldDef_list VirtualFielddefList)
    nondeterm(o,o,o,o,o,o,o,o,o,o,o)
    nondeterm(i,o,o,o,o,o,o,o,o,o,o)
    nondeterm(o,o,o,i,o,o,o,o,o,o,o).

    table_comment_dt : (string Table, string* Comment [out]) determ.

    object_nd:(string ObjectName, string Responsible, string Group, dbtools::tablereference* ReferenceList, string* Properties, dbtools::timeDimension, prologProperty*, dbtools::fieldDef_list FDL,dbtools::fieldDef_list VFDL)
    nondeterm(o,o,o,o,o,o,o,o,o)
    nondeterm(i,o,o,o,o,o,o,o,o)
    nondeterm(o,o,i,o,o,o,o,o,o).

     index_nd:(string Table, string Index, boolean Primary_index, string* FieldNames)
     nondeterm(o,o,o,o)
     nondeterm(i,o,o,o)
     nondeterm(i,o,i,o)
     nondeterm(i,i,o,o).



     external_domain_dt:(string DomainName, boolean Manual [out]) -> string ExternalQualifiedDomainName determ.
     external_domain_classname_dt:(string DomainName) -> string FieldDomainNameClassname determ.

 predicates
    fieldname_map:(database_output_format, string Fieldname /* Tablename */) -> string.

 predicates
    nowStr:() -> string.
    getWindowsUserStr:() -> string.

 predicates
  metavaluetype_prologtype : (dbtools::metaValueType) -> string.

properties
    fieldpropertyList : string*(o).

end class parse