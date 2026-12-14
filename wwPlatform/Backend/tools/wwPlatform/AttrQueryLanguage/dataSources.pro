% Copyright PDC

namespace wwPlatform

implement dataSources
    open core, common, json, pfc\log, dbManagement

%=====================================================================================================
% Add connections strings from Config file during service startup - done before initialization!!
%=====================================================================================================
class facts
    configDataSource : mapM{string Name, string ConnectionString} := mapM_redBlack::new().
    collations : mapM{string Name, string ConnectionString} := mapM_redBlack::new().

clauses
    addConfigDatasource(Name, ConnectionString) :-
        configDataSource:set(Name, ConnectionString).

clauses
    addConfigCollation(Name, Collation) :-
        collations:set(Name, Collation).

clauses
    getDataSourceConnectionString(Name) = ConnectionString :-
        if ConnectionString = configDataSource:tryGet(Name) then
            % ok
        elseif string::equalIgnoreCase("default", Name) and %
            ConnectionString = configDataSource:getValue_nd()
        then
            % ok
        else
            exception::raise_definiteUser(string::format("Unknown DataSource Name: %", Name))
        end if.

class predicates
    getDBName : (string ConnectionString) -> string DBName determ.
clauses
    getDBName(ConnectionString) = DBName :-
        Key = "database=",
        SP = string::search(ConnectionString, Key, string::caseInsensitive),
        StartPos = SP + string::length(Key),
        string::front(ConnectionString, StartPos, _, Rest),
        EndPos = string::search(Rest, ";"),
        string::front(Rest, EndPos, DBName, _).

%=====================================================================================================
%Init
%=====================================================================================================
constants
    defaultTZ = "Etc/GMT".

class facts
    addPredefEntities : addPredefEntities := erroneous.

clauses
    init(ODBCConnection, AddPredefEntities) :-
        log::write(log::debug, "Init dataSources"),
        addPredefEntities := AddPredefEntities,
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDataSources, clearDataSourcesCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwEntityModel, clearEntityModelCache),
        importExport::addDataImportListner(onImportFailure),
        validateDataSourceSettings(ODBCConnection).

clauses
    initForSQLTests(ODBCConnection) :-
        _ = getDataSourcesCache(ODBCConnection).

%=====================================================================================================
% Validate data source settings
%=====================================================================================================
class predicates
    validateDataSourceSettings : (odbcConnection ODBCConnection).
clauses
    validateDataSourceSettings(ODBCConnection) :-
        DataSources = getDataSourcesCache(ODBCConnection),
        foreach tuple(DSID, tuple(Name, ConnectionString, _, _, _, _, _, _)) in DataSources do
            if ConnectionString = "" and DSID >< 1 and not(_ = configDataSource:tryGet(Name)) then
                log::writef(log::error, "Datasource '%' has empty connection string", Name)
            end if
        end foreach.

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        notifyTableUpdates(ODBCConnection),
        clearDataSourcesCache(ODBCConnection).

%=====================================================================================================
% Data Sources Cache handling
% The table of datasources are read in one operation
%=====================================================================================================
%domains
%    dataSourcesTable = mapM{integer Id, dataSource}.
class facts
    dataSourcesTableCache : dataSourcesTable := erroneous.
    dataSourcesInfoCache : mapM{integer DataSourceID, dataSourceInfo} := mapM_redBlack_cas::new().
    invalidDatasources : mapM{integer DataSourceID, gmtTimeValue TimeToTryAgain} := mapM_redBlack_cas::new().
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearDataSourcesCache : (odbcConnection).
clauses
    clearDataSourcesCache(ODBCConnection) :-
        cs:enter(),
        dataSourcesTableCache := erroneous,
        clearEntityModelCache(ODBCConnection),
        dataSourcesInfoCache:clear(),
        invalidDatasources:clear(),
        cs:leave().

constants
    sql_GetAll : string =
        "SELECT dataSourceId, analyzeOnStartup, serverType, Name, ConnectionString, TimeZone FROM wwEntityModel LEFT JOIN wwDataSources on wwEntityModel.dataSourceId=wwDataSources.Id".
    analyzeOnStartup = 1.
    skipNullError = 2.
    skipNotUniqueError = 4.

class predicates
    getDataSourcesCache : (odbcConnection) -> dataSourcesTable Cache.
clauses
    getDataSourcesCache(ODBCConnection) = Cache :-
        cs:enter(),
        try
            if isErroneous(dataSourcesTableCache) then
                Cache = mapM_redBlack::new(),
                Stmt = ODBCConnection:execDirect(sql_GetAll),
                try
                    if oracle = getServerType(ODBCConnection) then
                        Stmt:bindCol_string(4, 1024),
                        Stmt:bindCol_string(5, 1024),
                        Stmt:bindCol_string(6, 1024)
                    end if,
                    foreach Stmt:fetch_nd() do
                        Id = Stmt:getColumnValue_integer(1),
                        Flags = convert(unsigned, Stmt:getColumnValue_integer(2)),
                        AnalyzeOnStartup = toBoolean(Flags ** analyzeOnStartup > 0),
                        SkipNullError = toBoolean(Flags ** skipNullError > 0),
                        SkipNotUniqueError = toBoolean(Flags ** skipNotUniqueError > 0),
                        ServerType = if 2 = Stmt:getColumnValue_integer(3) then ms_sql else oracle end if,
                        Name = Stmt:getColumnValue_string(4),
                        ConnectionStringDB = string::trim(Stmt:getColumnValue_string(5)),
                        if ConnectionStringDB >< "" then
                            ConnectionString = ConnectionStringDB
                        elseif ConnectionString = configDataSource:tryGet(Name) then
                            succeed
                        elseif Id = 1 or string::toLowerCase(Name) = "default" then
                            ConnectionString = dbmanagement::getConnectionString()
                        else
                            ConnectionString = ""
                        end if,
                        if ConnectionStringDB = "" and ConnectionString = "" then
                            log::writef(log::error, "Data source '%s' has invalid connection string", Name)
                        end if,
                        TimeZone = string::trim(Stmt:getColumnValue_string(6)),
                        TZ = string::split_delimiter(TimeZone, "#"),
                        if TZ = [""] then
                            IANATZName = defaultTZ,
                            DBTZ = "UTC"
                        elseif TZ = [WindowsDBTZName] then
                            IANATZName = timeZones::getGoldTimeZone(Name, WindowsDBTZName),
                            DBTZ = WindowsDBTZName
                        elseif TZ = [WindowsDBTZName, IANATZ] then
                            IANATZName = IANATZ,
                            DBTZ = WindowsDBTZName
                        else
                            serviceException::userError("Time zone in DB has incorrect value")
                        end if,
                        Cache:set(Id,
                            tuple(Name,
                                ConnectionString /*Norm*/
                                ,
                                ConnectionStringDB /*Norm*/
                                ,
                                tuple(DBTZ, IANATZName), AnalyzeOnStartup, SkipNullError, SkipNotUniqueError, ServerType))
                    end foreach
                finally
                    Stmt:free()
                end try,
                dataSourcesTableCache := Cache
            else
                Cache = dataSourcesTableCache
            end if
        catch TraceID do
            exception::continue_unknown(TraceID)
        finally
            cs:leave()
        end try.

class predicates
    tryGetDataSource : (odbcConnection, integer DataSourceID) -> dataSource DataSource determ.
clauses
    tryGetDataSource(ODBCConnection, Id) = DataSource :-
        Cache = getDataSourcesCache(ODBCConnection),
        DataSource = Cache:tryGet(Id).

clauses
    getDataSource(ODBCConnection, Id) = DataSource :-
        DataSource = tryGetDataSource(ODBCConnection, Id)
        orelse
        exception::raise_definiteUser(string::format("Unknown DataSource ID: %", Id)).

clauses
    getDataSourceInfo(ODBCConnection, Id) = DataSourceInfo :-
        if DataSourceInfo = dataSourcesInfoCache:tryGet(Id) then
        else
            DataSourceConnection = getConnection(ODBCConnection, Id),
            try
                LongFieldSize = DataSourceConnection:longFieldSize,
                SQLServerType = dbmanagement::getServerType(DataSourceConnection),
                DataSourceInfo = tuple(LongFieldSize, SQLServerType),
                dataSourcesInfoCache:set(Id, DataSourceInfo)
            catch TraceId do
                exception::continue_unknown(TraceId)
            finally
                DataSourceConnection:disconnect()
            end try
        end if.

clauses
    tryGetNameByID(ODBCConnection, ID) = Name :-
        tuple(Name, _, _, _, _, _, _, _) = tryGetDataSource(ODBCConnection, Id).

clauses
    getNameByID(ODBCConnection, ID) = Name :-
        tuple(Name, _, _, _, _, _, _, _) = tryGetDataSource(ODBCConnection, Id)
        orelse
        exception::raise_definiteUser(string::format("Unknown DataSource ID: %", Id)).

clauses
    tryGetIDByName(ODBCConnection, Name) = ID :-
        tuple(Id, tuple(Name, _, _, _, _, _, _, _)) in getDataSourcesCache(ODBCConnection),
        !.

clauses
    tryGetServerTypeByID(DataSourceID) = ServerType :-
        tuple(_, _, _, _, _, _, _, ServerType) = dataSourcesTableCache:tryGet(DataSourceID),
        !.

%=====================================================================================================
% Entity Model Cache handling
%=====================================================================================================
class facts
    entityModelCache : mapM{integer DataSourceId, entityModel Model} := erroneous.
    cs_entitymodelCache : criticalSection := criticalSection::new() [immediate].

class predicates
    clearEntityModelCache : (odbcConnection ODBCConnection).
clauses
    clearEntityModelCache(_) :-
        entityModelCache := erroneous.

constants
    sql_GetEntityModels : string = "SELECT dataSourceId, data FROM wwEntityModel".

class predicates
    getEntityModelCache : (odbcConnection ODBCConnection) -> mapM{integer DataSourceId, entityModel Model}.
clauses
    getEntityModelCache(ODBCConnection) = Cache :-
        DataSourcesCache = getDataSourcesCache(ODBCConnection),
        cs_entitymodelCache:enter(),
        try
            if isErroneous(entityModelCache) then
                Cache = mapM_redBlack::new(),
                Stmt = ODBCConnection:execDirect(sql_GetEntityModels),
                try
                    if oracle = getServerType(ODBCConnection) then
                        Stmt:bindCol_string(2, 102400)
                    end if,
                    foreach Stmt:fetch_nd() do
                        DataSourceID = Stmt:getColumnValue_integer(1),
                        Data = Stmt:getColumnValue_string(2),
                        EntityModel = entityModel::newByString(DataSourceID, Data),
                        if not(isErroneous(addPredefEntities)) and some(CallBack) = addPredefEntities and
                            tuple(DataSourceId, tuple(DataSourceName, _, _, _, _, _, _, _)) in DataSourcesCache
                        then
                            CallBack(DataSourceName, EntityModel)
                        end if,
                        Cache:set(DataSourceID, EntityModel)
                    end foreach,
                    entityModelCache := Cache
                catch TraceId do
                    exception::continue_unknown(TraceId)
                finally
                    Stmt:free()
                end try
            else
                Cache = entityModelCache
            end if
        finally
            cs_entitymodelCache:leave()
        end try.

class predicates
    tryGetEntityModel : (odbcConnection ODBCConnection, integer DataSourceId) -> entityModel Model determ.
clauses
    tryGetEntityModel(ODBCConnection, DataSourceId) = EntityModel :-
        EntityModelCache = getEntityModelCache(ODBCConnection),
        EntityModel = EntityModelCache:tryGet(DataSourceID).

clauses
    getEntityModel(ODBCConnection, DataSourceID) = EntityModel :-
        if EntityModel = tryGetEntityModel(ODBCConnection, DataSourceID) then
        else
            exception::raise_DefiniteUser(string::format("Unknown DataSource ID: %", DataSourceID))
        end if.

clauses
    getEntityModelFromDB(ODBCConnection, DataSourceID) = EntityModel :-
        clearEntityModelCache(ODBCConnection),
        if EntityModel = tryGetEntityModel(ODBCConnection, DataSourceID) then
        else
            exception::raise_DefiniteUser(string::format("Unknown DataSource ID: %", DataSourceID))
        end if.

clauses
    getEntityModelNoValidation(ODBCConnection, DataSourceID) = EntityModel :-
        EntityModel = tryGetEntityModel(ODBCConnection, DataSourceID)
        orelse
        exception::raise_DefiniteUser(string::format("Unknown DataSource ID: %", DataSourceID)).

clauses
    tryGetEntityModelNoValidation(ODBCConnection, DataSourceID) = EntityModel :-
        EntityModel = tryGetEntityModel(ODBCConnection, DataSourceID).

clauses
    getEntityModelByName(ODBCConnection, DataSourceName) = EntityModel :-
        Cache = getDataSourcesCache(ODBCConnection),
        if tuple(DataSourceId, tuple(DataSourceName, _, _, _, _, _, _, _)) in Cache
            orelse % get the first datasource as default if no datasourvce named default exists
            string::equalIgnoreCase("Default", DataSourceName) and
            tuple(DataSourceId, tuple(_, _, _, _, _, _, _, _)) in Cache
        then
            EntityModel = getEntityModel(ODBCConnection, DataSourceId)
        else
            exception::raise_DefiniteUser(string::format("Unknown DataSource Name %", DataSourceName))
        end if.

%=====================================================================================================
% Handle DB updating
%=====================================================================================================
class predicates
    notifyTableUpdates : (odbcConnection).
clauses
    notifyTableUpdates(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataSources),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwEntityModel).

%=====================================================================================================
% create
%=====================================================================================================
constants
    sql_CreateDataSource : string = "INSERT INTO wwDataSources (Name,ConnectionString,TimeZone,analyzeOnStartup, serverType) VALUES (?,?,?,?,?)".
    sql_CreateDataSourceSystemVersioned : string =
        "INSERT INTO wwDataSources (Name,ConnectionString,TimeZone,analyzeOnStartup, serverType, SysUser) VALUES (?,?,?,?,?,?)".
    sql_CreateEntityModel : string = "INSERT INTO wwEntityModel (dataSourceId,data,dateSaved,updatedBy) VALUES (?,?,?,?)".
    sql_CreateEntityModelSystemVersioned : string = "INSERT INTO wwEntityModel (dataSourceId,data,dateSaved,updatedBy,SysUser) VALUES (?,?,?,?,?)".

clauses
    create(ODBCConnection, Name, ConnectionString, IANATimeZone, AnalyzeOnStartup, SkipNullableError, SkipNotUniqueError, ServerType, User) =
            DataSourceID :-
        checkNameLength(Name),
        try
            TZ =
                if DBTZ = timeZones::tryGetWindowsTZNameFromIANATZName(IANATimeZone) then
                    string::concat(DBTZ, "#", IANATimeZone)
                else
                    string::concat("UTC#", defaultTZ)
                end if,
            ConnectionStringNorm =
                if getServerType(ODBCConnection) = ms_sql then ConnectionString elseif ConnectionString = "" then " " else ConnectionString end if,
            Flags =
                analyzeOnStartup * tools::bool2unsigned(AnalyzeOnStartup) + skipNullError * tools::bool2unsigned(SkipNullableError)
                    + skipNotUniqueError * tools::bool2unsigned(SkipNotUniqueError),
            if dataSources::isSysUserExists(ODBCConnection, "wwDataSources") then
                ODBCConnection:execCommand(sql_CreateDataSourceSystemVersioned,
                    [
                        string(Name),
                        string(ConnectionStringNorm),
                        string(TZ),
                        integer(convert(integer, Flags)),
                        integer(uncheckedConvert(integer, ServerType)),
                        integer(User)
                    ])
            else
                ODBCConnection:execCommand(sql_CreateDataSource,
                    [
                        string(Name),
                        string(ConnectionStringNorm),
                        string(TZ),
                        integer(convert(integer, Flags)),
                        integer(uncheckedConvert(integer, ServerType))
                    ])
            end if,
            DataSourceID = dbUtils::getIdentityValue(ODBCConnection, "wwDataSources"),
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            if dataSources::isSysUserExists(ODBCConnection, "wwEntityModel") then
                ODBCConnection:execCommand(sql_CreateEntityModelSystemVersioned,
                    [integer(DataSourceID), string("{\"EntityList\":[]}"), gmtTimeValue(Now), integer(User), integer(User)])
            else
                ODBCConnection:execCommand(sql_CreateEntityModel,
                    [integer(DataSourceID), string("{\"EntityList\":[]}"), gmtTimeValue(Now), integer(User)])
            end if,
            PermissionID =
                dataPermissions::insertDataPermissionDefList(ODBCConnection, DataSourceID, [""], "ReadAccess", dataPermissions::readPermission,
                    some([]), User),
            dataPermissions::setUsersForDataPermission(ODBCConnection, PermissionID, [-1], [], User)
        catch TraceId do
            exception::continue_DefiniteUser(TraceId, string::format("Could not create DataSource: %", Name))
        end try,
        clearDataSourcesCache(ODBCConnection),
        notifyTableUpdates(ODBCConnection).

%=====================================================================================================
% update
%=====================================================================================================
constants
    sql_Update : string = "UPDATE wwDataSources SET Name=?,ConnectionString=?,TimeZone=?, analyzeOnStartup=?, serverType=? WHERE Id=?".
    sql_UpdateSystemVersioned : string =
        "UPDATE wwDataSources SET Name=?,ConnectionString=?,TimeZone=?, analyzeOnStartup=?, serverType=?, SysUser=? WHERE Id=?".

clauses
    update(ODBCConnection, DataSourceID, Name, ConnectionString, IANATimeZone, AnalyzeOnStartup, SkipNullableError, SkipNotUniqueError, ServerType,
            User) :-
        try
            TZ =
                if DBTZ = timeZones::tryGetWindowsTZNameFromIANATZName(IANATimeZone) then
                    string::concat(DBTZ, "#", IANATimeZone)
                else
                    string::concat("UTC#", defaultTZ)
                end if,
            ConnectionStringNorm =
                if getServerType(ODBCConnection) = ms_sql then ConnectionString elseif ConnectionString = "" then " " else ConnectionString end if,
            Flags =
                analyzeOnStartup * tools::bool2unsigned(AnalyzeOnStartup) + skipNullError * tools::bool2unsigned(SkipNullableError)
                    + skipNotUniqueError * tools::bool2unsigned(SkipNotUniqueError),
            if dataSources::isSysUserExists(ODBCConnection, "wwDataSources") then
                Stmt =
                    ODBCConnection:execDirect(sql_UpdateSystemVersioned,
                        [
                            string(Name),
                            string(ConnectionStringNorm),
                            string(TZ),
                            integer(convert(integer, Flags)),
                            integer(uncheckedConvert(integer, ServerType)),
                            integer(User),
                            integer(DataSourceID)
                        ])
            else
                Stmt =
                    ODBCConnection:execDirect(sql_Update,
                        [
                            string(Name),
                            string(ConnectionStringNorm),
                            string(TZ),
                            integer(convert(integer, Flags)),
                            integer(uncheckedConvert(integer, ServerType)),
                            integer(DataSourceID)
                        ])
            end if,
            try
                dbUtils::checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch TraceId do
            exception::continue_DefiniteUser(TraceId, string::format("Could not update DataSource: %", Name))
        end try,
        clearDataSourcesCache(ODBCConnection),
        cache::clearCache(DataSourceID),
        notifyTableUpdates(ODBCConnection).

%=====================================================================================================
% delete
%=====================================================================================================
constants
    sql_DeleteDataSource : string = "DELETE FROM wwDataSources WHERE Id=?".
    sql_DeleteEntityModel : string = "DELETE FROM wwEntityModel WHERE dataSourceId=?".
    sql_DeleteEntityModelDiagram : string = "DELETE FROM wwEntityModelDiagram WHERE dataSourceId=?".
    sql_DeleteDataPermissionDef : string = "DELETE FROM wwDataPermissionsDef WHERE dataSourceId=?".
    sql_DeleteDataPermissions : string =
        "DELETE FROM wwDataPermissions where dataPermissionID in (select id from wwDataPermissionsDef where dataSourceId=?)".

clauses
    delete(ODBCConnection, DataSourceID) :-
        if DataSourceID = 1 then
            serviceException::userError("It is not allowed to delete the Default DataSource")
        end if,
        try
            Stmt5 = ODBCConnection:execDirect(sql_DeleteDataPermissions, [integer(DataSourceID)]),
            Stmt5:free(),
            Stmt4 = ODBCConnection:execDirect(sql_DeleteDataPermissionDef, [integer(DataSourceID)]),
            Stmt4:free(),
            Stmt3 = ODBCConnection:execDirect(sql_DeleteEntityModelDiagram, [integer(DataSourceID)]),
            Stmt3:free(),
            Stmt2 = ODBCConnection:execDirect(sql_DeleteEntityModel, [integer(DataSourceID)]),
            dbUtils::checkOneRowModified(Stmt2),
            Stmt2:free(),
            Stmt1 = ODBCConnection:execDirect(sql_DeleteDataSource, [integer(DataSourceID)]),
            dbUtils::checkOneRowModified(Stmt1),
            Stmt1:free()
        catch TraceId do
            ErrorMessage = exceptionDump::dumpToString(TraceId),
            exception::continue_DefiniteUser(TraceId, string::format("Could not delete DataSource: %, %", DataSourceID, ErrorMessage))
        end try,
        clearDataSourcesCache(ODBCConnection),
        notifyTableUpdates(ODBCConnection).

%=====================================================================================================
% Save Entity model to DB, called from ENTITYMODEL.PRO
%=====================================================================================================
constants
    sql_SaveEntityModel : string = "UPDATE wwEntityModel SET data=?,dateSaved=?,updatedBy=? WHERE dataSourceId=?".
    sql_SaveEntityModelSystemVersioned : string = "UPDATE wwEntityModel data=?,dateSaved=?,updatedBy=?,SysUser=? WHERE dataSourceId=?".

clauses
    saveEntityModel(ODBCConnection, DatasourceID, EntityModel, Diagrams, User) :-
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        if dataSources::isSysUserExists(ODBCConnection, "wwEntityModel") then
            ODBCConnection:execCommand(sql_SaveEntityModelSystemVersioned,
                [string(EntityModel:asString()), gmtTimeValue(Now), integer(User), integer(User), integer(DatasourceID)])
        else
            ODBCConnection:execCommand(sql_SaveEntityModel, [string(EntityModel:asString()), gmtTimeValue(Now), integer(User), integer(DatasourceID)])
        end if,
        if Diagrams <> [] then
            foreach o(Diagram) in Diagrams do
                DiagramName = Diagram:get_string("Name"),
                DiagramList = Diagram:get_Array("Diagram"),
                DiagramString = json::asString(a(DiagramList)),
                if _ = tryGetEntityModelDiagram(ODBCConnection, DataSourceID, DiagramName) then
                    updateEntityModelDiagram(ODBCConnection, DataSourceID, DiagramString, DiagramName, User)
                else
                    createEntityModelDiagram(ODBCConnection, DataSourceID, DiagramString, DiagramName, User)
                end if
            end foreach
        end if,
        cache::clearCache(DatasourceID),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwEntityModel).

%=====================================================================================================
% getNames
%=====================================================================================================
clauses
    getNames(ODBCConnection) =
        [ tuple(DataSourceID, Name) || tuple(DataSourceID, tuple(Name, _, _, _, _, _, _, _)) in getDataSourcesCache(ODBCConnection) ].

%=====================================================================================================
% getAll
%=====================================================================================================
clauses
    getAll(ODBCConnection) =
        [ tuple(DataSourceID, Name, DBConnectionString, IANATZ, AnalyzeOnStartup, SkipNullError, SkipNotUniqueError, ServerType) ||
            tuple(DataSourceID,
                    tuple(Name, _, DBConnectionString, tuple(_TimeZone, IANATZ), AnalyzeOnStartup, SkipNullError, SkipNotUniqueError, ServerType)) in
                getDataSourcesCache(ODBCConnection)
        ].

%=====================================================================================================
% getConnection
% Handle timeouts explicitly because the predicate can be called many times in tight loops
%=====================================================================================================
constants
    hundredNanosecs = 10 ^ 7.
    howOftenToCheckForInvalidCOnnections : unsigned64 = hundredNanosecs * 20.

clauses
    getConnection(ODBCConnection, Id) = DataSourceConnection :-
        tuple(Name, ConnectionString, _, tuple(TimeZone, _), _, _, _, _) = getDataSource(ODBCConnection, Id),
        if TimeToTryAgain = invalidDataSources:tryGet(Id) then
            if TimeToTryAgain < time::getCurrentGmtTimeValue() then
                invalidDataSources:removeKey(Id)
            else
                exception::raise_DefiniteUser(string::format("DataSource % is still unaccessible", Name))
            end if
        end if,
        if ConnectionString = "" then
            exception::raise_DefiniteUser("The DataSource is missing Connection string")
        else
            try
                DataSourceConnection = dbmanagement::getODBCConnectionForDataSource(ConnectionString, TimeZone),
                ServerType = dbmanagement::getServerType(DataSourceConnection),
                if oracle = ServerType and Collation = collations:tryGet(Name) then
                    DataSourceConnection:execCommand(string::format("ALTER SESSION SET NLS_SORT=%", Collation)),
                    DataSourceConnection:execCommand("ALTER SESSION SET NLS_COMP = LINGUISTIC")
                end if
            catch TraceID do
                if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                    string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
                then
                    log::write(log::error, NativeMessage)
                end if,
                invalidDataSources:set(Id, time::getCurrentGmtTimeValue() + howOftenToCheckForInvalidCOnnections),
                exception::continue_definiteUser(TraceId, string::format("Could not open Datasource: %", Name))
            end try
        end if.

clauses
    tryGetConnection(ODBCConnection, Id) = DataSourceConnection :-
        try
            DataSourceConnection = getConnection(ODBCConnection, Id)
        catch _ do
            fail
        end try.

%=====================================================================================================
% Listeners handling for Entity Rename and Delete across multiple Entitymodel Objects
%=====================================================================================================
class facts
    renameListener_db : (entityRenameListener).
    deleteListener_db : (entityDeleteListener).

clauses
    addAQLRenameListener(P) :-
        assert(renameListener_db(P)).

clauses
    addEntityDeleteListener(P) :-
        assert(deleteListener_db(P)).

clauses
    notifyAQLRename(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewName, AttributeRenameList) :-
        foreach renameListener_db(Listener) do
            Listener(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewName, AttributeRenameList)
        end foreach.

clauses
    notifyEntityDelete(ODBCConnection, DataSourceId, Entity) :-
        foreach deleteListener_db(Listener) do
            Listener(ODBCConnection, DataSourceId, Entity)
        end foreach.

%=====================================================================================================
%=====================================================================================================
% Import and Export
%=====================================================================================================
%=====================================================================================================
clauses
    exportEntityModels(OdbcConnection, DataSourceIDList) = a(JSONLIST) :-
        Cache = getDataSourcesCache(OdbcConnection),
        ImportList = if DataSourceIDList = [] then [ ID || tuple(Id, _) in Cache ] else DataSourceIDList end if,
        JSONList =
            [ o(Object) ||
                DataSourceID in ImportList,
                if tuple(DataSourceId,
                            tuple(Name, _, _ConnectionString, tuple(_TimeZone, IANATimeZone), AnalyzeOnStartup, SkipNullableError,
                                SKipNotUniqueError, ServerType)) in
                        Cache
                then
                    EntityModel = getEntityModel(ODBCConnection, DataSourceId),
                    Object = jsonObject::new(),
                    Object:set_string("Name", Name),
                    /* We do not export connection string since it should be defined in config.txt
                    ConnStr = if ConnectionString = "" then getDataSourceConnectionString(Name) else ConnectionString end if,
                    Object:set_string("ConnectionString", ConnStr),
                    */
                    TZ = string::trim(IANATimeZone),
                    TimeZone = if TZ = "" then defaultTZ else TZ end if,
                    Object:set_string("TimeZone", TimeZone),
                    Object:set_boolean("AnalyzeOnStartup", AnalyzeOnStartup),
                    Object:set_boolean("skipNullableError", SkipNullableError),
                    Object:set_boolean("skipNotUniqueError", SKipNotUniqueError),
                    ServerTypeAsInt = if ServerType = ms_sql then 2 else 1 end if,
                    Object:set_integer("ServerType", ServerTypeAsInt),
                    Object:set_object("EntityModel", EntityModel:getEntityModelAsJSON(true)),
                    DiagramNames = getEntityModelDiagramNames(ODBCConnection, DataSourceID),
                    if DiagramNames <> [] then
                        ListOfDiagrams =
                            [ o(DiagramObject) ||
                                DiagramObject = jsonObject::new(),
                                foreach DiagramName in DiagramNames do
                                    if Diagram = tryGetEntityModelDiagram(ODBCConnection, DataSourceID, DiagramName) and
                                        a(A) = json::fromString(Diagram)
                                    then
                                        DiagramObject:set_array("Diagram", A),
                                        DiagramObject:set_string("Name", DiagramName)
                                    end if
                                end foreach
                            ],
                        if ListOfDiagrams <> [] then
                            Object:set_array("Diagrams", ListOfDiagrams)
                        end if
                    end if
                else
                    exception::raise_DefiniteUser(string::format("Invalid Datasource: %", DataSourceID))
                end if
            ].

clauses
    importEntityModels(OdbcConnection, ImportAsJSON, User, Override, DataSourceIDs) = Messages :-
        Messages = setM_redBlack::new(),
        try
            if a(List) = ImportAsJSON then
                foreach V in List do
                    if V = o(O) then
                        if Name = O:tryGet_string("Name") and EntityModelAsJSON = O:tryGet_object("EntityModel") then
                            ConnectionString = O:get_string_default("ConnectionString", ""),
                            TimeZone = O:get_string_default("TimeZone", defaultTZ),
                            AnalyzeOnStartup = O:get_boolean_default("AnalyzeOnStartup", true),
                            SkipNullableError = O:get_boolean_default("skipNullableError", false),
                            SkipNotUniqueError = O:get_boolean_default("skipNotUniqueError", false),
                            if ServerTypeAsInt = O:tryGet_integer("ServerType") then
                                ServerType = if ServerTypeAsInt = 2 then ms_sql else oracle end if
                            elseif ConnectionString = "" then
                                exception::raise_DefiniteUser("Export file should specify ServerType (1 for Oracle, 2 for MSSQL)")
                            else
                                ODBCConnectionDataSource = dbmanagement::getODBCConnectionForDataSource(ConnectionString, ""),
                                ServerType = getServerType(ODBCConnectionDataSource),
                                ODBCConnectionDataSource:disconnect()
                            end if,
                            Diagram = if D = O:tryGet_array("Diagrams") then D else [] end if,
                            tuple(Error, Msg) =
                                importEntityModel(ODBCConnection, Name, ConnectionString, TimeZone, AnalyzeOnStartup, SkipNullableError,
                                    SkipNotUniqueError, ServerType, EntityModelAsJSON, Diagram, User, Override, DataSourceIDs),
                            Messages:insert(tuple(Error, Msg))
                        else
                            exception::raise_DefiniteUser("Invalid format for Entity Model Import")
                        end if
                    else
                        exception::raise_DefiniteUser("Invalid format for Entity Model Import")
                    end if
                end foreach
            else
                exception::raise_DefiniteUser("Invalid format for Entity Model Import")
            end if
        catch TraceId do
            exception::continue_unknown(TraceId)
        finally
            clearDataSourcesCache(ODBCConnection)
        end try.

class predicates
    importEntityModel : (odbcConnection ODBCConnection, string Name, string ConnectionString, string TimeZone, boolean AnalyzeOnStartup,
        boolean SkipNullableError, boolean SkipNotUniqueError, dbManagement::sqlServerType ServerType, jsonObject EntityModel, jsonValue* Diagrams,
        integer User, boolean Override, setM{integer} DataSourceIDs) -> tuple{boolean Error, string Msg}.
clauses
    importEntityModel(ODBCConnection, Name, NewConnectionString, NewTimeZone, NewAnalyzeOnStartup, NewSkipNullableError, NewSkipNotUniqueError,
            NewServerType, EntityModel, Diagrams, User, Override, DataSourceIDs) = tuple(Error, Msg) :-
        DataSourcesCache = getDataSourcesCache(OdbcConnection),
        ExistingUser = if User = userStore::systemUser then userStore::user_administrator else User end if,
        if tuple(DataSourceId,
                    tuple(Name, _, OldConnectionString, tuple(_OldTimeZone, _), OldAnalyzeOnStartup, OldSkipNullableError, OldSkipNotUniqueError,
                        OldServerType)) in
                DataSourcesCache
        then
            if true = Override then
                ConnectionString = if OldConnectionString >< "" then OldConnectionString else NewConnectionString end if,
                TimeZone = NewTimeZone,
                update(ODBCConnection, DataSourceID, Name, ConnectionString, TimeZone, OldAnalyzeOnStartup, OldSkipNullableError,
                    OldSkipNotUniqueError, OldServerType, ExistingUser),
                S = outputStream_string::new(),
                if not(validateDBInConnectionString(ODBCConnection, ConnectionString, Name, S, false, true)) then
                    Error = false,
                    Msg = string::format("Entity model '%s' updated (%s)", Name, S:getString())
                else
                    Error = false,
                    Msg = string::format("Entity model '%s' updated", Name)
                end if
            else
                Error = true,
                Msg = string::format("Entity model '%s' already exists", Name)
            end if
        else
            DatasourceID =
                create(ODBCConnection, Name, NewConnectionString, NewTimeZone, NewAnalyzeOnStartup, NewSkipNullableError, NewSkipNotUniqueError,
                    NewServerType, ExistingUser),
            Error = false,
            Msg = string::format("Entity model '%s' created", Name)
        end if,
        DataSourceIDs:insert(DatasourceID),
        saveEntityModel(ODBCConnection, DatasourceID, EntityModel, Diagrams, ExistingUser).

%=====================================================================================================
% validateAndAnalyzeAll Entitymodel and references to these
%=====================================================================================================
class facts
    validationResponder_db : (validationResponder).

clauses
    addAQLvalidationResponder(P) :-
        assert(validationResponder_db(P)).

%=====================================================================================================
% validate And Analyze All
%=====================================================================================================
constants
    sql_GetDBCompatibilityLevel : string = "SELECT compatibility_level FROM sys.databases WHERE name=?".

clauses
    validateAllDataSources(ODBCConnection, ValidateWorkspaces, ValidateOnlyIfAnalyzeOnStartup) = ValidateResult :-
        S = outputStream_string::new(),
        DataSources = getDataSourcesCache(ODBCConnection),
        foreach tuple(_, tuple(DSName, ConnectionString, _, _, _, _, _, _)) in DataSources do
            if _ = string::search(ConnectionString, "{SQL Server}") then
                log::writef(log::warn, "{ODBC Driver 11 for SQL Server} or Later must be used for '%' data source instead of {SQL Server}", DSName)
            end if,
            StopService = if ValidateWorkspaces = true then false else true end if,
            if validateDBInConnectionString(ODBCConnection, ConnectionString, DSName, S, StopService) then
                succeed
            end if
        end foreach,
        DataSourceIDList =
            if ValidateOnlyIfAnalyzeOnStartup = true then
                [ DSID || tuple(DSID, tuple(_, _, _, _, true, _SkipNullError, _SkipNotUnique, _)) in DataSources ]
            else
                [ DSID || tuple(DSID, tuple(_, _, _, _, _, _, _, _)) in DataSources ]
            end if,
        foreach tuple(_DataSourceID, tuple(DataSourceName, _ConnectionString, DBConnectionString, _, _, _, _, _)) in DataSources do
            if _ConfigConnectionString = configDataSource:tryGet(DataSourceName) and DBConnectionString <> "" then
                Warning =
                    string::format("   Warning: Connection string for data source '%s' is defined both in config file and in the database",
                        DataSourceName),
                log::write(log::warn, Warning)
            end if
        end foreach,
        foreach DataSourceId in DataSourceIdList do
            DataSourceName = dataSources::getNameByID(ODBCConnection, DataSourceId),
            log::writef(log::debug, "   Validate dataSource '%s'", DataSourceName),
            EntityModel = getEntityModelNoValidation(ODBCConnection, DataSourceId),
            S:write(EntityModel:validate(ODBCConnection))
        end foreach,
        if ValidateWorkspaces = true then
            foreach validationResponder_db(P) do
                try
                    S:write(P(ODBCConnection))
                catch TraceId do
                    exception::continue_unknown(TraceId, "Internal Error during validation")
                end try
            end foreach
        end if,
        ValidateResult = S:getString().

%=====================================================================================================
% validateConnectionString - just try to open, and fetch servertype
%=====================================================================================================
clauses
    validateConnectionString(ConnectionString, DataSourceName) :-
        ConnectionStrNorm = if ConnectionString >< "" then ConnectionString else getDataSourceConnectionString(DataSourceName) end if,
        DataSourceConnection = dbmanagement::getODBCConnectionForDataSource(ConnectionStrNorm, ""),
        try
            _ = dbmanagement::getServerType(DataSourceConnection),
            if not(validateDBInConnectionString(DataSourceConnection, ConnectionStrNorm, DataSourceName, outputStream_string::new(), false, true))
            then
                exception::raise_definiteUser("DB compatibility level < 130")
            end if
        catch _TraceId do
            exception::raise_definiteUser("Can not connect to DataSource")
        finally
            DataSourceConnection:disconnect()
        end try.

%=====================================================================================================
% validateDBInConnectionString - check DB compatibility level
%=====================================================================================================
clauses
    validateDBInConnectionString(ODBCConnection, ConnectionString, DataSourceName, S, StopService, Fail) :-
        if getServerType(ODBCConnection) = ms_sql then
            if DBName = getDbName(ConnectionString) then
                Stmt = ODBCConnection:execDirect(sql_GetDBCompatibilityLevel, [string(DBName)]),
                try
                    if Stmt:fetch() then
                        CompatibilityLevel = Stmt:getColumnValue_integer(1),
                        % Compatibility level for ms_sql DB must be >= 130 for OpenJson to work
                        if CompatibilityLevel < 130 then
                            Error =
                                string::format(
                                    "Database %s (%s data source) has compatibility level < 130. Talk to your administrator about upgrade", DBName,
                                    DataSourceName),
                            % if running on startup, stop service
                            S:write("\nWARNING: ", Error),
                            if StopService = true then
                                log::write(log::warn, Error)
                                % Do not stop service! windowsAPI::exitProcess(1)
                            elseif Fail = true then
                                fail
                            end if
                        end if
                    end if
                finally
                    Stmt:free()
                end try
            end if
        end if.

%=====================================================================================================
% Validate Entitymodel for DataSource
%=====================================================================================================
clauses
    validateDataSource(ODBCConnection, DataSourceId) = ValidateResult :-
        S = outputStream_string::new(),
        DataSourceName = tryGetNameByID(ODBCConnection, DataSourceID) otherwise "",
        try
            EntityModel = getEntityModelNoValidation(ODBCConnection, DataSourceId),
            S:write(EntityModel:validate(ODBCConnection)),
            DataSources = getDataSourcesCache(ODBCConnection),
            if tuple(_, tuple(DataSourceName, ConnectionString, _, _, _, _, _, _)) in DataSources and
                validateDBInConnectionString(ODBCConnection, ConnectionString, DataSourceName, S, false)
            then
            end if
        catch _ do
            S:write("\nERROR: Problem validating Data Source: ", DataSourceName)
        end try,
        ValidateResult = S:getString().

%=====================================================================================================
% Validate And analyze EntityModels
%=====================================================================================================
clauses
    analyzeDataSources(ODBCConnection, DataSourceIDs, User) :-
        foreach DataSourceID in DataSourceIDs do
            EntityModel = getEntityModel(ODBCConnection, DataSourceId),
            SaveNeeded = EntityModel:analyze(ODBCConnection),
            if SaveNeeded = true then
                EntityModelAsJSON = EntityModel:getEntityModelAsJSON(),
                saveEntityModel(ODBCConnection, DataSourceID, EntityModelAsJSON, [], User)
            end if
        end foreach.

%=====================================================================================================
%=====================================================================================================
% Entity Model Diagram Support
%=====================================================================================================
%=====================================================================================================
constants
    sql_GetEntityModelDiagramLayout : string = "SELECT layoutData FROM wwEntityModelDiagram WHERE dataSourceId=? AND Name=?".
    sql_CreateEntityModelDiagramLayout : string = "INSERT INTO wwEntityModelDiagram(dataSourceId,layoutData,Name) VALUES (?,?,?)".
    sql_CreateEntityModelDiagramLayoutSystemVersioned : string =
        "INSERT INTO wwEntityModelDiagram(dataSourceId,layoutData,Name,SysUser) VALUES (?,?,?,?)".
    sql_UpdateEntityModelDiagramLayout : string = "UPDATE wwEntityModelDiagram SET layoutData=? WHERE dataSourceId=? AND Name=?".
    sql_UpdateEntityModelDiagramLayoutSystemVersioned : string =
        "UPDATE wwEntityModelDiagram SET layoutData=?, SysUser=? WHERE dataSourceId=? AND Name=?".
    sql_DeleteEntityModelDiagramLayout : string = "DELETE wwEntityModelDiagram WHERE dataSourceId=? AND Name=?".
    sql_GetEntityModelDiagramNames : string = "SELECT name FROM wwEntityModelDiagram WHERE dataSourceId=?".

clauses
    getEntityModelDiagramNames(ODBCConnection, DataSourceID) = Names :-
        Stmt = ODBCConnection:execDirect(sql_GetEntityModelDiagramNames, [integer(DataSourceID)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            Names =
                [ Name ||
                    Stmt:fetch_nd(),
                    Name = Stmt:getColumnValue_string(1)
                ]
        finally
            Stmt:free()
        end try.

clauses
    tryGetEntityModelDiagram(ODBCConnection, DataSourceID, Name) = LayoutJson :-
        Stmt = ODBCConnection:execDirect(sql_GetEntityModelDiagramLayout, [integer(DataSourceID), string(Name)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            if Stmt:fetch() then
                LayoutJson = Stmt:getColumnValue_string(1)
            else
                fail
            end if
        finally
            Stmt:free()
        end try.

    createEntityModelDiagram(ODBCConnection, DataSourceID, LayoutJson, Name, CurrentUser) :-
        try
            Stmt =
                if dataSources::isSysUserExists(ODBCConnection, "wwEntityModelDiagram") then
                    ODBCConnection:execDirect(sql_CreateEntityModelDiagramLayoutSystemVersioned,
                        [integer(DataSourceID), string(LayoutJson), string(Name), integer(CurrentUser)])
                else
                    ODBCConnection:execDirect(sql_CreateEntityModelDiagramLayout, [integer(DataSourceID), string(LayoutJson), string(Name)])
                end if,
            Stmt:free()
        catch TraceId do
            exception::continue_DefiniteUser(TraceId, string::format("Could not create EntityModelDiagram for DataSource#: %", DataSourceID))
        end try.

    updateEntityModelDiagram(ODBCConnection, DataSourceID, LayoutJson, Name, CurrentUser) :-
        try
            Stmt =
                if dataSources::isSysUserExists(ODBCConnection, "wwEntityModelDiagram") then
                    ODBCConnection:execDirect(sql_UpdateEntityModelDiagramLayoutSystemVersioned,
                        [string(LayoutJson), integer(CurrentUser), integer(DataSourceID), string(Name)])
                else
                    ODBCConnection:execDirect(sql_UpdateEntityModelDiagramLayout, [string(LayoutJson), integer(DataSourceID), string(Name)])
                end if,
            try
                dbUtils::checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch TraceId do
            exception::continue_DefiniteUser(TraceId, string::format("Could not update EntityModelDiagram for DataSource: %", DataSourceID))
        end try.

    deleteEntityModelDiagram(ODBCConnection, DataSourceID, Name) :-
        try
            Stmt = ODBCConnection:execDirect(sql_DeleteEntityModelDiagramLayout, [integer(DataSourceID), string(Name)]),
            try
                dbUtils::checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch TraceId do
            exception::continue_DefiniteUser(TraceId, string::format("Could not delete EntityModelDiagram for DataSource: %", DataSourceID))
        end try.

clauses
    getIANATZName(ODBCConnection, DataSourceID) = IANATZName :-
        tuple(_, _, _, tuple(_DBTZName, IANATZName), _, _, _, _) = getDataSource(ODBCConnection, DataSourceID).

clauses
    isSysUserExists(ODBCConnection, EntityName) :-
        EM = dataSources::getEntityModelByName(ODBCConnection, "Default"),
        _ = EM:tryGetAttribute(EntityName, "SysUser").

end implement dataSources
