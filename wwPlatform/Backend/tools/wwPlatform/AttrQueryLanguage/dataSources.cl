% Copyright PDC

namespace wwPlatform

class dataSources
    open core, json, dbManagement

domains
    addPredefEntitiesPred = predicate{string DataSourcename, entitymodel}.
    addPredefEntities = optional{addPredefEntitiesPred}.

predicates
    init : (odbcConnection ODBCConnection, addPredefEntities CallBack).
    initForSQLTests : (odbcConnection ODBCConnection).
    addConfigDatasource : (string Name, string ConnectionString).
    addConfigCollation : (string Name, string Collation).
    getDataSourceConnectionString : (string Name) -> string ConnectionString.
    validateConnectionString : (string ConnectionString, string DataSourceName).
    validateDBInConnectionString : (odbcConnection ODBCConnection, string ConnectionString, string DataSourceName, outputStream_string S,
        boolean StopService, boolean Fail = false) determ.

% Support to the backend
predicates
    getConnection : (odbcConnection ODBCConnection, integer DataSourceID) -> odbcConnection ODBCConnection.
    tryGetConnection : (odbcConnection ODBCConnection, integer DataSourceID) -> odbcConnection ODBCConnection determ.

domains
    dataSourceInfo = tuple{integer LongFieldSize, dbmanagement::sqlServerType}.

predicates
    getDataSourceInfo : (odbcConnection, integer DataSourceID) -> dataSourceInfo DataSourceInfo.

% Support to the Front end service for maintaining the data sources
predicates
    create : (odbcConnection ODBCConnection, string Name, string ConnectionString, string TimeZone, boolean AnalyzeOnStartup,
        boolean SkipNullableError, boolean SkipNotUniqueError, dbmanagement::sqlServerType ServerType, integer CurrentUser) -> integer Id.
    update : (odbcConnection ODBCConnection, integer DataSourceID, string Name, string ConnectionString, string TimeZone, boolean AnalyzeOnStartup,
        boolean SkipNullableError, boolean SkipNotUniqueError, dbmanagement::sqlServerType, integer CurrentUser).
    delete : (odbcConnection ODBCConnection, integer DataSourceID).
    getAll : (odbcConnection ODBCConnection)
        -> tuple{integer DataSourceID, string Name, string ConnectionString, string TimeZone, boolean AnalyzeOnStartup, boolean SkipNullError,
                boolean SkipNotUniqueError, dbmanagement::sqlServerType ServerType}*.
    getNames : (odbcConnection ODBCConnection) -> tuple{integer DataSourceID, string Name}*.

% Support ImportExport
predicates
    getNameByID : (odbcConnection ODBCConnection, integer ID) -> string Name.
    tryGetNameByID : (odbcConnection ODBCConnection, integer ID) -> string Name determ.
    tryGetIDByName : (odbcConnection ODBCConnection, string Name) -> integer ID determ.

predicates
    tryGetServerTypeByID : (integer DataSourceID) -> dbmanagement::sqlServerType ServerType determ.

predicates
    saveEntityModel : (odbcConnection ODBCConnection, integer DataSourceID, jsonObject EntityModel, jsonValue* Diagram, integer User).

predicates
    getEntityModel : (odbcConnection, integer DataSourceID) -> entityModel Model.
    getEntityModelNoValidation : (odbcConnection, integer DataSourceID) -> entityModel Model.
    tryGetEntityModelNoValidation : (odbcConnection, integer DataSourceID) -> entityModel Model determ.
    getEntityModelByName : (odbcConnection, string DataSourceName) -> entityModel Model.
    getEntityModelFromDB : (odbcConnection, integer DataSourceID) -> entityModel Model.

predicates
    importEntityModels : (odbcConnection OdbcConnection, jsonValue ImportAsJSON, integer CurrentUser, boolean Override, setM{integer} DataSourceIDs)
        -> setM{tuple{boolean IsError, string Message}} Result.
    exportEntityModels : (odbcConnection OdbcConnection, integer* DataSourceIDList) -> jsonValue ExportJSON.

predicates
    validateAllDataSources : (odbcConnection, boolean ValidateWorkspaces, boolean ValidateOnlyIfAnalyzeOnStartup = true) -> string ValidationMessages.
    validateDataSource : (odbcConnection, integer DataSourceId) -> string ValidationMessages.
    analyzeDataSources : (odbcConnection ODBCConnection, integer* DataSourceIDs, integer User).

% Listeners and Responder handling
domains
    entityDeleteListener = predicate{odbcConnection ODBCConnection, integer DataSourceId, string Entity}.
    entityRenameListener =
        predicate{odbcConnection ODBCConnection, integer UserID, tuple{entityModel Old, entityModel New}, integer DataSourceId, string OldEntityName,
            string NewEntityName, entitymodel::attributeRenameList}.
    validationResponder = function{odbcConnection ODBCConnection, string ValidateResult}.

predicates
    addAQLRenameListener : (entityRenameListener).
    addEntityDeleteListener : (entityDeleteListener).
    addAQLValidationResponder : (validationResponder).

predicates
    notifyAQLRename : entityRenameListener.
    notifyEntityDelete : entityDeleteListener.

predicates
    tryGetEntityModelDiagram : (odbcConnection ODBCConnection, integer DataSourceID, string Name) -> string LayoutJson determ.
    createEntityModelDiagram : (odbcConnection ODBCConnection, integer DataSourceID, string LayoutJson, string Name, integer CurrentUser).
    updateEntityModelDiagram : (odbcConnection ODBCConnection, integer DataSourceID, string LayoutJson, string Name, integer CurrentUser).
    deleteEntityModelDiagram : (odbcConnection ODBCConnection, integer DataSourceID, string Name).
    getEntityModelDiagramNames : (odbcConnection ODBCConnection, integer DataSourceID) -> string* Name.

predicates
    getIANATZName : (odbcConnection ODBCConnection, integer DataSourceID) -> string TZName.

domains
    dataSource =
        tuple{string Name, string ConnectionString, string DBConnectionString, tuple{string TimeZone, string IANATZ}, boolean AnalyzeOnStartup,
            boolean SkipNullError, boolean SkipNotUniqueError, sqlServerType ServerType}.
    dataSourcesTable = mapM{integer Id, dataSource}.

predicates
    getDataSource : (odbcConnection, integer DataSourceID) -> dataSource DataSource.

predicates
    isSysUserExists : (odbcConnection ODBCConnection, string EntityName) determ.

end class dataSources
