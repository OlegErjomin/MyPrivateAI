% Copyright PDC

namespace wwPlatform

implement dbMetaInfo
    open core, odbcStatement, dbManagement

constants
    oracleServerVer11 = 11.

%=====================================================================================================
% get SQL Object List
%
% Get the full list of SQL Tables/Views/Functions in the database
%=====================================================================================================
constants
    mssql_getSQLObjectList = @"
SELECT name, type_desc
FROM sys.objects
WHERE type_desc IN ('USER_TABLE','VIEW','SQL_INLINE_TABLE_VALUED_FUNCTION','sql_table_valued_function','CLR_TABLE_VALUED_FUNCTION','SQL_SCALAR_FUNCTION')
ORDER BY name".
    orasql_getSQLObjectList = @"SELECT table_name, 'USER_TABLE', 'a'  FROM user_tables UNION select view_name, 'VIEW', 'a' FROM user_views UNION
SELECT user_objects.object_name, type_name, data_type FROM user_objects
JOIN user_arguments ON user_objects.object_name = user_arguments.object_name and user_arguments.in_out = 'OUT'
WHERE OBJECT_TYPE = 'FUNCTION' and user_objects.object_name in (SELECT object_name FROM user_objects WHERE OBJECT_TYPE IN ('FUNCTION'))".
    % PostgreSQL: same result shape and type_desc names as the MS-SQL query
    pgsql_getSQLObjectList = @"
SELECT c.relname, CASE WHEN c.relkind IN ('v', 'm') THEN 'VIEW' ELSE 'USER_TABLE' END
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p', 'v', 'm') AND n.nspname = ANY (current_schemas(false))
UNION
SELECT p.proname, CASE WHEN p.proretset THEN 'SQL_TABLE_VALUED_FUNCTION' ELSE 'SQL_SCALAR_FUNCTION' END
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE p.prokind = 'f' AND p.prorettype NOT IN ('trigger'::regtype, 'void'::regtype) AND n.nspname = ANY (current_schemas(false))
ORDER BY 1".

clauses
    getSQLObjectList(ODBCConnection) = List :-
        ServerType = getServerType(ODBCConnection),
        Query = getSQLByServerType(ServerType, mssql_getSQLObjectList, orasql_getSQLObjectList, pgsql_getSQLObjectList),
        Stmt = ODBCConnection:execDirect(Query),
        try
            if ServerType = oracle then
                bindCols(Stmt, ServerType, [tuple(1, 256, string), tuple(2, 256, string), tuple(3, 256, string)]),
                List =
                    [ tuple(SQLObject, ObjectType) ||
                        Stmt:fetch_nd(),
                        SQLObject = getColValueAsString(Stmt, 1, ServerType),
                        SQLTableType = getColValueAsString(Stmt, 2, ServerType),
                        DataType = getColValueAsString(Stmt, 3, ServerType),
                        ObjectType = getObjectType(SQLTableType, DataType, SQLObject)
                    ]
            else
                bindCols(Stmt, ServerType, [tuple(1, 256, string), tuple(2, 256, string)]),
                List =
                    [ tuple(SQLObject, ObjectType) ||
                        Stmt:fetch_nd(),
                        SQLObject = getColValueAsString(Stmt, 1, ServerType),
                        SQLTableType = getColValueAsString(Stmt, 2, ServerType),
                        ObjectType = getTableType(string::toLowerCase(SQLTableType))
                    ]
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% getSQLObjectInfo
%
% Get Cols for requested SQL Objects(Tables, Views, Functions)
% returned Colloumns = TableName, TableType -- {ColName, ColType, isIdentity, isInput, ColLength, isNullable, ColOrder}*
%=====================================================================================================
constants
% TODO: how to retrieve properly output functions parameters???
    orasql_GetObjectInfo11 = @"
SELECT table_name, all_objects.OBJECT_TYPE, column_name, data_type, 'NO', 0, 0, data_length, nullable, column_id, 0
FROM ALL_TAB_COLUMNS
JOIN all_objects ON ALL_TAB_COLUMNS.table_name = all_objects.object_name
WHERE ALL_TAB_COLUMNS.TABLE_NAME in (%s)
UNION
SELECT user_objects.object_name, object_type, type_name, data_type, 'NO', 0, 0, 0, 'Y', 1, 0 FROM user_objects
JOIN user_arguments ON user_objects.object_name = user_arguments.object_name and user_arguments.in_out = 'OUT'
WHERE OBJECT_TYPE = 'FUNCTION' and user_objects.object_name in (%s)
".
    orasql_GetObjectInfo = @"
SELECT table_name, user_objects.OBJECT_TYPE, column_name, data_type, identity_column, data_precision, data_scale, data_length, nullable, column_id, 0
FROM USER_TAB_COLUMNS
JOIN user_objects ON USER_TAB_COLUMNS.table_name = user_objects.object_name
WHERE USER_TAB_COLUMNS.TABLE_NAME in (%s)
UNION
SELECT user_objects.object_name, object_type, type_name, data_type, 'NO', data_precision, data_scale, 0, 'Y', 1, 0 FROM user_objects
JOIN user_arguments ON user_objects.object_name = user_arguments.object_name and user_arguments.in_out = 'OUT'
WHERE OBJECT_TYPE = 'FUNCTION' and user_objects.object_name in (%s)
".
    mssql_GetObjectInfo = @"
SELECT o.name, o.type_desc, c.name, t.name, is_identity, c.precision, c.scale, c.max_length, c.is_nullable, c.column_id,
IIF(OBJECTPROPERTY(OBJECT_ID(o.name), 'TableTemporalType') = 2, 1, 0)
FROM
  sys.objects o
  LEFT OUTER JOIN sys.columns AS c ON o.object_id = c.object_id
  LEFT OUTER JOIN sys.types AS t ON c.user_type_id=t.user_type_id
WHERE
  o.name IN (%s)".
    mssql_GetFunctionInfo = @"
SELECT object_name(c.object_id), 'sql_table_valued_function', c.name, t.name, 0, c.precision, c.scale, c.max_length, t.is_nullable, c.parameter_id, 0
FROM sys.parameters AS c JOIN sys.types AS t ON c.user_type_id=t.user_type_id
where object_name(c.object_id) IN (%s)".
    orasql_GetFunctionInfo =
        @"select object_name, 'FUNCTION', argument_name, data_type, 'NO', data_precision, data_scale, data_length, 'Y', position, 0, in_out from user_arguments where object_name in (%s)".
    % PostgreSQL: the results have the same shape as the MS-SQL queries, so they are read by the MS-SQL code path:
    % MS-SQL type names (int, nvarchar, datetime2, bit, ...), MS-SQL max_length in bytes (nvarchar(n) = 2n, unlimited = -1),
    % table-valued functions return their output columns, scalar functions one row without a column.
    % Names are compared case-insensitively, since unquoted PostgreSQL names are stored in lower case.
    % Unconstrained numeric is reported as float.
    pgsql_GetObjectInfo = @"
WITH names AS (SELECT lower(x) AS name FROM unnest(ARRAY[%s]::text[]) AS x),
cols(objname, objtype, colname, typid, typmod, isident, nullable, ord) AS (
  SELECT c.relname, CASE WHEN c.relkind IN ('v', 'm') THEN 'VIEW' ELSE 'USER_TABLE' END, a.attname, a.atttypid, a.atttypmod,
    CASE WHEN a.attidentity <> '' OR pg_get_serial_sequence(c.oid::regclass::text, a.attname) IS NOT NULL THEN 1 ELSE 0 END,
    CASE WHEN a.attnotnull THEN 0 ELSE 1 END, CAST(a.attnum AS integer)
  FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace
  JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
  WHERE c.relkind IN ('r', 'p', 'v', 'm') AND n.nspname = ANY (current_schemas(false)) AND lower(c.relname) IN (SELECT name FROM names)
  UNION ALL
  SELECT p.proname, 'SQL_SCALAR_FUNCTION', NULL, NULL, -1, 0, 1, 0
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE p.prokind = 'f' AND NOT p.proretset AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
  UNION ALL
  SELECT p.proname, 'SQL_TABLE_VALUED_FUNCTION', o.name, o.typ, -1, 0, 1, CAST(o.ord AS integer)
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace,
    unnest(p.proallargtypes, p.proargnames, p.proargmodes) WITH ORDINALITY AS o(typ, name, mode, ord)
  WHERE p.prokind = 'f' AND p.proretset AND o.mode IN ('o', 't', 'b') AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
  UNION ALL
  SELECT p.proname, 'SQL_TABLE_VALUED_FUNCTION', a.attname, a.atttypid, a.atttypmod, 0, 1, CAST(a.attnum AS integer)
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  JOIN pg_type rt ON rt.oid = p.prorettype
  JOIN pg_attribute a ON a.attrelid = rt.typrelid AND a.attnum > 0 AND NOT a.attisdropped
  WHERE p.prokind = 'f' AND p.proretset AND p.proallargtypes IS NULL AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
  UNION ALL
  SELECT p.proname, 'SQL_TABLE_VALUED_FUNCTION', p.proname, p.prorettype, -1, 0, 1, 1
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  JOIN pg_type rt ON rt.oid = p.prorettype
  WHERE p.prokind = 'f' AND p.proretset AND p.proallargtypes IS NULL AND rt.typrelid = 0 AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
)
SELECT cols.objname, cols.objtype, coalesce(cols.colname, ''),
  CASE
    WHEN t.oid IS NULL THEN ''
    WHEN t.typname = 'int4' THEN 'int'
    WHEN t.typname = 'int2' THEN 'smallint'
    WHEN t.typname = 'int8' THEN 'bigint'
    WHEN t.typname = 'bool' THEN 'bit'
    WHEN t.typname IN ('varchar', 'text', 'name', 'json', 'jsonb') THEN 'nvarchar'
    WHEN t.typname = 'bpchar' THEN 'nchar'
    WHEN t.typname = 'numeric' AND cols.typmod < 0 THEN 'float'
    WHEN t.typname = 'float4' THEN 'real'
    WHEN t.typname = 'float8' THEN 'float'
    WHEN t.typname = 'timestamp' THEN 'datetime2'
    WHEN t.typname = 'timestamptz' THEN 'datetimeoffset'
    WHEN t.typname IN ('time', 'timetz') THEN 'time'
    WHEN t.typname = 'bytea' THEN 'varbinary'
    WHEN t.typname = 'uuid' THEN 'uniqueidentifier'
    ELSE t.typname
  END,
  cols.isident,
  CAST(CASE
    WHEN t.typname = 'numeric' AND cols.typmod >= 0 THEN ((cols.typmod - 4) >> 16) & 65535
    WHEN t.typname = 'numeric' THEN 53
    WHEN t.typname = 'int2' THEN 5
    WHEN t.typname = 'int4' THEN 10
    WHEN t.typname = 'int8' THEN 19
    WHEN t.typname = 'float4' THEN 24
    WHEN t.typname = 'float8' THEN 53
    WHEN t.typname = 'bool' THEN 1
    ELSE 0
  END AS integer),
  CAST(CASE WHEN t.typname = 'numeric' AND cols.typmod >= 0 THEN (cols.typmod - 4) & 65535 ELSE 0 END AS integer),
  CAST(CASE
    WHEN t.typname IN ('varchar', 'bpchar') AND cols.typmod > 4 THEN (cols.typmod - 4) * 2
    WHEN t.typlen > 0 THEN t.typlen
    WHEN t.oid IS NULL THEN 0
    ELSE -1
  END AS integer),
  cols.nullable, cols.ord, 0
FROM cols
LEFT JOIN pg_type t0 ON t0.oid = cols.typid
LEFT JOIN pg_type t ON t.oid = CASE WHEN t0.typtype = 'd' THEN t0.typbasetype ELSE t0.oid END".
    % Input parameters of functions; for scalar functions also the return value as position 0 without a name, like MS-SQL
    pgsql_GetFunctionInfo = @"
WITH names AS (SELECT lower(x) AS name FROM unnest(ARRAY[%s]::text[]) AS x),
cols(objname, objtype, colname, typid, typmod, isident, nullable, ord) AS (
  SELECT p.proname, 'sql_table_valued_function', coalesce(nullif(o.name, ''), '$' || o.ord), o.typ, -1, 0, 1, CAST(o.ord AS integer)
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace,
    unnest(coalesce(p.proallargtypes, CAST(p.proargtypes AS oid[])), p.proargnames, p.proargmodes) WITH ORDINALITY AS o(typ, name, mode, ord)
  WHERE p.prokind = 'f' AND coalesce(o.mode, 'i') IN ('i', 'b', 'v') AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
  UNION ALL
  SELECT p.proname, 'sql_table_valued_function', '', p.prorettype, -1, 0, 1, 0
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE p.prokind = 'f' AND NOT p.proretset AND n.nspname = ANY (current_schemas(false)) AND lower(p.proname) IN (SELECT name FROM names)
)
SELECT cols.objname, cols.objtype, coalesce(cols.colname, ''),
  CASE
    WHEN t.oid IS NULL THEN ''
    WHEN t.typname = 'int4' THEN 'int'
    WHEN t.typname = 'int2' THEN 'smallint'
    WHEN t.typname = 'int8' THEN 'bigint'
    WHEN t.typname = 'bool' THEN 'bit'
    WHEN t.typname IN ('varchar', 'text', 'name', 'json', 'jsonb') THEN 'nvarchar'
    WHEN t.typname = 'bpchar' THEN 'nchar'
    WHEN t.typname = 'numeric' AND cols.typmod < 0 THEN 'float'
    WHEN t.typname = 'float4' THEN 'real'
    WHEN t.typname = 'float8' THEN 'float'
    WHEN t.typname = 'timestamp' THEN 'datetime2'
    WHEN t.typname = 'timestamptz' THEN 'datetimeoffset'
    WHEN t.typname IN ('time', 'timetz') THEN 'time'
    WHEN t.typname = 'bytea' THEN 'varbinary'
    WHEN t.typname = 'uuid' THEN 'uniqueidentifier'
    ELSE t.typname
  END,
  cols.isident,
  CAST(CASE
    WHEN t.typname = 'numeric' AND cols.typmod >= 0 THEN ((cols.typmod - 4) >> 16) & 65535
    WHEN t.typname = 'numeric' THEN 53
    WHEN t.typname = 'int2' THEN 5
    WHEN t.typname = 'int4' THEN 10
    WHEN t.typname = 'int8' THEN 19
    WHEN t.typname = 'float4' THEN 24
    WHEN t.typname = 'float8' THEN 53
    WHEN t.typname = 'bool' THEN 1
    ELSE 0
  END AS integer),
  CAST(CASE WHEN t.typname = 'numeric' AND cols.typmod >= 0 THEN (cols.typmod - 4) & 65535 ELSE 0 END AS integer),
  CAST(CASE
    WHEN t.typname IN ('varchar', 'bpchar') AND cols.typmod > 4 THEN (cols.typmod - 4) * 2
    WHEN t.typlen > 0 THEN t.typlen
    WHEN t.oid IS NULL THEN 0
    ELSE -1
  END AS integer),
  cols.nullable, cols.ord, 0
FROM cols
LEFT JOIN pg_type t0 ON t0.oid = cols.typid
LEFT JOIN pg_type t ON t.oid = CASE WHEN t0.typtype = 'd' THEN t0.typbasetype ELSE t0.oid END".

domains
    sqlFuncNameTypeMap = mapM{string FName, sqlObjectType FType}.

clauses
    getSQLObjectInfo(ODBCConnection, Tables) = SQLObjectInfo :-
        SQLObjectInfo = mapM_redBlack::new(),
        SQLFuncNameTypeMap = mapM_redBlack::new(),
        if Tables >< [] then
            ServerType = getServerType(ODBCConnection),
            ServerVer = getServerVer(ODBCConnection),
            AllQuery =
                if ServerType = ms_sql then
                    constructQuery(mssql_GetObjectInfo, Tables)
                elseif ServerType = postgreSql then
                    constructQuery(pgsql_GetObjectInfo, Tables)
                elseif ServerVer <= oracleServerVer11 then
                    constructQuery(orasql_GetObjectInfo11, Tables, 2)
                else
                    constructQuery(orasql_GetObjectInfo, Tables, 2)
                end if,
            ObjectStmt = ODBCConnection:execDirect(AllQuery),
            % Will free Stmt
            retrieveObjectsWithCols(ODBCConnection, SQLObjectInfo, ObjectStmt, ServerType, SQLFuncNameTypeMap, false),
            %
            FunctionNames =
                [ FunctionName ||
                    tuple(Functionname, tuple(F, _, _, _)) in SQLObjectInfo,
                    F in [function, scalar_function],
                    SQLFuncNameTypeMap:set(FunctionName, F),
                    if F = scalar_function then
                        SQLObjectInfo:removeKey(string::toLowerCase(FunctionName))
                    end if
                ],
            if FunctionNames >< [] then
                FunctionNamesNorm =
                    [ FNNorm ||
                        FN in FunctionNames,
                        FNNorm = if ServerType = oracle then string::toUpperCase(FN) else FN end if
                    ],
                FunctionQuery = constructQuery(getSQLByServerType(ServerType, mssql_GetFunctionInfo, orasql_GetFunctionInfo, pgsql_GetFunctionInfo), FunctionNamesNorm),
                FunctionStmt = ODBCConnection:execDirect(FunctionQuery),
                % Will free Stmt
                retrieveObjectsWithCols(ODBCConnection, SQLObjectInfo, FunctionStmt, ServerType, SQLFuncNameTypeMap, true)
            end if
        end if.

class predicates
    retrieveObjectsWithCols : (odbcConnection, sqlObjectInfoMap, odbcStatement, sqlServerType, sqlFuncNameTypeMap, boolean IsInput).
clauses
    retrieveObjectsWithCols(ODBCConnection, SQLObjectInfo, Stmt, ServerType, SQLFuncNameTypeMap, IsInput) :-
        try
            bindCols(Stmt, ServerType,
                [
                    tuple(1, 256, string),
                    tuple(2, 256, string),
                    tuple(3, 256, string),
                    tuple(4, 256, string),
                    tuple(5, 0, integer),
                    tuple(6, 0, integer),
                    tuple(7, 0, integer),
                    tuple(8, 0, integer),
                    tuple(9, 0, integer),
                    tuple(10, 0, integer),
                    tuple(11, 0, integer)
                ]),
            ScalarFunctions = setM_redBlack::new(),
            foreach Stmt:fetch_nd() do
                TableName = Stmt:getColumnValue_string(1),
                SQLTableType = getColValueAsString(Stmt, 2, ServerType),
                ColNameTemp = getColValueAsString(Stmt, 3, ServerType),
                TypeTemp = getColValueAsString(Stmt, 4, ServerType),
                ObjectType = getObjectType(ColNameTemp, TypeTemp, SQLTableType),
                IsScalarFunction =
                    if ServerType <> oracle then
                        if string::toLowerCase(SQLTableType) = "sql_scalar_function" then
                            true
                        else
                            false
                        end if
                    elseif ObjectType = scalar_function then
                        true
                    else
                        false
                    end if,
                if IsScalarFunction = true and IsInput = false then
                    ScalarFunctions:insert(TableName),
                    LoweredTableName = string::toLowerCase(TableName),
                    NewCol = tuple("", "", false, false, 0, false, -1),
                    if tuple(_, _, _, OldCols) = SQLObjectInfo:tryGet(LoweredTableName) then
                        SQLObjectInfo:set(LoweredTableName, tuple(scalar_function, false, TableName, [NewCol | OldCols]))
                    else
                        SQLObjectInfo:set(LoweredTableName, tuple(scalar_function, false, TableName, [NewCol]))
                    end if
                else
                    TableType =
                        if IsInput = true then
                            SQLFuncNameTypeMap:get(string::toLowerCase(TableName))
                        elseif ServerType <> oracle then
                            getTableType(string::toLowerCase(SQLTableType))
                        else
                            ObjectType
                        end if,
                    ColName = if TableType = scalar_function and ColNameTemp = "" then "Output" else ColNameTemp end if,
                    if ServerType <> oracle then
                        % MS-SQL and PostgreSQL
                        IsSystemVersioned = if Stmt:getColumnValue_integer(11) = 1 then true else false end if,
                        IsIdentity = if 1 = Stmt:getColumnValue_integer(5) then true else false end if,
                        Precision = Stmt:getColumnValue_integer(6),
                        Scale = Stmt:getColumnValue_integer(7),
                        Type = if TypeTemp = "numeric" and Precision <= 10 and Scale = 0 then "int" else TypeTemp end if,
                        Length =
                            if Type = "ntext" then
                                -1
                            elseif Type in ["nvarchar", "nchar"] then
                                Stmt:getColumnValue_integer(8) div 2
                            else
                                Stmt:getColumnValue_integer(8)
                            end if,
                        Nullable = if Stmt:getColumnValue_integer(9) = 1 then true else false end if,
                        ColOrder = Stmt:getColumnValue_integer(10)
                    else
                        IsSystemVersioned = if math::floor(Stmt:getColumnValue_real(11)) = 1 then true else false end if,
                        if TypeTemp = "NUMBER" then
                            if Stmt:isNull(6) and Stmt:isNull(7) then
                                Type = "NUMBER"
                            else
                                Precision = Stmt:getColumnValue_real(6),
                                Scale = Stmt:getColumnValue_real(7),
                                if Precision < 11 and Scale = 0 then
                                    Type = "NUMBER"
                                elseif Precision > 10 and Scale = 0 then
                                    Type = string::format("NUMBER(%d, 0)", math::round(Precision))
                                elseif Precision = 5 then
                                    Type = "BIT"
                                else
                                    Type = string::format("NUMBER(%d, %d)", math::round(Precision), math::round(Scale))
                                end if
                            end if
                        else
                            Type = TypeTemp
                        end if,
                        % revisit: Type = TypeTemp,
                        IsIdentity = if getColValueAsString(Stmt, 5, oracle) = "NO" then false else true end if,
                        LengthValue = Stmt:getColumnValue(8),
                        Length = if LengthValue = real(Len) then math::floor(Len) else 0 end if,
                        Nullable = if getColValueAsString(Stmt, 9, oracle) = "N" then false else true end if,
                        ColOrder = math::floor(Stmt:getColumnValue_real(10))
                    end if,
                    LoweredTableName = string::toLowerCase(TableName),
                    IsInputNorm = if TableType = scalar_function and ColOrder = 0 then false else IsInput end if,
                    NewCol = tuple(ColName, Type, IsIdentity, IsInputNorm, Length, Nullable, ColOrder),
                    if ServerType = oracle and SQLTableType = "FUNCTION" and IsInputNorm = false then
                        if getTypeCode(ODBCConnection, ColName) = "COLLECTION" then
                            if ElemTypeName = getTypeName(ODBCConnection, ColName) and getTypeCode(ODBCConnection, ElemTypeName) = "OBJECT" then
                                NewColList = getOutputParameters(ODBCConnection, ElemTypeName)
                            else
                                TypeName = if TN = getTypeName(ODBCConnection, ColNameTemp) then TN else "VARCHAR2" end if,
                                NewCollist = [tuple("COLUMN_VALUE", TypeName, IsIdentity, IsInputNorm, Length, Nullable, ColOrder)]
                            end if
                        else
                            NewCollist = [NewCol]
                        end if
                    else
                        NewColList = [NewCol]
                    end if,
                    if tuple(_, _, _, OldCols) = SQLObjectInfo:tryGet(LoweredTableName) then
                        SQLObjectInfo:set(LoweredTableName, tuple(TableType, IsSystemVersioned, TableName, list::append(NewColList, OldCols)))
                    else
                        SQLObjectInfo:set(LoweredTableName, tuple(TableType, IsSystemVersioned, TableName, NewColList))
                    end if
                end if
            end foreach,
            if ServerType <> ms_sql then
                foreach Key in SQLObjectInfo:keyList do
                    tuple(T, IsSystemVersioned, TN, List) = SQLObjectInfo:get(Key),
                    ListTemp = list::removeDuplicates(List),
                    ListNorm =
                        [ Elem ||
                            Elem in ListTemp,
                            Elem = tuple(ColName, _, _, _, _, _, _),
                            ColName <> ""
                        ],
                    SQLObjectInfo:set(Key, tuple(T, IsSystemVersioned, TN, ListNorm))
                end foreach
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Oracle helpers for output function parameters
%=====================================================================================================
class predicates
    getTypeCode : (odbcConnection ODBCConnection, string ColName) -> string TypeCode determ.
clauses
    getTypeCode(ODBCConnection, ColName) = TypeCode :-
        SQL = @"select TYPECODE from user_types where type_name = ?",
        Stmt = ODBCConnection:execDirect(SQL, [string(ColName)]),
        Stmt:bindCol_string(1, 1024),
        try
            Stmt:fetch(),
            TypeCode = Stmt:getColumnValue_string(1)
        finally
            Stmt:free()
        end try.

class predicates
    getTypeName : (odbcConnection ODBCConnection, string TypeName) -> string TypeNameNew determ.
clauses
    getTypeName(ODBCConnection, TypeName) = TypeNameNew :-
        SQL = @"SELECT elem_type_name from all_coll_types where type_name = ?",
        Stmt = ODBCConnection:execDirect(SQL, [string(TypeName)]),
        Stmt:bindCol_string(1, 1024),
        try
            Stmt:fetch(),
            TypeNameNew = Stmt:getColumnValue_string(1)
        finally
            Stmt:free()
        end try.

class predicates
    getOutputParameters : (odbcConnection ODBCConnection, string TypeName)
        -> tuple{string ColName, string Type, boolean IsIdentity, boolean IsInput, integer Length, boolean Nullable, integer ColOrder}*.
clauses
    getOutputParameters(ODBCConnection, TypeName) = OutputParameters :-
        SQL = @"select length, attr_no, type_name, attr_name, attr_type_name from user_type_attrs where type_name = ?",
        Stmt = ODBCConnection:execDirect(SQL, [string(TypeName)]),
        bindCols(Stmt, oracle, [tuple(4, 1024, string), tuple(5, 1024, string)]),
        try
            OutputParameters =
                [ tuple(ColName, Type, false, false, Length, true, ColOrder) ||
                    Stmt:fetch_nd(),
                    Length = if Stmt:isNull(1) then 4 else math::floor(Stmt:getColumnValue_real(1)) end if,
                    ColOrder = math::floor(Stmt:getColumnValue_real(2)),
                    ColName = Stmt:getColumnValue_string(4),
                    Type = Stmt:getColumnValue_string(5)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% get Primary Keys
%=====================================================================================================
constants
    mssql_PrimaryKeys = @"
select tab.[name] ,col.[name]
from
  sys.tables tab
  inner join sys.indexes pk on tab.object_id = pk.object_id
  inner join sys.columns col on pk.object_id = col.object_id
  inner join sys.index_columns ic on ic.object_id = col.object_id and ic.column_id = col.column_id
where
        tab.[name] in (%s)
        and pk.is_primary_key = 1
        and ic.object_id = tab.object_id
        and ic.index_id = pk.index_id
order by pk.[name],tab.[name]".
    orasql_PrimaryKeys =
        @"SELECT cols.table_name, cols.column_name FROM user_constraints cons, all_cons_columns cols WHERE cols.table_name in (%s) AND cons.constraint_type = 'P' AND cons.constraint_name = cols.constraint_name AND cons.owner = cols.owner ORDER BY cols.table_name".
    pgsql_PrimaryKeys = @"
SELECT c.relname, a.attname
FROM pg_index i
JOIN pg_class c ON c.oid = i.indrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum = ANY (i.indkey)
WHERE i.indisprimary AND n.nspname = ANY (current_schemas(false)) AND lower(c.relname) IN (SELECT lower(x) FROM unnest(ARRAY[%s]::text[]) AS x)
ORDER BY c.relname".

clauses
    getPrimaryKeys(ODBCConnection, Tables) = PrimaryKeys :-
        PrimaryKeys = mapM_redBlack{string, string*}::new(),
        if Tables >< [] then
            ServerType = getServerType(ODBCConnection),
            Query = constructQuery(getSQLByServerType(ServerType, mssql_PrimaryKeys, orasql_PrimaryKeys, pgsql_PrimaryKeys), Tables),
            try
                Stmt = ODBCConnection:execDirect(Query),
                bindCols(Stmt, ServerType, [tuple(1, 256, string), tuple(2, 256, string)]),
                try
                    foreach Stmt:fetch_nd() do
                        TableName = getColValueAsString(Stmt, 1, ServerType),
                        ColName = getColValueAsString(Stmt, 2, ServerType),
                        if Old = PrimaryKeys:tryGet(TableName) then
                            PrimaryKeys:set(TableName, [ColName | Old])
                        else
                            PrimaryKeys:set(TableName, [ColName])
                        end if
                    end foreach
                finally
                    Stmt:free()
                end try
            catch _ do
                succeed
            end try
        end if.

%=====================================================================================================
% get Foreign Keys
%=====================================================================================================
constants
    mssql_getForeignKeyRelations = @"
select DISTINCT
    column_usage.TABLE_NAME , column_usage.COLUMN_NAME , tab1.TABLE_NAME
FROM
    INFORMATION_SCHEMA.TABLE_CONSTRAINTS as table_constraints,
    INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE as column_usage,
    INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS as referential_constraints,
    INFORMATION_SCHEMA.TABLE_CONSTRAINTS as tab1
WHERE
    table_constraints.constraint_type = 'FOREIGN KEY' AND
    column_usage.CONSTRAINT_NAME=table_constraints.CONSTRAINT_NAME AND
    table_constraints.CONSTRAINT_NAME=referential_constraints.CONSTRAINT_NAME AND
    referential_constraints.[UNIQUE_CONSTRAINT_NAME]=tab1.CONSTRAINT_NAME AND
    column_usage.TABLE_NAME IN (%s)".
    orasql_getForeignKeyRelations = @"
SELECT UC.TABLE_NAME, UCC.COLUMN_NAME, UCC.TABLE_NAME
FROM USER_CONSTRAINTS UC, USER_CONS_COLUMNS UCC
WHERE UC.R_CONSTRAINT_NAME = UCC.CONSTRAINT_NAME AND uc.constraint_type = 'R' AND UC.TABLE_NAME IN (%s)".
    pgsql_getForeignKeyRelations = @"
SELECT DISTINCT c.relname, a.attname, rc.relname
FROM pg_constraint k
JOIN pg_class c ON c.oid = k.conrelid
JOIN pg_class rc ON rc.oid = k.confrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
JOIN pg_attribute a ON a.attrelid = k.conrelid AND a.attnum = ANY (k.conkey)
WHERE k.contype = 'f' AND n.nspname = ANY (current_schemas(false)) AND lower(c.relname) IN (SELECT lower(x) FROM unnest(ARRAY[%s]::text[]) AS x)".

clauses
    getForeignKeys(_ODBCConnection, []) = [] :-
        !.
    getForeignKeys(ODBCConnection, TableList) = ForeignKeyMap :-
        ServerType = getServerType(ODBCConnection),
        Query = constructQuery(getSQLByServerType(ServerType, mssql_getForeignKeyRelations, orasql_getForeignKeyRelations, pgsql_getForeignKeyRelations), TableList),
        Stmt = ODBCConnection:execDirect(Query),
        try
            bindCols(Stmt, ServerType, [tuple(1, 1024, string), tuple(2, 1024, string), tuple(3, 1024, string)]),
            ForeignKeyMap =
                [ tuple(FromTable, FromCol, ToTable) ||
                    Stmt:fetch_nd(),
                    FromTable = getColValueAsString(Stmt, 1, ServerType),
                    FromCol = getColValueAsString(Stmt, 2, ServerType),
                    ToTable = getColValueAsString(Stmt, 3, ServerType)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Helpers
%=====================================================================================================
class predicates
    getColValueAsString : (odbcStatement, odbc_native::fieldIndex ColNum, sqlServerType ServerType) -> string Result.
clauses
    getColValueAsString(Stmt, ColNum, oracle) = Result :-
        O = Stmt:getColumnValue(ColNum),
        Result =
            if string(Value) = O then
                Value
            elseif string8(STRING8Value) = O then
                string8::fromUtf8(STRING8Value)
            elseif core::none = O then
                ""
            else
                exception::raise_error("InternalError in getColValueAsString")
            end if.
    getColValueAsString(Stmt, ColNum, ms_sql) = getColValueAsString(Stmt, ColNum, oracle).
    getColValueAsString(Stmt, ColNum, postgreSql) = getColValueAsString(Stmt, ColNum, oracle).

class predicates
    constructQuery : (string SQLQuery, string* TableList, integer NumberOfParams = 1) -> string Query.
clauses
    constructQuery(SQLQuery, TableList, N) = Query :-
        TableStrList = string::concatWithDelimiter([ string::format("'%'", T) || T in TableList ], ","),
        Query = constructQueryHelper(SQLQuery, N, TableStrList).

class predicates
    constructQueryHelper : (string SQLQuery, integer N, string Param) -> string Result.
clauses
    constructQueryHelper(SQLQuery, 1, Param) = string::format(SQLQuery, Param) :-
        !.
    constructQueryHelper(SQLQuery, 2, Param) = string::format(SQLQuery, Param, Param) :-
        !.
    constructQueryHelper(_, _, _) = _ :-
        exception::raise_error("InternalError in constructQuery").

class predicates
    getSQLByServerType : (sqlServerType, string MSSQL, string OracleSQL, string PostgreSQL) -> string SQL.
clauses
    getSQLByServerType(ms_sql, MSSQL, _OracleSQL, _PostgreSQL) = MSSQL.
    getSQLByServerType(oracle, _MSSQL, OracleSQL, _PostgreSQL) = OracleSQL.
    getSQLByServerType(postgreSql, _MSSQL, _OracleSQL, PostgreSQL) = PostgreSQL.

class predicates
    bindCols : (odbcStatement, sqlServerType, tuple{odbc_native::fieldIndex ColNum, integer Len, columnDataType}*).
clauses
    bindCols(Stmt, oracle, L) :-
        tuple(ColNum, Len, DataType) in L,
        if DataType = integer then
            Stmt:bindCol_integer(ColNum)
        elseif DataType = string then
            Stmt:bindCol_string(ColNum, Len)
        end if,
        !.
    bindCols(_, _, _).

class predicates
    getTableType : (string SQLType) -> sqlObjectType.
clauses
    getTableType(SQLType) =
        if SQLType in ["user_table", "table"] then
            table
        elseif SQLType = "view" then
            view
        elseif SQLType = "sql_table_valued_function" or SQLType = "clr_table_valued_function" or SQLType = "sql_inline_table_valued_function" then
            function
        elseif SQLType = "function" then
            function
        elseif SQLType = "sql_scalar_function" then
            scalar_function
        else
            serviceException::userErrorf("Undefined type: %s", SQLType)
        end if.

class predicates
    getObjectType : (string SQLTableType, string DataType, string SQLTable) -> sqlObjectType SQLObjectType.
clauses
    getObjectType(SQLTableType, DataType, SQLTable) = SQLObjectType :-
        SQLObjectType =
            if SQLTableType = "USER_TABLE" then
                table
            elseif SQLTableType = "VIEW" then
                view
            elseif SQLTableType <> "" and DataType = "TABLE" then
                function
            elseif SQLTableType = "" and DataType <> "" then
                scalar_function
            else
                getTableType(string::toLowerCase(SQLTable))
            end if.

clauses
    isSystemVersionedTable(ODBCConnection, Table) = Result :-
        SqlObjectInfoMap = dbMetaInfo::getSQLObjectInfo(ODBCConnection, [Table]),
        Result = if tuple(_, IsSystemVersioned, _, _) = SqlObjectInfoMap:tryGet(string::toLowerCase(Table)) then IsSystemVersioned else false end if.

clauses
    tryGetHistoryTable(ODBCConnection, Table) = HistoryTable :-
        ServerType = getServerType(ODBCConnection),
        if ServerType <> ms_sql then
            % system-versioned (temporal) tables are MS-SQL only
            HistoryTable = ""
        else
            SQL = @"SELECT OBJECT_NAME(history_table_id) AS 'History Table Name' FROM sys.tables WHERE name = ?",
            Stmt = ODBCConnection:execDirect(SQL, [string(Table)]),
            try
                Stmt:fetch(),
                not(Stmt:isNull(1)),
                HistoryTable = Stmt:getColumnValue_string(1)
            finally
                Stmt:free()
            end try
        end if.

clauses
    isHistoryTable(ODBCConnection, Table) :-
        SQL = @"SELECT temporal_type FROM sys.tables WHERE name = ?",
        Stmt = ODBCConnection:execDirect(SQL, [string(Table)]),
        try
            Stmt:fetch(),
            TemporalType = Stmt:getColumnValue_integer(1),
            TemporalType = 1
        finally
            Stmt:free()
        end try.

clauses
    getNormalizedTableList(ODBCConnection, TableList) = TableList :-
        getServerType(ODBCConnection) <> ms_sql, % history tables are MS-SQL only
        !.
    getNormalizedTableList(ODBCConnection, TableList) = NormalizedTableList :-
        SQL = @"SELECT name from sys.tables WHERE history_table_id = (SELECT object_id FROM sys.tables where name=?) and
            1 = (SELECT OBJECTPROPERTY(OBJECT_ID(?), 'TableTemporalType'))",
        NormalizedTableList =
            [ NormalizedTable ||
                Table in TableList,
                % Get System-versioned table name from history table name (_jnl)
                if isHistoryTable(ODBCConnection, Table) then
                    Stmt = ODBCConnection:execDirect(SQL, [string(Table), string(Table)]),
                    try
                        NormalizedTable = if Stmt:fetch() then Stmt:getColumnValue_string(1) else Table end if
                    finally
                        Stmt:free()
                    end try
                else
                    NormalizedTable = Table
                end if
            ].

% only for Oracle
constants
    orasql_GetScalarFunctionType = @"select data_type from user_arguments where object_name = '%s' and position=0".

clauses
    tryGetFuncType(ODBCConnection, Name) = FuncRetType :-
        not(exprRepository::isFunctionDefined(string::toLowerCase(Name))),
        Stmt = ODBCConnection:execDirect(orasql_GetScalarFunctionType),
        bindCols(Stmt, oracle, [tuple(1, 256, string)]),
        try
            List =
                [ Type ||
                    Stmt:fetch_nd(),
                    Type = Stmt:getColumnValue_string(1)
                ],
            if List = [] then
                fail
            else
                List == [FuncRetType]
            end if
        finally
            Stmt:free()
        end try.

end implement dbMetaInfo
