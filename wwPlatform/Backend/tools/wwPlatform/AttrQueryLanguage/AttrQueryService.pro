% Copyright PDC

namespace wwPlatform

implement attrQueryService
    open core, json, methodContext, wwPlatform, pfc\log\, appPermissions, dataPermissions, dbUtils, dbMetaInfo, aqlTools

class facts
    dbLayer : callODBC := callODBC::new().
    generateParameterizedSQL : parametrize := doNotParametrize. % sat default to doNotParametrize instead of erroneous. CKH
    cs : criticalSection := criticalSection::new() [immediate].
    % Allow multiple callbacks for ww tables
    %appSpecificUpdateInternal : dataUpdateHandler* := [wsManager::onUpdate].

%=====================================================================================================
% Object initialization
%=====================================================================================================
clauses
    init(Service, GenerateParameterizedSQL) :-
        generateParameterizedSQL := if GenerateParameterizedSQL = true then doParametrize else doNotParametrize end if,
        Service:setProc_name("attrQuery_GetValueSet", attrQuery_GetValueSet),
        Service:setProc_name("attrQuery_GetEditValueSet2", attrQuery_GetEditValueSet2),
        Service:setProc_name("attrQuery_ValidateExpression", attrQuery_ValidateExpression),
        Service:setProc_name("attrQuery_GetExpressionFromSyntaxTree", attrQuery_GetExpressionFromSyntaxTree),
        Service:setProc_name("attrQuery_GetValueSetForExport", attrQuery_GetValueSetForExport),
        Service:setProc_name("attrQuery_GetEntityModel", attrQuery_GetEntityModel),
        Service:setProc_name("attrQuery_GetEntityModels", attrQuery_GetEntityModels),
        Service:setProc_name("attrQuery_GetEntityList", attrQuery_GetEntityList),
        Service:setProc_name("attrQuery_GetSQLTableViewFuncList", attrQuery_GetSQLTableViewFuncList),
        Service:setProc_name("attrQuery_GetColsInTable", attrQuery_GetColsInTable),
        Service:setProc_name("attrQuery_GetEntity", attrQuery_GetEntity),
        Service:setProc_name("attrQuery_GetDefaultsForNewEntity", attrQuery_GetDefaultsForNewEntity),
        Service:setProc_name("attrQuery_CreateNewEntity", attrQuery_CreateNewEntity),
        Service:setProc_name("attrQuery_UpdateEntity", attrQuery_UpdateEntity),
        Service:setProc_name("attrQuery_AddMultiTables", attrQuery_AddMultiTables),
        Service:setProc_name("attrQuery_DeleteEntity", attrQuery_DeleteEntity),
        Service:setProc_name("attrQuery_DeleteMultipleEntities", attrQuery_DeleteMultipleEntities),
        Service:setProc_name("attrQuery_ValidateModel", attrQuery_ValidateModel),
        Service:setProc_name("attrQuery_ValidateAllModels", attrQuery_ValidateAllModels),
        Service:setProc_name("attrQuery_AnalyzeModel", attrQuery_AnalyzeModel),
        %
        Service:setProc_name("attrQuery_Insert", attrQuery_Insert),
        Service:setProc_name("attrQuery_Delete", attrQuery_Delete),
        Service:setProc_name("attrQuery_DeleteMultiple", attrQuery_DeleteMultiple),
        Service:setProc_name("attrQuery_Update", attrQuery_Update),
        Service:setProc_name("attrQuery_UpdateMultiple", attrQuery_UpdateMultiple),
        Service:setProc_name("attrQuery_Transaction", attrQuery_Transaction),
        %
        Service:setProc_name("attrQuery_ActionButton", attrQuery_ActionButton),
        %
        Service:setProc_name("attrQuery_GetEntityModelDiagram", attrQuery_GetEntityModelDiagram),
        Service:setProc_name("attrQuery_CreateEntityModelDiagram", attrQuery_CreateEntityModelDiagram),
        Service:setProc_name("attrQuery_UpdateEntityModelDiagram", attrQuery_UpdateEntityModelDiagram),
        Service:setProc_name("attrQuery_DeleteEntityModelDiagram", attrQuery_DeleteEntityModelDiagram),
        Service:setProc_name("attrQuery_GetEntityModelDiagramNames", attrQuery_GetEntityModelDiagramNames),
        Service:setProc_name("attrQuery_GetPaths", attrQuery_GetPaths),
        Service:setProc_name("attrQuery_SaveNotAllowedPaths", attrQuery_SaveNotAllowedPaths),
        Service:setProc_name("attrQuery_SaveCorrectPaths", attrQuery_SaveCorrectPaths),
        Service:setProc_name("attrQuery_Cancel", attrQuery_Cancel).

%=====================================================================================================
%METHOD: attrQuery_GetEntityModel(dataSourceID:integer)->{entities:{name,is_enum,attributes:{name,type,refer}*}*,model_stamp}
%=====================================================================================================
class predicates
    attrQuery_GetEntityModel : wwMethod.
clauses
    attrQuery_GetEntityModel(Context, ArgMap) = o(SimpleJSONModel) :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModelNoValidation(OdbcConnection, DataSourceID),
        SimpleJSONModel = EntityModel:getEntityModelForFrontend().

%=====================================================================================================
%METHOD: attrQuery_GetEntityModels()->[{entities:{name,is_enum,attributes:{name,type,refer}*}*,model_stamp}]
%=====================================================================================================
class predicates
    attrQuery_GetEntityModels : wwMethod.
clauses
    attrQuery_GetEntityModels(Context, _ArgMap) = a(Result) :-
        OdbcConnection = Context:odbcConnection,
        DataSources = dataSources::getAll(ODBCConnection),
        Result =
            [ o(JO) ||
                tuple(DataSourceID, Name, _, _, _, _, _, _) in DataSources,
                EntityModel = dataSources::getEntityModelNoValidation(OdbcConnection, DataSourceID),
                JSONEntityModel = EntityModel:getEntityModelForFrontend(),
                JO = jsonObject::new(),
                JO:set_real("dataSourceID", DataSourceID),
                JO:set_string("name", Name),
                JO:set_object("entitymodel", JSONEntityModel)
            ].

%=====================================================================================================
%METHOD: attrQuery_GetEntityList(dataSourceID:integer) :
% { Name:string, Description:string, Label:string, SQLTable:string, NoOfValues:integer, "EntityType":integer}[]
%=====================================================================================================
class predicates
    attrQuery_GetEntityList : wwMethod.
clauses
    attrQuery_GetEntityList(Context, ArgMap) = a(JSONList) :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        try
            DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
            % DataSourceConnection is disconnected inside of getEntityList
            EntityList = EntityModel:getEntityList(DataSourceConnection),
            JSONList =
                [ o(JSONObject) ||
                    tuple(Name, Description, Label, SQLTable, N, EntityType) in EntityList,
                    JSONObject = jsonObject::new(),
                    JSONObject:set_string("Name", Name),
                    JSONObject:set_string("Description", Description),
                    JSONObject:set_string("Label", Label),
                    JSONObject:set_string("SQLTable", SQLTable),
                    JSONObject:set_integer("NoOfValues", N),
                    JSONObject:set_integer("EntityType", EntityType)
                ]
        catch _ do
            serviceException::userError("Data source cannot be opened")
        end try.

%=====================================================================================================
%METHOD: attrQuery_GetSQLTableViewFuncList(dataSourceID:integer) : {SQLTable:string, type:ObjectType}[]
% ObjectType = sqlObjectType (see Domain)
%=====================================================================================================
class predicates
    attrQuery_GetSQLTableViewFuncList : wwMethod.
clauses
    attrQuery_GetSQLTableViewFuncList(Context, ArgMap) = a(JSONList) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            EntityList = getSQLObjectList(DataSourceConnection)
        finally
            DataSourceConnection:disconnect()
        end try,
        JSONList =
            [ o(JSONObject) ||
                tuple(SQLObject, ObjectType) in EntityList,
                JSONObject = jsonObject::new(),
                JSONSQLObjectTYpe =
                    if ObjectType = dbMetaInfo::table then
                        0
                    elseif ObjectType = dbMetaInfo::view then
                        1
                    elseif ObjectType = dbMetaInfo::function then
                        2
                    elseif ObjectType = dbMetaInfo::scalar_function then
                        4
                    else
                        3
                    end if,
                JSONObject:set_string("SQLTable", SQLObject),
                JSONObject:set_integer("type", JSONSQLObjectTYpe)
            ].

%=====================================================================================================
%METHOD: attrQuery_GetColsInTable(SQLTable:String, dataSourceID:integer) : ColName:String[]
%=====================================================================================================
class predicates
    attrQuery_GetColsInTable : wwMethod.
clauses
    attrQuery_GetColsInTable(Context, ArgMap) = a(JSONList) :-
        SQLTable = ArgMap:get_string("SQLTable"),
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            EntityModel = dataSources::getEntityModel(DataSourceConnection, DataSourceID),
            EntityModel:clearLocalDBMetainfoCache(),
            ColList = EntityModel:getColsInSQLObject(DataSourceConnection, SQLTable)
        finally
            DataSourceConnection:disconnect()
        end try,
        JSONList = [ s(Name) || tuple(Name, _, _, _, _, _, _) in ColList ].

%=====================================================================================================
%METHOD: attrQuery_GetEntity(EntityName:String, dataSourceID:integer) : EntityDefType
%=====================================================================================================
class predicates
    attrQuery_GetEntity : wwMethod.
clauses
    attrQuery_GetEntity(Context, ArgMap) = o(JSONObject) :-
        OdbcConnection = Context:odbcConnection,
        EntityName = ArgMap:get_string("EntityName"),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        EntityModel:clearLocalDBMetainfoCache(),
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            JSONObject = EntityModel:getEntityForFrontEndEditing(DataSourceConnection, EntityName)
        finally
            DataSourceConnection:disconnect()
        end try.

%=====================================================================================================
%METHOD: attrQuery_GetDefaultsForNewEntity(SQLTable:String, dataSourceID:integer) : EntityDefType
%=====================================================================================================
class predicates
    attrQuery_GetDefaultsForNewEntity : wwMethod.
clauses
    attrQuery_GetDefaultsForNewEntity(Context, ArgMap) = o(JSONObject) :-
        SQLTable = ArgMap:get_string("SQLTable"),
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        EntityModel:clearLocalDBMetainfoCache(),
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            JSONObject = EntityModel:getDefaultsForNewEntityForEditor(DataSourceConnection, SQLTable)
        finally
            DataSourceConnection:disconnect()
        end try.

%=====================================================================================================
%METHOD: attrQuery_AddMultiTables(TableList:string[], dataSourceID:integer) = ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_AddMultiTables : wwMethod.
clauses
    attrQuery_AddMultiTables(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        EntityModel:clearLocalDBMetainfoCache(),
        JSONTableList = ArgMap:get_array("TableList"),
        SQLTableList = [ SQLTable || s(SQLTable) in JSONTableList ],
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            ValidationResult =
                transactionFunc(ODBCConnection,
                    {  = EntityModel:addMultiTables(OdbcConnection, DataSourceID, DataSourceConnection, SQLTableList, CurrentUser) })
        finally
            DataSourceConnection:disconnect()
        end try.

%=====================================================================================================
%METHOD: attrQuery_ValidateModel(dataSourceID:integer) = ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_ValidateModel : wwMethod.
clauses
    attrQuery_ValidateModel(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        ValidationResult = dataSources::validateDataSource(OdbcConnection, DataSourceID).

%=====================================================================================================
%METHOD: attrQuery_ValidateAllModels() = ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_ValidateAllModels : wwMethod.
clauses
    attrQuery_ValidateAllModels(Context, _ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        ValidationResult = dataSources::validateAllDataSources(OdbcConnection, true, false).

%=====================================================================================================
%METHOD: attrQuery_AnalyzeModel(dataSourceID:integer)
%=====================================================================================================
class predicates
    attrQuery_AnalyzeModel : wwMethod.
clauses
    attrQuery_AnalyzeModel(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        EntityModel:clearAnalysisInformation(),
        dataSources::analyzeDataSources(OdbcConnection, [DataSourceID], CUrrentUser),
        ValidationResult = dataSources::validateDataSource(OdbcConnection, DataSourceID),
        Result = if ValidationResult = "" then n else s(ValidationResult) end if.

%=====================================================================================================
%METHOD: attrQuery_CreateNewEntity(EntityDef:EntityDefType, dataSourceID:integer)
%=====================================================================================================
class predicates
    attrQuery_CreateNewEntity : wwMethod.
clauses
    attrQuery_CreateNewEntity(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        JSONObject = ArgMap:get_object("EntityDef"),
        ValidationResult = transactionFunc(ODBCConnection, {  = EntityModel:createNewEntity(OdbcConnection, DataSourceID, JSONObject, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_UpdateEntity(EntityDef:EntityDefType, dataSourceID:integer)=ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_UpdateEntity : wwMethod.
clauses
    attrQuery_UpdateEntity(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        JSONObject = ArgMap:get_object("EntityDef"),
        ValidationResult = transactionFunc(ODBCConnection, {  = EntityModel:updateEntity(OdbcConnection, DataSourceID, JSONObject, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_DeleteEntity(EntityName:String, dataSourceID:integer)=ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_DeleteEntity : wwMethod.
clauses
    attrQuery_DeleteEntity(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        EntityName = ArgMap:get_string("EntityName"),
        ValidationResult = transactionFunc(ODBCConnection, {  = EntityModel:deleteEntity(OdbcConnection, EntityName, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_DeleteMultipleEntities(EntityList:string[], dataSourceID:integer)=ValidationResult:string
%=====================================================================================================
class predicates
    attrQuery_DeleteMultipleEntities : wwMethod.
clauses
    attrQuery_DeleteMultipleEntities(Context, ArgMap) = s(ValidationResult) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        JSONEntityList = ArgMap:get_array("EntityList"),
        EntityList = [ Entity || s(Entity) in JSONEntityList ],
        ValidationResult = transactionFunc(ODBCConnection, {  = EntityModel:deleteMultipleEntities(OdbcConnection, EntityList, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_GetEntityModelDiagram(dataSourceID:integer, name:string)->{ result: JSONString }
%=====================================================================================================
class predicates
    attrQuery_GetEntityModelDiagram : wwMethod.
clauses
    attrQuery_GetEntityModelDiagram(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        Name = ArgMap:get_string("name"),
        Result = if LayoutJson = dataSources::tryGetEntityModelDiagram(OdbcConnection, DataSourceID, Name) then s(LayoutJson) else n end if.

%=====================================================================================================
%METHOD: attrQuery_GetEntityModelDiagramNames(dataSourceID:integer)->{ string[] }
%=====================================================================================================
class predicates
    attrQuery_GetEntityModelDiagramNames : wwMethod.
clauses
    attrQuery_GetEntityModelDiagramNames(Context, ArgMap) = a(JSONNames) :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        Names = dataSources::getEntityModelDiagramNames(OdbcConnection, DataSourceID),
        JSONNames = [ s(Name) || Name in Names ].

%=====================================================================================================
%METHOD: attrQuery_CreateEntityModelDiagram(dataSourceID:integer, layoutData:string, name:string)
%=====================================================================================================
class predicates
    attrQuery_CreateEntityModelDiagram : wwMethod.
clauses
    attrQuery_CreateEntityModelDiagram(Context, ArgMap) = n :-
        OdbcConnection = Context:odbcConnection,
        % Checked before any argument is read, matching attrQuery_CreateNewEntity/_DeleteEntity. The
        % three diagram write methods checked nothing, so any account could create, update and delete
        % rows in wwEntityModelDiagram - unbounded writes to a platform table by an unprivileged caller,
        % and diagrams appearing in the model editor that no administrator created.
        checkPermission(OdbcConnection, Context:userID, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        LayoutJson = ArgMap:get_string("layoutData"),
        Name = ArgMap:get_string("name"),
        dataSources::createEntityModelDiagram(OdbcConnection, DataSourceID, LayoutJson, Name, Context:userID).

%=====================================================================================================
%METHOD: attrQuery_UpdateEntityModelDiagram(dataSourceID:integer, layoutData:string, name:string)
%=====================================================================================================
class predicates
    attrQuery_UpdateEntityModelDiagram : wwMethod.
clauses
    attrQuery_UpdateEntityModelDiagram(Context, ArgMap) = n :-
        OdbcConnection = Context:odbcConnection,
        checkPermission(OdbcConnection, Context:userID, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        LayoutJson = ArgMap:get_string("layoutData"),
        Name = ArgMap:get_string("name"),
        dataSources::updateEntityModelDiagram(OdbcConnection, DataSourceID, LayoutJson, Name, Context:userID).

%=====================================================================================================
%METHOD: attrQuery_DeleteEntityModelDiagram(dataSourceID:integer, name:string)
%=====================================================================================================
class predicates
    attrQuery_DeleteEntityModelDiagram : wwMethod.
clauses
    attrQuery_DeleteEntityModelDiagram(Context, ArgMap) = n :-
        OdbcConnection = Context:odbcConnection,
        checkPermission(OdbcConnection, Context:userID, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        Name = ArgMap:get_string("name"),
        dataSources::deleteEntityModelDiagram(OdbcConnection, DataSourceID, Name).

%=====================================================================================================
%METHOD: attrQuery_ValidateExpression(dataSourceID:integer, expr:string)->{syntaxTree:object, error:string}
%=====================================================================================================
class predicates
    attrQuery_ValidateExpression : wwMethod.
clauses
    attrQuery_ValidateExpression(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        ExprText = ArgMap:get_string("expr"),
        Variables = if Array = ArgMap:tryGet_array("variables") then Array else [] end if,
        IsDataSet = ArgMap:get_boolean_default("isDataSet", false),
        Compiler = exprcompiler::new(outputStream_string::new()),
        Result = Compiler:compile(OdbcConnection, DataSourceID, ExprText, Variables, IsDataSet).

%=====================================================================================================
%METHOD: attrQuery_GetExpressionFromSyntaxTree(syntaxTree:object)->{expr:string}
%=====================================================================================================
class predicates
    attrQuery_GetExpressionFromSyntaxTree : wwMethod.
clauses
    attrQuery_GetExpressionFromSyntaxTree(_Context, ArgMap) = s(Result) :-
        SyntaxTree = ArgMap:get_object("syntaxTree"),
        S = outputStream_string::new(),
        exprcompiler::getExpression(S, SyntaxTree),
        Result = S:getString().

%=====================================================================================================
%METHOD: attrQuery_GetValueSetForExport(Input spec, dataSourceID:integer)->{ result:Values[][], TypeList:BasicType[], exectime:numeric }
%=====================================================================================================
class predicates
    attrQuery_GetValueSetForExport : wwMethod.
    zlibCompress : (string8 Utf8) -> string.

clauses
    attrQuery_GetValueSetForExport(Context, ArgMap) = o(Result) :-
        Query = ArgMap:get_object("query"),
        Options = ArgMap:get_object("options"),
        Format = Options:get_string_default("format", "csv"),
        Delimiter = convertDelimiter(Options:get_string_default("delimiter", ";")),
        TZName = Query:get_string_default("timeZone", "UTC"),
        Result = jsonObject::new(),
        if Format = "csv" and o(Object) = getValueSetCommon(Context, Query, false, core::none, some(csv(Options, Delimiter, TZName))) then
            Array = Object:get_array("result"),
            Array == [s(Document)],
            if string::length(Document) < 1048576 then
                EncodedData = cryptography::base64_encode(binary::mkBinary_utf8(Document)),
                Result:set_string("format", "csv")
            else
                EncodedData = zlibCompress(string8::toUtf8(Document)),
                Result:set_string("format", "zip")
            end if,
            Result:set_string("data", EncodedData)
        end if.

    zlibCompress(Str8) = CompressedBase64Str :-
        SrcLen = string8::length(Str8),
        OutMaxLen = zLib::compressBound(convert(unsigned, SrcLen)),
        OutBuffer = memory::allocAtomicHeap(convert(byteCount, OutMaxLen)),
        OutLenP = memory::mk_pUnsigned(OutMaxLen),
        R = zlib::compress(OutBuffer, OutLenP, uncheckedConvert(pointer, Str8), convert(unsigned, SrcLen)),
        if R = zlib::z_ok then
            memory::pUnsigned(OutLen) = OutLenP,
            Binary = binary::mkBinary(OutBuffer, convert(byteCount, OutLen)),
            CompressedBase64Str = cryptography::base64_encode(Binary)
        else
            exception::raise_errorf("zlib compress error: % String:'%' String Length:%", R, Str8, SrcLen)
        end if.

class predicates
    convertDelimiter : (string Delim) -> string ActualDelim.
clauses
    convertDelimiter(Delim) = S3 :-
        S1 = string::replaceAll(Delim, "\\t", "\t"),
        S2 = string::replaceAll(S1, "\\n", "\n"),
        S3 = string::replaceAll(S2, "\\r", "\r").

%=====================================================================================================
%METHOD: attrQuery_GetValueSet(Input spec, dataSourceID:integer)->{ result:Values[][], TypeList:BasicType[], exectime:numeric }
%=====================================================================================================
class predicates
    attrQuery_GetValueSet : wwMethod.
clauses
    attrQuery_GetValueSet(Context, ArgMap) = getValueSetCommon(Context, ArgMap, false, core::none, core::none).

%=====================================================================================================
%METHOD: attrQuery_GetEditValueSet2(entity, attributes, filter, limit, dataSourceID:integer) = { result:Values[], TypeList:BasicType[] }
%=====================================================================================================
class predicates
    attrQuery_GetEditValueSet2 : wwMethod.
clauses
    attrQuery_GetEditValueSet2(Context, ArgMap) = getValueSetCommon(Context, ArgMap, true, core::none, core::none).

%=====================================================================================================
% getValueSetCommon
%   When returning for editing, links needs to be converted to (Key,Value) pairs
%=====================================================================================================
clauses
    getValueSetCommon(Context, ArgMap, ReturnKeyValuePairForEditing, OptionalDataSourceConnection, Parameters) =
        attrQuery_GetValueSetCommonEx(Context:odbcConnection, Context:userID, ArgMap, ReturnKeyValuePairForEditing, OptionalDataSourceConnection,
            Parameters).

clauses
    attrQuery_GetValueSetCommonEx(ODBCConnection, UserID, ArgMap, ReturnKeyValuePairForEditing, OptionalDataSourceConnection, Parameters) = o(Result) :-
        QueryTime = time::now(),
        DataSourceIDFromArgMap = ArgMap:get_integer("dataSourceID"),
        tuple(LongFieldSize, SQLServerType) = dataSources::getDataSourceInfo(ODBCConnection, DataSourceIDFromArgMap),
        ParametrizeSQL = generateParameterizedSQL,
        parseInput::getAQLQueryInput(ArgMap, ParametrizeSQL, DataSourceID, ColSpecs, QueryRootEntity, FilterFromFrontend, Limit, Distinct,
            SpecialMainGroupHandling, NULLHandling, ContinousScroll, TZFromInput, FirstDayInWeek, FirstMonthOfFiscalYear, ParamValueMap,
            ReturnSQLStatement, MinCacheTime, MaxCacheAgeInSeconds, SqlTimeOut, MaxNumberOfRecords, NoLock),
        ParamValueMap:set(0, aql::i(UserId)),
        ParamTypeMap = genParamTypeMapFromParamValueMap(ParamValueMap),
        ParamTypeList = [ X || X in ParamTypeMap ],
        tuple(TZDataSource, TZ) = getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        if OptionalDataSourceConnection = core::some(DataSourceConnection) then
            InTransaction = true
        else
            DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
            InTransaction = false
        end if,
        try
            GENSQL = genSQL::new(DataSourceConnection, EntityModel, TZDataSource, SQLServerType, LongFieldSize, UserID),
            EntityReferences = GENSQL:getReferredEntityList(ColSpecs),
            PermissionsFilter1 = dataPermissions::getUserFilterForRead(OdbcConnection, UserID, DataSourceID, EntityReferences),
            PermissionsFilter = substituteUserID(PermissionsFilter1, UserID),
            SysVersionFilter = GENSQL:extractSystemVersionedFilter(ColSpecs),
            Filter = reduce(aql::and_([SysVersionFilter, PermissionsFilter, FilterFromFrontend])),
            %
            AQLQuery =
                aql::aqlQuery(ColSpecs, QueryRootEntity, Filter, Limit, Distinct, NULLHandling, ContinousScroll, TZ, FirstDayInWeek,
                    FirstMonthOfFiscalYear, ParamTypeList, SpecialMainGroupHandling, NoLock, ReturnKeyValuePairForEditing),
            if aql::col(_, aql::attrRef(AttrRefList, _), _, _) in ColSpecs and AttrRefList = [EntityName | _] and is_predefined(EntityName) then
                %Call predefined entities
                Entity = EntityModel:getEntity(EntityName),
                StartTime = performanceCounter::getTick(),
                tuple(ValueResult, ColTypeList) =
                    callPredefined::getResults(DataSourceConnection, AQLQuery, ParamValueMap, Entity:predefinedEntityCallBack),
                SQLStatement = "",
                AgeOfResults = 0,
                EndTime = performanceCounter::getTick(),
                ExecTime = (EndTime - StartTime) / 10 ^ 7
            else
                if Parameters = core::none and
                    tuple(SQLStatement, ColTypeList, ColSizeList, IsLongFieldList, ConvertToKeyValuePair, QueryID, _, UsedParams) =
                        cache::tryGetSQL(DataSourceID, AQLQuery)
                then
                    log::writef(log::debug, "Got SQLStatement from cache"),
                    AddToCache = true,
                    foreach tuple(P, _) in ParamValueMap do
                        if not(UsedParams:contains(P)) then
                            ParamValueMap:removeKey(P)
                        end if
                    end foreach
                else
                    QueryID = getQueryNewID(),
                    if ReturnKeyValuePairForEditing = true then
                        tuple(SQLStatement, ColTypeList, ColSizeList, ConvertToKeyValuePair, IsLongFieldList, AddToCache, UsedParams) =
                            GENSQL:genReadForEditSQLStatement2(AQLQuery, ParamValueMap, ParamTypeMap, generateParameterizedSQL)
                    else
                        ConvertToKeyValuePair = [],
                        tuple(SQLStatement, ColTypeList, ColSizeList, IsLongFieldList, AddToCache, UsedParams) =
                            GENSQL:genReadSQLStatement(AQLQuery, ParamValueMap, ParamTypeMap, generateParameterizedSQL)
                    end if,
                    if ReturnKeyValuePairForEditing = false and Parameters = core::none and AddToCache = true then
                        cache::addSQL(DataSourceID, AQLQuery, SQLStatement, ColTypeList, ColSizeList, IsLongFieldList, ConvertToKeyValuePair,
                            QueryID, ArgMap, UsedParams)
                    end if,
                    log::write(log::debug, "Generated New SQL Statement:\n", SQLStatement)
                end if,
                SQLParameters = GENSQL:getSQLParameters(ParamValueMap),
                %onLogSQL(UserID, SQLStatement, SQLParameters),
                ParamValueList = [ X || X in ParamValueMap ],
                ResultsKey = tuple(DataSourceId, SQLStatement, ParamValueList, NULLHandling),
                notWaitingForThisQuery(UserId, ResultsKey),
                StartTime = performanceCounter::getTick(),
                StartTimePerf = time::getCurrentGmtTimeValue(),
                SQLStatementForStatLog = getFinalSQLStatement(Parameters, SQLStatement, ParamValueMap, TZDataSource, SQLServerType),
                try
                    WSID = ArgMap:get_integer_default("wsID", 1)
                catch _ do
                    % for some reason frontend passes integer64 as WSID
                    WSID = 1
                end try,
                WidgetID = ArgMap:get_integer64_default("widgetID", 1),
                if Parameters = core::none and
                    tuple(ValueResult, _ExecTime, AgeOfResults, NoError) = cache::tryGetResults(ResultsKey, MinCacheTime, MaxCacheAgeInSeconds) and
                    NoError = true
                then
                    EndTime = performanceCounter::getTick(),
                    ExecTime = (EndTime - StartTime) / 10 ^ 7,
                    /* REVISIT:
                    if perfStatistics::isLogEnabled() = true then
                        S = outputStream_string::new(),
                        aqlPrettyPrint::ppAQL(S, AQLQuery, ColTypeList),
                        SAQLQuery = S:getString(),
                        perfStatistics::logPerformanceStats(ODBCConnection, SAQLQuery, SQLStatement, SQLStatementForStatLog, SQLParameters,
                            DataSourceID, UserID, WSID, WidgetID, StartTimePerf, EndTimePerf, ExecTime, true, SQLServerType, "")
                    end if,
                    */
                    log::writef(log::debug, "Got Data from cache")
                else
                    GotResults = varM_boolean::new(false),
                    try
                        waitingforSQL:set(tuple(UserId, ResultsKey), time::now()),
                        tuple(ValueResult, tuple(ErrorMessage, ExceptionType, TraceId)) =
                            dbLayer:getResults(DataSourceConnection, SQLStatement, ColTypeList, ColSizeList, NULLHandling, ParamValueMap,
                                ParamTypeMap, IsLongFieldList, ConvertToKeyValuePair, SqlTimeOut, MaxNumberOfRecords, UserId, QueryTime, ArgMap,
                                Parameters, SQLServerType, QueryID, false),
                        EndTime = performanceCounter::getTick(),
                        ExecTime = (EndTime - StartTime) / 10 ^ 7,
                        S = outputStream_string::new(),
                        % REVISIT: TODO: place performance record to a queue!
                        % Log to per statistics, then raise exception
                        if InTransaction = false then
                            if ExceptionType <> "" then
                                if Parameters = core::none and AddToCache = true then
                                    if perfStatistics::isLogEnabled() = true then
                                        aqlPrettyPrint::ppAQL(S, AQLQuery, ColTypeList),
                                        SAQLQuery = S:getString(),
                                        perfStatistics::logPerformanceStats(ODBCConnection, SAQLQuery, SQLStatement, SQLStatementForStatLog,
                                            SQLParameters, DataSourceID, UserID, WSID, WidgetID, StartTimePerf, ExecTime, false, SQLServerType,
                                            ErrorMessage)
                                    end if,
                                    cache::addResults(ResultsKey, [], 99.99, 0, QueryID, false)
                                end if,
                                if ExceptionType = "user" then
                                    serviceException::userError(ErrorMessage)
                                elseif ExceptionType = "frontend" then
                                    serviceException::frontendError(ErrorMessage)
                                elseif ExceptionType = "canceled" then
                                    serviceException::serviceQueryCanceled(ErrorMessage)
                                elseif ExceptionType = "canceled1" then
                                    serviceException::serviceQueryCanceled(ErrorMessage)
                                elseif ExceptionType = "unknown" then
                                    exception::continue_unknown(TraceId)
                                else
                                    exception::continue_unknown(TraceId)
                                end if
                            else
                                aqlPrettyPrint::ppAQL(S, AQLQuery, ColTypeList),
                                SAQLQuery = S:getString(),
                                perfStatistics::logPerformanceStats(ODBCConnection, SAQLQuery, SQLStatement, SQLStatementForStatLog, SQLParameters,
                                    DataSourceID, UserID, WSID, WidgetID, StartTimePerf, ExecTime, true, SQLServerType),
                                log::write(log::debug, "Got Data from SQL Server; Wait Time=", ExecTime),
                                AgeOfResults = 0,
                                GotResults:setTrue(),
                                if ReturnKeyValuePairForEditing = false and Parameters = core::none and AddToCache = true then
                                    cache::addResults(ResultsKey, ValueResult, ExecTime, MaxCacheAgeInSeconds, QueryID)
                                end if
                            end if
                        else
                            AgeOfResults = 0
                        end if
                    finally
                        waitingforSQL:removeKey(tuple(UserId, ResultsKey))
                    end try
                end if
            end if
        finally
            if OptionalDataSourceConnection = core::none then
                DataSourceConnection:disconnect()
            end if
        end try,
        Result = jsonObject::new(),
        Result:set_array("result", ValueResult),
        Result:set_array("TypeList", [ json::s(EntityModel:getTypeAsString(AQLType)) || AQLType in ColTypeList ]),
        if ReturnSQLStatement = true then
            Result:set_string("SQL", SQLStatement),
            Result:set_real("exectime", ExecTime)
        end if,
        Result:set_integer("age", AgeOfResults),
        log::writef(log::debug, "Done").

class predicates
    getFinalSQLStatement : (core::optional{csvParams} Parameters, string SQLStatement, aql::paramValueMap ParamValueMap, string TZDataSource,
        dbmanagement::sqlServerType SQLServerType) -> string SQLStatementForStatLog.
clauses
    getFinalSQLStatement(Parameters, SQLStatement, ParamValueMap, TZDataSource, SQLServerType) = SQLStatementForStatLog :-
        if perfStatistics::isLogEnabled() = true and Parameters = core::none then
            Str = varM::new(SQLStatement),
            TZId = timeZones::getTimeZoneIdFromIANNAName(TZDataSource),
            if SQLServerType = dbmanagement::ms_sql then
                _ =
                    [ constructParamDeclarationMS(Str, P, S) ||
                        tuple(_ParamNo, P) in ParamValueMap,
                        S =
                            if P = aql::datetime(DateTime) then
                                timeZones::formatDateTimeForSQL(TZId, DateTime)
                            else
                                aqlPrettyPrint::getStrFromValue(P)
                            end if
                    ],
                SQLStatementForStatLog = Str:value
            else
                L =
                    [ constructParamDeclarationOracle(Str, P, S, ParamNo) ||
                        tuple(ParamNo, P) in ParamValueMap,
                        S =
                            if P = aql::datetime(DateTime) then
                                timeZones::formatDateTimeForSQL(TZId, DateTime)
                            else
                                aqlPrettyPrint::getStrFromValue(P)
                            end if
                    ],
                ListOfDeclarations = list::removeAll(L, ""),
                Declarations = string::concatWithDelimiter(ListOfDeclarations, "\n"),
                SQLStatementForStatLog = string::concat(Declarations, "\n", Str:value)
            end if
        else
            % no parameters
            SQLStatementForStatLog = SQLStatement
        end if.

class facts
    waitingforSQL : mapM{tuple{integer UserId, cache::resultsKey}, time QueryTime} := mapM_redBlack_cas::new().

class predicates
    % If we are already waiting for SQL for exact same query
    notWaitingForThisQuery : (integer UserId, cache::resultsKey).
clauses
    notWaitingForThisQuery(UserId, ResultsKey) :-
        QueryTime = waitingforSQL:tryGet(tuple(UserId, ResultsKey)),
        cancelQueries::checkCancelQuery(UserID, QueryTime),
        !,
        multiThread_native::sleep(100),
        notWaitingForThisQuery(UserId, ResultsKey).

    notWaitingForThisQuery(_, _).

class predicates
    is_predefined : (string Entity) determ.
clauses
    is_predefined("#EnumerateDates") :-
        !,
        fail.

    is_predefined(Entity) :-
        '#' = string::frontChar(Entity).

class facts
    queryID : integer := 1.

class predicates
    getQueryNewID : () -> integer QueryID.
clauses
    getQueryNewID() = QueryID :-
        cs:enter(),
        QueryID = queryID,
        queryID := queryID + 1,
        cs:leave().

class predicates
    getTZforQueryAndDataSource : (odbcConnection, integer DataSourceID, string InputTZ) -> tuple{string TZDataSource, string TZQuery}.
clauses
    getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput) = tuple(TZDataSource, TZQuery) :-
        TZDataSource = dataSources::getIANATZName(ODBCConnection, DataSourceID),
        TZQuery = if TZFromInput = "" then TZDataSource else TZFromInput end if.

%=====================================================================================================
%METHOD: attrQuery_Delete(entity, oldAttrValues:{attributes:Names[], values:Values[]}, dataSourceID:integer )
%=====================================================================================================
class predicates
    attrQuery_Delete : wwMethod.
    delete : (odbcConnection, odbcConnection DataSourceConnection, entityModel, integer UserID, integer DataSourceID, jsonObject ArgumentMap)
        -> jsonValue Result.

clauses
    attrQuery_Delete(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        UserID = Context:userID,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            Result = delete(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, ArgMap)
        finally
            DataSourceConnection:disconnect()
        end try.

    delete(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, ArgMap) = Return :-
        Entity = ArgMap:get_string("entity"),
        _ = dataPermissions::getUserDataPermissionsForEntity(OdbcConnection, UserID, DataSourceID, Entity, deletePermission),
        tuple(OldAttributeNames, OldValues) = getNameValuePairs(ArgMap, "oldAttrValues"),
        DefaultDeleteCode =
            { () = Return :-
                tuple(LongFieldSize, SQLServerType) = dataSources::getDataSourceInfo(ODBCConnection, EntityModel:dataSourceID),
                TZFromInput = parseInput::getTimeZone(ArgMap),
                tuple(TZDataSource, _TZQuery) = getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput),
                SQLGenerator = genSQL::new(DataSourceConnection, EntityModel, TZDataSource, SQLServerType, LongFieldSize),
                IsSysDeletedExists = EntityModel:tryGetEntity(Entity):isSysDeletedExists otherwise false,
                tuple(SQLStatement, OldTypes) = SQLGenerator:genDeleteSQLStatement(Entity, IsSysDeletedExists, OldAttributeNames, OldValues),
                log::write(log::debug, "Delete:\n", SQLStatement),
                dbLayer:deleteSQLStatement(DataSourceConnection, SQLStatement, tuple(OldAttributeNames, OldValues, OldTypes), SQLServerType),
                if ArgMap:tryGet_boolean("returnSQL") = true then
                    Result = jsonObject::new(),
                    Result:set_string("SQL", SQLStatement),
                    Return = o(Result)
                else
                    Return = n
                end if
            },
        Return = notifyFromDelete(DataSourceConnection, DefaultDeleteCode, UserID, EntityModel, Entity, tuple(OldAttributeNames, OldValues)).

%=====================================================================================================
% returnAttributes takes attribute-reference OBJECTS, not names: the array is passed through verbatim as
% "attrib_refs" (see getReturnValues below), so anything a plain name would mean here is wrong.
%METHOD: attrQuery_Update(entity, oldAttrValues:{attributes:Names[], values:Values[]}, newAttrValues:{attributes:Names[], values:Values[]}, returnAttributes:AttribRef[] , dataSourceID:integer ) = { result:Values[], TypeList:BasicType[] }
%=====================================================================================================
class predicates
    attrQuery_Update : wwMethod.
    update : (odbcConnection, odbcConnection DataSourceConnection, entityModel, integer UserID, integer DataSourceID, methodContext Context,
        jsonObject ArgumentMap) -> jsonValue Result.

clauses
    attrQuery_Update(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        UserID = Context:userID,
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            Result = update(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, Context, ArgMap)
        finally
            DataSourceConnection:disconnect()
        end try.

    update(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, Context, ArgMap) = o(Result) :-
        Entity = ArgMap:get_string("entity"),
        tuple(OldAttributeNames, OldValues) = getNameValuePairs(ArgMap, "oldAttrValues"),
        tuple(NewAttributeNames, NewValues) = getNameValuePairs(ArgMap, "newAttrValues"),
        tuple(LongFieldSize, SQLServerType) = dataSources::getDataSourceInfo(ODBCConnection, EntityModel:dataSourceID),
        _ = dataPermissions::getUserDataPermissionsForEntity(OdbcConnection, UserID, DataSourceID, Entity, updatePermission),
        TZFromInput = parseInput::getTimeZone(ArgMap),
        tuple(TZDataSource, _TZQuery) = getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput),
        SQLGenerator = genSQL::new(DataSourceConnection, EntityModel, TZDataSource, SQLServerType, LongFieldSize),
        tuple(SQLStatement, OldTypes, NewTypes) = SQLGenerator:genUpdateSQLStatement(Entity, OldAttributeNames, OldValues, NewAttributeNames),
        DefaultCode =
            { () = n :-
                log::write(log::debug, "Update:\n", SQLStatement),
                dbLayer:updateSQLStatement(DataSourceConnection, SQLStatement, tuple(OldAttributeNames, OldValues, OldTypes),
                    tuple(NewAttributeNames, NewValues, NewTypes), SQLServerType)
            },
        _Result =
            notifyFromUpdate(DataSourceConnection, DefaultCode, UserID, EntityModel, Entity, tuple(OldAttributeNames, OldValues),
                tuple(NewAttributeNames, NewValues)),
        if _ = ArgMap:tryGet_Array("returnAttributes") then
            if tuple(KeyAttributeName, _) = EntityModel:tryGetKeyAttribute(Entity) then
                if tuple(KeyAttributeName, OldKeyAttributeValue) in list::zip(OldAttributeNames, OldValues) and
                    tuple(KeyAttributeName, NewKeyAttributeValue) in list::zip(NewAttributeNames, NewValues) and
                    OldKeyAttributeValue <> NewKeyAttributeValue
                then
                    if tuple(KeyAttributeName, KeyAttributeValue) in list::zip(OldAttributeNames, NewValues) then
                        o(Result) == getResultForReturnAttributes(Context, DataSourceConnection, ArgMap, Entity, KeyAttributeName, KeyAttributeValue)
                    else
                        serviceException::frontendError("KeyAttribute must exist for Entities in Update operations")
                    end if
                elseif tuple(KeyAttributeName, KeyAttributeValue) in list::zip(OldAttributeNames, OldValues) then
                    o(Result) == getResultForReturnAttributes(Context, DataSourceConnection, ArgMap, Entity, KeyAttributeName, KeyAttributeValue)
                else
                    serviceException::frontendError("KeyAttribute must exist for Entities in Update operations")
                end if
            else
                serviceException::frontendError("KeyAttribute must exist for Entities in Update operations")
            end if
        else
            Result = jsonObject::new(),
            Result:set_array("result", []),
            Result:set_array("TypeList", [])
        end if,
        if ArgMap:tryGet_boolean("returnSQL") = true then
            Result:set_string("SQLUpdate", SQLStatement)
        end if.

%=====================================================================================================
% returnAttributes takes attribute-reference OBJECTS, not names - see the note on attrQuery_Update above.
%METHOD: attrQuery_Insert(entity, newAttrValues:{attributes:Names[], values:Values[]}, returnAttributes:AttribRef[] , dataSourceID:integer) = { result:Values[], TypeList:BasicType[] }
%=====================================================================================================
class predicates
    attrQuery_Insert : wwMethod.
    insert : (odbcConnection, odbcConnection DataSourceConnection, entityModel, integer UserID, integer DataSourceID, methodContext Context,
        jsonObject ArgumentMap) -> jsonValue Result.

clauses
    attrQuery_Insert(Context, ArgMap) = Result :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        UserID = Context:userID,
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            Result = insert(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, Context, ArgMap)
        finally
            DataSourceConnection:disconnect()
        end try.

    insert(OdbcConnection, DataSourceConnection, EntityModel, UserID, DataSourceID, Context, ArgMap) = Result :-
        Entity = ArgMap:get_string("entity"),
        _ = dataPermissions::getUserDataPermissionsForEntity(OdbcConnection, UserID, DataSourceID, Entity, createPermission),
        tuple(KeyAttributeName, KeyCol) = EntityModel:getKeyAttribute(Entity),
        tuple(InputNewAttributes, InputNewValues) = getNameValuePairs(ArgMap, "newAttrValues"),
        %
        if EntityModel:hasIdentityCol(Entity) then
            HasIdentityCol = true,
            tuple(NewAttributeNames, NewValues) = tuple(InputNewAttributes, InputNewValues),
            KeyAttributeValue = aql::i(0)
        else
            HasIdentityCol = false,
            if KeyAttributeIndex = list::tryGetIndex(KeyAttributeName, InputNewAttributes) then
                tuple(NewAttributeNames, NewValues) = tuple(InputNewAttributes, InputNewValues),
                KeyAttributeName == list::nth(KeyAttributeIndex, InputNewAttributes),
                KeyAttributeValue = convertJSONToAQLValue(list::nth(KeyAttributeIndex, InputNewValues))
            else
                Table = EntityModel:getSQLTableName(Entity),
                KeyAttributeRealValue = getmaxID(DataSourceConnection, Table, KeyCol) + 1,
                KeyAttributeValue = aql::i(KeyAttributeRealValue),
                NewAttributeNames = [KeyAttributeName | InputNewAttributes],
                NewValues = [r(KeyAttributeRealValue) | InputNewValues]
            end if
        end if,
        %
        tuple(LongFieldSize, SQLServerType) = dataSources::getDataSourceInfo(ODBCConnection, EntityModel:dataSourceID),
        TZFromInput = parseInput::getTimeZone(ArgMap),
        tuple(TZDataSource, _TZQuery) = getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput),
        SQLGenerator = genSQL::new(DataSourceConnection, EntityModel, TZDataSource, SQLServerType, LongFieldSize),
        tuple(SQLStatement, NewAttributeNamesNorm, NewValueList, NewTypes) = SQLGenerator:genInsertSQLStatement(Entity, NewAttributeNames, NewValues),
        log::write(log::debug, "Insert:\n", SQLStatement),
        DefaultCode =
            { () = o(InnerResult) :-
                if HasIdentityCol = true then
                    NewIdentityVal =
                        dbLayer:insertSQLStatementIdentity(DataSourceConnection, SQLStatement, tuple(NewAttributeNamesNorm, NewValueList, NewTypes),
                            EntityModel:getSQLTableName(Entity)),
                    KeyAttributeValueToFilter = aql::i(NewIdentityVal)
                else
                    dbLayer:insertSQLStatement(DataSourceConnection, SQLStatement, tuple(NewAttributeNamesNorm, NewValueList, NewTypes)),
                    KeyAttributeValueToFilter = KeyAttributeValue
                end if,
                o(InnerResult)
                    == getResultForReturnAttributes(Context, DataSourceConnection, ArgMap, Entity, KeyAttributeName,
                        convertAQLValueToJSON(KeyAttributeValueToFilter)),
                if ArgMap:tryGet_boolean("returnSQL") = true then
                    InnerResult:set_string("SQLUpdate", SQLStatement)
                end if
            },
        Result = notifyFromInsert(DataSourceConnection, DefaultCode, UserID, EntityModel, Entity, tuple(NewAttributeNamesNorm, NewValueList)).

%=====================================================================================================
% prepareForReturnAttributes
%
% Filter on Value for the KeyAttribute, and retrieve the attributes specified in returnAttributes
%=====================================================================================================
class predicates
    getResultForReturnAttributes : (methodContext Context, odbcConnection DataSourceConnection, jsonObject ArgMap, string EntityName,
        string KeyAttributeName, json::jsonvalue KeyAttributeValue) -> jsonValue Result.
clauses
    getResultForReturnAttributes(Context, DataSourceConnection, ArgMap, EntityName, KeyAttributeName, KeyAttributeValue) = Result :-
        ReturnAttributes = ArgMap:tryGet_Array("returnAttributes") otherwise serviceException::internalError("returnAttributes property expected"),
        ArgMapClone = ArgMap:clone(false),
        %
        ArgMapClone:set_integer("nullHandling", 2), %RetunNulls
        %
        %"filter": [{"attrib": [ EntityName, KeyAttributeName ],   "relation": "=",  "type": "relation",  "val": 1    }  ],
        KeyFilter = jsonObject::new(),
        KeyFilter:set_array("attrib", [json::s(EntityName), json::s(KeyAttributeName)]),
        KeyFilter:set_string("relation", "="),
        KeyFilter:set_string("type", "relation"),
        KeyFilter:set("val", KeyAttributeValue),
        KeyFilter:set_string("lookupType", "getkey"),
        ArgMapClone:set_array("filter", [o(KeyFilter)]),
        %
        ArgMapClone:set_array("attrib_refs", ReturnAttributes),
        %
        Result = getValueSetCommon(Context, ArgMapClone, true, some(DataSourceConnection), core::none).

%=====================================================================================================
% getNameValuePairs
%
% Used for OldValues, New values etc. in Update and Insert statements
%=====================================================================================================
class predicates
    getNameValuePairs : (jsonObject ArgMap, string ParmName) -> tuple{string* AttributeNameList, json::jsonValue* ValueList}.
clauses
    getNameValuePairs(ArgMap, ParmName) = tuple(AttributeNames, Values) :-
        Parm = ArgMap:get_object(ParmName),
        AttributeNames = [ A || s(A) in Parm:get_Array("attributes") ],
        Values =
            [ V ||
                Value in Parm:get_Array("values"),
                V = if Value = o(O) then O:get("id") else Value end if
            ].

%=====================================================================================================
%METHOD: attrQuery_Transaction(operations:{type:"insert"|"update"|"delete", entity:string, ...}[], dataSourceID:integer) = { resultset:Records[] }
%
% Each entry needs "type" - not "operation" - and a "returnAttributes" array, even when the caller wants
% no values back, in which case pass an empty array. Both were missing from the documented shape.
%
% Transaction supports multiple connected operations by a Virtual Key concept:
%      The records you need to refer to from other places, you add a JSON property ‘virtualID’.
%      Then in other records, you can refer to this value by a pair (‘refAttributes’, ‘refValues’), this pair is maybe not so nice,
%
%=====================================================================================================
class predicates
    attrQuery_Transaction : wwMethod.
clauses
    attrQuery_Transaction(Context, ArgMap) = o(ResultObject) :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userID,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        Operations = ArgMap:get_array("operations"),
        Inserts =
            [ tuple(O, Entity) ||
                o(O) in Operations,
                "insert" = O:tryGet_string("type"),
                Entity = O:get_string("entity")
            ],
        foreach o(O) in Operations do
            if OpType = O:tryGet_string("type") and
                EntityName = O:tryGet_string("entity") %
                and
                Entity = EntityModel:tryGetEntity(EntityName) and
                Entity:isSysUserExists = true %
            then
                if OpType <> "delete" then
                    NewAttrValues = O:get_object("newAttrValues"),
                    if Entity:tryGetAttribute("SysUser") = _ then
                        NewAttrValues:set_array("attributes", [s("SysUser") | NewAttrValues:get_array("attributes")]),
                        NewAttrValues:set_array("values", [r(Context:userID) | NewAttrValues:get_array("values")])
                    end if
                end if
            end if
        end foreach,
        %
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        DataSourceConnection:setConnectAttr_integer(odbc_native::sql_attr_autocommit, odbc_native::sql_autocommit_off),
        try
            %Find current MaxID for the tabels, where we should do inserts
            IDGenerators = mapM_redBlack::new(),
            foreach Entity in list::removeDuplicates([ Entity || tuple(_, Entity) in Inserts ]) do
                tuple(KeyAttr, KeyCol) = EntityModel:getKeyAttribute(Entity),
                Table = EntityModel:getSQLTableName(Entity),
                MaxKeyId =
                    if EntityModel:hasIdentityCol(Entity) then
                        dbUtils::getCurrentIdentityValue(DataSourceConnection, Table)
                    elseif tuple(KeyAttr, _) = EntityModel:tryGetKeyAttribute(Entity) and
                        tuple(attribute::s, _) = EntityModel:getAttribType(DataSourceConnection, Entity, KeyAttr)
                    then
                        0
                    else
                        getmaxID(DataSourceConnection, Table, KeyCol)
                    end if,
                IDGenerators:set(Entity, MaxKeyId)
            end foreach,
            %
            %Generate new ID's for all Inserts, and build a Mapping: (Entity,VirtualID)->NewID
            VirtualKeyMap = mapM_redBlack::new(),
            foreach tuple(O, Entity) in Inserts do
                if tuple(KeyAttribute, _) = EntityModel:tryGetKeyAttribute(Entity) and
                    tuple(AttrType, _) = EntityModel:getAttribType(DataSourceConnection, Entity, KeyAttribute) and
                    AttrType in [attribute::i, attribute::r]
                then
                    MaxId = IDGenerators:get(Entity),
                    NewId = MaxId + 1,
                    IDGenerators:set(Entity, NewId),
                    O:set_integer("#NEWKEY", NewId),
                    if not(EntityModel:hasIdentityCol(Entity)) then
                        NewAttrValues = O:get_object("newAttrValues"),
                        Attributes = NewAttrValues:get_array("attributes"),
                        Values = NewAttrValues:get_array("values"),
                        tuple(KeyAttr, _) = EntityModel:getKeyAttribute(Entity),
                        NewAttrValues:set_array("attributes", [s(KeyAttr) | Attributes]),
                        NewAttrValues:set_array("values", [r(NewId) | Values])
                    end if,
                    if VirtualID = O:tryGet_integer("virtualId") then
                        VirtualKeyMap:set(tuple(Entity, VirtualID), NewId)
                    end if
                end if
            end foreach,
            %
            %Replace Virtual Keys in other operations with New ID's
            foreach o(O) in Operations do
                if NewAttrValues = O:tryGet_object("newAttrValues") and RefAttributes = NewAttrValues:tryGet_array("refAttributes") and
                    RefValues = NewAttrValues:tryGet_array("refValues")
                then
                    Entity = O:get_string("entity"),
                    NewValues =
                        [ r(NewId) ||
                            tuple(s(RefAttribute), r(RefValue)) in list::zip(RefAttributes, RefValues),
                            tuple(RefEntity, _) = EntityModel:tryGetReferEntity(Entity, RefAttribute),
                            NewId = VirtualKeyMap:tryGet(tuple(RefEntity, RefValue))
                        ],
                    Attributes = NewAttrValues:get_array("attributes"),
                    Values = NewAttrValues:get_array("values"),
                    NewAttrValues:set_array("attributes", list::removeDuplicates(list::append(RefAttributes, Attributes))),
                    if NewValues <> [] and list::length(Values) = list::length(Attributes) and not(EntityModel:hasIdentityCol(Entity)) and
                        Values == [_ | Rest]
                    then
                        NewAttrValues:set_array("values", list::append(NewValues, Rest))
                    else
                        NewAttrValues:set_array("values", list::append(NewValues, Values))
                    end if
                end if
            end foreach,
            %
            ResultFromIndividualOperations =
                [ tuple(O, ArgMapNew, Result) ||
                    o(O) in Operations,
                    ArgMapNew = ArgMap:clone(false),
                    foreach tuple(Key, Val) in O do
                        ArgMapNew:set(Key, Val)
                    end foreach,
                    if Type = O:tryGet_string("type") then
                        try
                            if Type = "insert" then
                                Result = insert(OdbcConnection, DataSourceConnection, EntityModel, Context:userID, DataSourceID, Context, ArgMapNew),
                                if VirtualID = O:tryGet_integer("virtualId") and Result = o(ResultO) then
                                    ResultO:set_integer("virtualId", VirtualID)
                                end if
                            elseif Type = "delete" then
                                Result = delete(ODBCConnection, DataSourceConnection, EntityModel, Context:userID, DataSourceID, ArgMapNew)
                            elseif Type = "update" then
                                Result = update(OdbcConnection, DataSourceConnection, EntityModel, Context:userID, DataSourceID, Context, ArgMapNew)
                            else
                                serviceException::frontendErrorf("Unknown operation Type inside transaction: %\nObject=%p", Type, O)
                            end if
                        catch TraceId do
                            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
                            then
                                serviceException::frontendErrorf("%\nObject=%p", NativeMessage, O)
                            elseif object(EO) =
                                    exception::tryGetExtraInfo(exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException),
                                        jsonRpcApiMap::jsonRpcErrorObject_parameter) and
                                InnerError = tryConvert(jsonRpcError, EO) and PreviousMessage = InnerError:message
                            then
                                ErrorMessage = notifyOnException(DataSourceConnection, PreviousMessage),
                                serviceException::frontendError(ErrorMessage)
                            else
                                serviceException::frontendErrorf("Unknown error during transaction\nObject=%p", O)
                            end if
                        end try
                    else
                        serviceException::frontendErrorf("Missing Type inside transaction!\nObject=%p", O)
                    end if
                ],
            DataSourceConnection:commit()
        catch TraceId do
            DataSourceConnection:rollback(),
            log::writef(log::debug, "Transaction could not be completed; rolling back"),
            ErrorMessage = exceptionDump::dumpToString(TraceId),
            log::writef(log::debug, ErrorMessage),
            exception::continue_unknown(TraceId)
        finally
            DataSourceConnection:setConnectAttr_integer(odbc_native::sql_attr_autocommit, odbc_native::sql_autocommit_on),
            DataSourceConnection:disconnect()
        end try,
        %onAfterTransaction(ODBCConnection, CurrentUser, EntityModel, Context:getServerURL(url_path, url_server), Operations),
        notifyFromAfterTransaction(ODBCConnection, CurrentUser, EntityModel, ResultFromIndividualOperations),
        ResultObject = jsonObject::new(),
        ResultArray = [ Result || tuple(_, _, Result) in ResultFromIndividualOperations ],
        ResultObject:set_array("resultset", ResultArray).

%=====================================================================================================
%METHOD: attrQuery_UpdateMultiple - NOT IMPLEMENTED, always raises. Use attrQuery_Update per row, or
%        attrQuery_Transaction to batch several writes into one transaction.
%=====================================================================================================
% This was a two-line stub that discarded both arguments and answered success, so a caller had no way
% to tell a bulk update that did nothing from one that worked. It now refuses instead of lying. If it
% is ever implemented it needs the permission and data-permission gates the single-row writes use.
class predicates
    attrQuery_UpdateMultiple : wwMethod.
clauses
    attrQuery_UpdateMultiple(_Context, _ArgMap) = n :-
        serviceException::userError("attrQuery_UpdateMultiple is not implemented. Use attrQuery_Update, or attrQuery_Transaction to batch writes.").

%=====================================================================================================
%METHOD: attrQuery_DeleteMultiple - NOT IMPLEMENTED, always raises. Use attrQuery_Delete per row, or
%        attrQuery_Transaction to batch several writes into one transaction.
%=====================================================================================================
% See the note on attrQuery_UpdateMultiple above.
class predicates
    attrQuery_DeleteMultiple : wwMethod.
clauses
    attrQuery_DeleteMultiple(_Context, _ArgMap) = n :-
        serviceException::userError("attrQuery_DeleteMultiple is not implemented. Use attrQuery_Delete, or attrQuery_Transaction to batch writes.").

%=====================================================================================================
%METHOD: attrQuery_GetPaths(dataSourceID:integer) = {defPaths:string[], notAllowedPaths:string[], correctPaths:string[]}
%=====================================================================================================
class predicates
    attrQuery_GetPaths : wwMethod.
clauses
    attrQuery_GetPaths(Context, ArgMap) = o(JSONObj) :-
        OdbcConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        tuple(NotAllowedPaths, CorrectPaths) = EntityModel:getPaths(),
        JSONObj = jsonObject::new(),
        JSONObj:set_array("notAllowedPaths", [ s(Path) || Path in NotAllowedPaths ]),
        JSONObj:set_array("correctPaths", [ s(Path) || Path in CorrectPaths ]).

%=====================================================================================================
%METHOD: attrQuery_SaveNotAllowedPaths(dataSourceID:integer, notAllowedPaths:string[])
%=====================================================================================================
class predicates
    attrQuery_SaveNotAllowedPaths : wwMethod.
clauses
    attrQuery_SaveNotAllowedPaths(Context, ArgMap) = n :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        NotAllowedPaths = [ X || s(X) in ArgMap:get_array("notAllowedPaths") ],
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        transaction(ODBCConnection, {  :- EntityModel:updateWrongPathsFromGUI(OdbcConnection, NotAllowedPaths, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_SaveCorrectPaths(dataSourceID:integer, correctPaths:string[])
%=====================================================================================================
class predicates
    attrQuery_SaveCorrectPaths : wwMethod.
clauses
    attrQuery_SaveCorrectPaths(Context, ArgMap) = n :-
        OdbcConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
        DataSourceID = ArgMap:get_integer_default("dataSourceID", 1),
        CorrectPaths = [ X || s(X) in ArgMap:get_array("correctPaths") ],
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        transaction(ODBCConnection, {  :- EntityModel:updateCorrectPathsFromGUI(OdbcConnection, CorrectPaths, CurrentUser) }).

%=====================================================================================================
%METHOD: attrQuery_Cancel()
%=====================================================================================================
class predicates
    attrQuery_Cancel : wwMethod.
clauses
    attrQuery_Cancel(Context, _ArgMap) = n :-
        UserId = Context:userId,
        cancelQueries::cancelQuery(UserId).

%=====================================================================================================
%METHOD: attrQuery_ActionButton()
%=====================================================================================================
class predicates
    attrQuery_ActionButton : wwMethod.
clauses
    attrQuery_ActionButton(Context, ArgMap) = Result :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DataSourceID = ArgMap:get_integer_default("dataSourceID"),
        ProcName = ArgMap:get_string("name"),
        Parameters = ArgMap:get_object("parameters"),
        Result = notifyFromActionButton(ODBCConnection, CurrentUser, DataSourceID, ProcName, Parameters).

class facts
    actionButtonListener_db : (string ProcName, actionButtonListener).

clauses
    addActionButtonListener(ProcName, P) :-
        if actionButtonListener_db(ProcName, _) then
            serviceException::internalError("Each procedure name can only be used once!")
        else
            assert(actionButtonListener_db(ProcName, P))
        end if.

class predicates
    notifyFromActionButton : (odbcConnection ODBCConnection, integer UserID, integer DataSourceID, string ProcName, jsonObject Parameters)
        -> jsonValue Result.
clauses
    notifyFromActionButton(ODBCConnection, UserID, DataSourceID, ProcName, Parameters) = Result :-
        if actionButtonListener_db(ProcName, Listener) then
            Result = Listener(ODBCConnection, UserID, DataSourceID, Parameters)
        else
            serviceException::frontendError("Unknown backend Procedure")
        end if.

%=====================================================================================================
% Get SQL for Query
%=====================================================================================================
clauses
    getSQLForQuery(ODBCConnection, DataSourceID, Query) = Result :-
        % Do not access data sources
        %tuple(LongFieldSize, SQLServerType) = dataSources::getDataSourceInfo(ODBCConnection, DataSourceID),
        LongFieldSize = 4000,
        SQLServerType = dbmanagement::ms_sql,
        ParametrizeSQL = doParametrize,
        parseInput::getAQLQueryInput(Query, ParametrizeSQL, _, ColSpecs, RootEntity, FilterFromFrontend, Limit, Distinct, SpecialMainGroupHandling,
            NULLHandling, ContinousScroll, TZFromInput, FirstDayInWeek, FirstMonthOfFiscalYear, ParamValueMap, _ReturnSQLStatement, _MinCacheTime,
            _MaxCacheAgeInSeconds, _SqlTimeOut, _MaxNumberOfRecords, NoLock),
        ParamValueMap:set(0, aql::i(0)),
        ParamTypeMap = genParamTypeMapFromParamValueMap(ParamValueMap),
        ParamTypeList = [ X || X in ParamTypeMap ],
        tuple(TZDataSource, TZ) = getTZforQueryAndDataSource(ODBCConnection, DataSourceID, TZFromInput),
        EntityModel = dataSources::getEntityModel(OdbcConnection, DataSourceID),
        GENSQL = genSQL::new(OdbcConnection, EntityModel, TZDataSource, SQLServerType, LongFieldSize),
        Filter = reduce(FilterFromFrontend),
        ReturnKeyValuePairForEditing = false,
        AQLQuery =
            aql::aqlQuery(ColSpecs, RootEntity, Filter, Limit, Distinct, NULLHandling, ContinousScroll, TZ, FirstDayInWeek, FirstMonthOfFiscalYear,
                ParamTypeList, SpecialMainGroupHandling, NoLock, ReturnKeyValuePairForEditing),
        Result = GENSQL:genReadSQLStatement(AQLQuery, ParamValueMap, ParamTypeMap, ParametrizeSQL).

%=====================================================================================================
% Data Edit Listeners
%=====================================================================================================
class facts
    dataInsertListener_db : (string TableName, dataInsertListener).
    dataUpdateListener_db : (string TableName, dataUpdateListener).
    dataDeleteListener_db : (string TableName, dataDeleteListener).
%
    dataInsertAfterTransactionListener_db : (string TableName, dataInsertAfterTransactionListener).
    dataUpdateAfterTransactionListener_db : (string TableName, dataUpdateAfterTransactionListener).
    dataDeleteAfterTransactionListener_db : (string TableName, dataDeleteAfterTransactionListener).
%
    exceptionListener_db : (exceptionListener, mapM{string ConstraintName, string ErrorMessage}).

clauses
    addDataInsertListener(TableName, Listener) :-
        if dataInsertListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataInsertListener_db(TableName, Listener))
        end if.

clauses
    addDataUpdateListener(TableName, Listener) :-
        if dataUpdateListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataUpdateListener_db(TableName, Listener))
        end if.

clauses
    addDataDeleteListener(TableName, Listener) :-
        if dataDeleteListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataDeleteListener_db(TableName, Listener))
        end if.

clauses
    addDataInsertAfterTransactionListener(TableName, AfterTransactionListener) :-
        if dataInsertAfterTransactionListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataInsertAfterTransactionListener_db(TableName, AfterTransactionListener))
        end if.

clauses
    addDataUpdateAfterTransactionListener(TableName, AfterTransactionListener) :-
        if dataUpdateAfterTransactionListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataUpdateAfterTransactionListener_db(TableName, AfterTransactionListener))
        end if.

clauses
    addDataDeleteAfterTransactionListener(TableName, AfterTransactionListener) :-
        if dataDeleteAfterTransactionListener_db(TableName, _) then
            serviceException::internalError("Each table name can only be used once for the same operation!")
        else
            assert(dataDeleteAfterTransactionListener_db(TableName, AfterTransactionListener))
        end if.

%%%%%% Callback to listeners
class predicates
    notifyFromInsert : (odbcConnection ODBCConnection, function{jsonValue} DefaultCode, integer CurrentUser, entityModel EntityModel, string Entity,
        tuple{string* NewAttributeNames, jsonValue* NewValues}) -> jsonValue ReturnValue.
clauses
    notifyFromInsert(ODBCConnection, DefaultCode, CurrentUser, EM, EntityName, tuple(NewAttrNames, NewAttrValues)) = Result :-
        SQLTableName = string::toLowerCase(EM:getSQLTableName(EntityName)),
        if dataInsertListener_db(SQLTableName, Listener) then
            NewFieldList = toFieldList(EM, EntityName, NewAttrNames, NewAttrValues),
            Result = Listener(ODBCConnection, DefaultCode, NewFieldList, CurrentUser)
        else
            Result = DefaultCode()
        end if.

class predicates
    notifyFromUpdate : (odbcConnection ODBCConnection, function{jsonValue} DefaultCode, integer CurrentUser, entityModel EntityModel, string Entity,
        tuple{string* OldAttributeNames, jsonValue* OldValues}, tuple{string* NewAttributeNames, jsonValue* NewValues}) -> jsonValue ReturnValue.
clauses
    notifyFromUpdate(ODBCConnection, DefaultCode, CurrentUser, EM, EntityName, tuple(OldAttrNames, OldAttrValues), tuple(NewAttrNames, NewAttrValues)) =
            Result :-
        SQLTableName = string::toLowerCase(EM:getSQLTableName(EntityName)),
        if dataUpdateListener_db(SQLTableName, Listener) then
            OldFieldList = toFieldList(EM, EntityName, OldAttrNames, OldAttrValues),
            NewFieldList = toFieldList(EM, EntityName, NewAttrNames, NewAttrValues),
            Result = Listener(ODBCConnection, DefaultCode, OldFieldList, NewFieldList, CurrentUser)
        else
            Result = DefaultCode()
        end if.

class predicates
    notifyFromDelete : (odbcConnection ODBCConnection, function{jsonValue} DefaultCode, integer CurrentUser, entityModel EntityModel, string Entity,
        tuple{string* OldAttributeNames, jsonValue* OldValues}) -> jsonValue ReturnValue.
clauses
    notifyFromDelete(ODBCConnection, DefaultCode, CurrentUser, EM, EntityName, tuple(OldAttrNames, OldAttrValues)) = Result :-
        SQLTableName = string::toLowerCase(EM:getSQLTableName(EntityName)),
        if dataDeleteListener_db(SQLTableName, Listener) then
            OldFieldList = toFieldList(EM, EntityName, OldAttrNames, OldAttrValues),
            Result = Listener(ODBCConnection, DefaultCode, OldFieldList, CurrentUser)
        else
            Result = DefaultCode()
        end if.

class predicates
    notifyFromAfterTransaction : (odbcConnection ODBCConnection, integer CurrentUser, entityModel EM,
        tuple{jsonObject Operation, jsonObject ArgMap, jsonValue Result}*).
clauses
    notifyFromAfterTransaction(ODBCConnection, CurrentUser, EM, OperationResults) :-
        foreach tuple(O, ArgMap, _Result) in OperationResults do
            Type = O:tryGet_string("type") otherwise serviceException::internalError(),
            EntityName = O:tryGet_string("entity") otherwise serviceException::internalError(),
            SQLTableName = string::toLowerCase(EM:getSQLTableName(EntityName)),
            if Type = "insert" then
                if dataInsertAfterTransactionListener_db(SQLTableName, InsertListener) then
                    tuple(NewAttrNames, NewAttrValues) = getNameValuePairs(ArgMap, "newAttrValues"),
                    if list::length(NewAttrNames) <> list::length(NewAttrValues) then
                        NewAttrNames == [_ | Tail],
                        NewAttrNamesNorm = Tail
                    else
                        NewAttrNamesNorm = NewAttrNames
                    end if,
                    NewFieldList = toFieldList(EM, EntityName, NewAttrNamesNorm, NewAttrValues),
                    InsertListener(ODBCConnection, NewFieldList, CurrentUser)
                end if
            elseif Type = "delete" then
                if dataDeleteAfterTransactionListener_db(SQLTableName, DeleteListener) then
                    tuple(OldAttrNames, OldAttrValues) = getNameValuePairs(ArgMap, "oldAttrValues"),
                    OldFieldList = toFieldList(EM, EntityName, OldAttrNames, OldAttrValues),
                    DeleteListener(ODBCConnection, OldFieldList, CurrentUser)
                end if
            elseif Type = "update" then
                if dataUpdateAfterTransactionListener_db(SQLTableName, UpdateListener) then
                    tuple(OldAttrNames, OldAttrValues) = getNameValuePairs(ArgMap, "oldAttrValues"),
                    tuple(NewAttrNames, NewAttrValues) = getNameValuePairs(ArgMap, "newAttrValues"),
                    OldFieldList = toFieldList(EM, EntityName, OldAttrNames, OldAttrValues),
                    NewFieldList = toFieldList(EM, EntityName, NewAttrNames, NewAttrValues),
                    UpdateListener(ODBCConnection, OldFieldList, NewFieldList, CurrentUser)
                end if
            else
                serviceException::frontendErrorf("Unknown operation Type inside transaction: %\nObject=%p", Type, O)
            end if
        end foreach.

clauses
    notifyOnException(ODBCConnection, Message) = ErrorMessage :-
        ErrorMessage = if exceptionListener_db(Listener, ErrorMessageMap) then Listener(ODBCConnection, Message, ErrorMessageMap) else Message end if.

%=====================================================================================================
% onException: trying to produce user-friendly error message based on native SQL error message
%=====================================================================================================
clauses
    addExceptionListener(ExceptionListener, ErrorMessageMap) :-
        if exceptionListener_db(_, _) then
            serviceException::internalError("Excepion listener already added!")
        else
            assert(exceptionListener_db(ExceptionListener, ErrorMessageMap))
        end if.

clauses
    onException(ODBCConnection, Message, ErrorMessageMap) =
        if _ = string::search(Message, "constraint", string::caseInsensitive) then
            onExceptionRecurse(ODBCConnection, Message, ErrorMessageMap)
        else
            Message
        end if.

class predicates
    onExceptionRecurse : (odbcConnection ODBCConnection, string Message, mapM{string ConstraintName, string ErrorMessage} ErrorMessageMap)
        -> string ErrorMessage.
clauses
    onExceptionRecurse(ODBCConnection, Message, ErrorMessageMap) = ErrorMessage :-
        if string::frontToken(Message, Token, Rest) then
            if Token = "constraint" and string::frontToken(Rest, Token1, Rest1) and Token1 = "'" and
                string::frontToken(Rest1, ConstraintName, Rest2) and string::frontToken(Rest2, Token3, _) and Token3 = "'"
            then
                ConstraintType = getConstraintType(ODBCConnection, ConstraintName),
                ConstraintTypeStr = string8::fromASCII(ConstraintType),
                ErrorMessage =
                    if ConstraintTypeStr in ["UNIQUE", "PRIMARY KEY", "FOREIGN KEY"] and
                        EM = ErrorMessageMap:tryGet(string::toLowerCase(ConstraintName)) and EM <> ""
                    then
                        EM
                    else
                        Message
                    end if
            else
                ErrorMessage = onExceptionRecurse(ODBCConnection, Rest, ErrorMessageMap)
            end if
        else
            ErrorMessage = Message
        end if.

%=====================================================================================================
% addLogListener
%=====================================================================================================
%class facts
%    logSQLListener_f : (logSQLListener).
clauses
    addLogListener(_LogListener). /* :-
        if logSQLListener_f(_) then
            serviceException::internalError("Log listener already added!")
        else
            assert(logSQLListener_f(LogListener))
        end if.

class predicates
    onLogSQL : (integer UserID, string SQLStatement, string Parameters).
clauses
    onLogSQL(UserID, SQLStatement, Parameters) :-
        if logSQLListener_f(LogListener) then
            LogListener(UserID, SQLStatement, Parameters)
        end if.*/

class predicates
    getConstraintType : (odbcConnection, string ConstraintName) -> string8 ConstraintType.
clauses
    getConstraintType(ODBCConnection, ConstraintName) = ConstraintType :-
        SQL = @"SELECT CONSTRAINT_TYPE FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS WHERE CONSTRAINT_NAME = ?",
        Stmt = ODBCConnection:execDirect(SQL, [string(ConstraintName)]),
        try
            if dbManagement::getServerType(ODBCConnection) = dbmanagement::oracle then
                Stmt:bindCol_string8(1, 1024)
            end if,
            if Stmt:fetch() then
                ConstraintType = Stmt:getColumnValue_string8(1)
            else
                serviceException::internalError("getConstraintType")
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Handling the Data as a list of Fields with AttributeName, SQLCol Name and a Value
%=====================================================================================================
class predicates
    toFieldList : (entityModel EM, string EntityName, string* AttrNames, json::jsonValue* AttrValues) -> field*.
clauses
    toFieldList(_, _, [], []) = [] :-
        !.
    toFieldList(EM, EntityName, [AttrName | AttrNames], [Value | AttrValues]) = [field(SQLColName, Value) | FieldList] :-
        !,
        SQLColNameTemp = string::toLowerCase(EM:getSQLColName(EntityName, AttrName)),
        SQLColName = if SQLColNameTemp = "" then string::toLowerCase(AttrName) else SQLColNameTemp end if,
        FieldList = toFieldList(EM, EntityName, AttrNames, AttrValues).
    toFieldList(_, _, _, _) = _ :-
        serviceException::internalError("toFieldList").

class predicates
    getFieldFromFieldList : (string SQLColName, field*) -> field.
clauses
    getFieldFromFieldList(SQLColName, Fields) = Field :-
        field(:SQLColName = SQLColName | Field) in Fields,
        !.
    getFieldFromFieldList(SQLColName, _Fields) = _ :-
        serviceException::frontendError("Unable to locate SQL COL: ", SQLColName, " in field list").

clauses
    getStringFromFieldList(SQLColName, Fields) = StringValue :-
        field(:Value = JSONValue | _) = getFieldFromFieldList(SQLColName, Fields),
        s(StringValue) == JSONValue.

clauses
    getIntegerFromFieldList(SQLColName, Fields) = IntegerValue :-
        field(:Value = JSONValue | _) = getFieldFromFieldList(SQLColName, Fields),
        r(RealValue) == JSONValue,
        IntegerValue = math::round(RealValue).

clauses
    getBooleanFromFieldList(SQLColName, Fields) = BooleanValue :-
        field(:Value = JSONValue | _) = getFieldFromFieldList(SQLColName, Fields),
        if JSONValue = t then
            BooleanValue = true
        elseif JSONValue = f then
            BooleanValue = false
        else
            serviceException::internalError()
        end if.

clauses
    tryGetFieldFromFieldList(SQLColName, Fields) = Field :-
        field(:SQLColName = SQLColName | Field) in Fields,
        !.

clauses
    tryGetStringFromFieldList(SQLColName, Fields) = StringValue :-
        field(:Value = JSONValue | _) = tryGetFieldFromFieldList(SQLColName, Fields),
        s(StringValue) == JSONValue.

clauses
    tryGetIntegerFromFieldList(SQLColName, Fields) = IntegerValue :-
        field(:Value = JSONValue | _) = tryGetFieldFromFieldList(SQLColName, Fields),
        r(RealValue) == JSONValue,
        IntegerValue = math::round(RealValue).

clauses
    tryGetBooleanFromFieldList(SQLColName, Fields) = BooleanValue :-
        field(:Value = JSONValue | _) = tryGetFieldFromFieldList(SQLColName, Fields),
        if JSONValue = t then
            BooleanValue = true
        elseif JSONValue = f then
            BooleanValue = false
        else
            serviceException::internalError()
        end if.

end implement attrQueryService
