% Copyright PDC

namespace wwPlatform

implement dataSourceService
    open core, dbUtils, json, methodContext, appPermissions

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("dataSource_Create", dataSource_Create),
        Service:setProc_Name("dataSource_Update", dataSource_Update),
        Service:setProc_Name("dataSource_Delete", dataSource_Delete),
        Service:setProc_Name("dataSource_GetAll", dataSource_GetAll),
        Service:setProc_Name("dataSource_GetAllNames", dataSource_GetAllNames),
        Service:setProc_Name("dataSource_TestConnection", dataSource_TestConnection).

%=====================================================================================================
%METHOD: dataSource_Create(name:string, connectionString:string, timeZone?:string, analyzeOnStartup?:boolean) -> dataSourceID:integer
%=====================================================================================================
class predicates
    dataSource_Create : wwMethod.
clauses
    dataSource_Create(Context, ArgMap) = r(DataSourceID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataSources),
        Name = ArgMap:get_string("name"),
        ConnectionString = ArgMap:get_string("connectionString"),
        TimeZone = ArgMap:get_string_default("timeZone", ""),
        AnalyzeOnStartup = ArgMap:get_boolean_default("analyzeOnStartup", true),
        SkipNullableError = ArgMap:get_boolean_default("skipNullableError", false),
        SkipNotUniqueError = ArgMap:get_boolean_default("skipNotUniqueError", false),
        ServerType = dbmanagement::getServerTypeFromConnectionStr(ODBCConnection, ConnectionString),
        DataSourceID =
            transactionFunc(ODBCConnection,
                {  =
                    dataSources::create(ODBCConnection, Name, ConnectionString, TimeZone, AnalyzeOnStartup, SkipNullableError, SkipNotUniqueError,
                        ServerType, CurrentUser)
                }),
        dataSources::validateConnectionString(ConnectionString, Name).

%=====================================================================================================
%METHOD: dataSource_Update(dataSourceID:integer, name:string, connectionString:string, timeZone?:string, analyzeOnStartup?:boolean)
%=====================================================================================================
class predicates
    dataSource_Update : wwMethod.
clauses
    dataSource_Update(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataSources),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        Name = ArgMap:get_string("name"),
        ConnectionString = ArgMap:get_string("connectionString"),
        TimeZone = ArgMap:get_string_default("timeZone", ""),
        AnalyzeOnStartup = ArgMap:get_boolean_default("analyzeOnStartup", true),
        SkipNullableError = ArgMap:get_boolean_default("skipNullableError", false),
        SkipNotUniqueError = ArgMap:get_boolean_default("skipNotUniqueError", false),
        tuple(_, _, DBConnectionString, _, _, _, _, DBServerType) = dataSources::getDataSource(ODBCConnection, DataSourceID),
        if DBConnectionString <> ConnectionString then
            ServerType = dbmanagement::getServerTypeFromConnectionStr(ODBCConnection, ConnectionString),
            transaction(ODBCConnection,
                {  :-
                    dataSources::update(ODBCConnection, DataSourceID, Name, ConnectionString, TimeZone, AnalyzeOnStartup, SkipNullableError,
                        SkipNotUniqueError, ServerType, CurrentUser)
                }),
            dataSources::validateConnectionString(ConnectionString, Name)
        else
            transaction(ODBCConnection,
                {  :-
                    dataSources::update(ODBCConnection, DataSourceID, Name, ConnectionString, TimeZone, AnalyzeOnStartup, SkipNullableError,
                        SkipNotUniqueError, DBServerType, CurrentUser)
                })
        end if.

%=====================================================================================================
%METHOD: dataSource_Delete(dataSourceID:integer)
%=====================================================================================================
class predicates
    dataSource_Delete : wwMethod.
clauses
    dataSource_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataSources),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        transaction(ODBCConnection, {  :- dataSources::delete(ODBCConnection, DataSourceID) }).

%=====================================================================================================
%METHOD: dataSource_GetAllNames() -> { dataSourceID:integer, name:string}*
%=====================================================================================================
class predicates
    dataSource_GetAllNames : wwMethod.
clauses
    dataSource_GetAllNames(Context, _ArgMap) = a(JsonDataSources) :-
        ODBCConnection = Context:odbcConnection,
        DataSources = transactionFunc(ODBCConnection, {  = dataSources::getNames(ODBCConnection) }),
        JsonDataSources =
            [ o(JO) ||
                tuple(DataSourceID, Name) in DataSources,
                JO = jsonObject::new(),
                JO:set_real("dataSourceID", DataSourceID),
                JO:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: dataSource_GetAll() -> { dataSourceID:integer, name:string, connectionString:string, timeZone:string, analyzeOnStartup:boolean}*
%=====================================================================================================
class predicates
    dataSource_GetAll : wwMethod.
clauses
    dataSource_GetAll(Context, _ArgMap) = a(JsonDataSources) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditDataSources),
        DataSources = transactionFunc(ODBCConnection, {  = dataSources::getAll(ODBCConnection) }),
        JsonDataSources =
            [ o(JO) ||
                tuple(DataSourceID, Name, ConnectionString, TimeZone, AnalyzeOnStartup, SkipNullableError, SkipNotUniqueError, _) in DataSources,
                JO = jsonObject::new(),
                JO:set_real("dataSourceID", DataSourceID),
                JO:set_string("name", Name),
                JO:set_string("connectionString", ConnectionString),
                JO:set_string("timeZone", TimeZone),
                JO:set_boolean("analyzeOnStartup", AnalyzeOnStartup),
                JO:set_boolean("skipNullableError", SkipNullableError),
                JO:set_boolean("skipNotUniqueError", SkipNotUniqueError)
            ].

%=====================================================================================================
%METHOD: dataSource_TestConnection(connectionString:string) -> errorMessage:string
%=====================================================================================================
class predicates
    dataSource_TestConnection : wwMethod.
clauses
    dataSource_TestConnection(Context, ArgMap) = s(ErrorMessage) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        % Checked before any argument is read, matching the other dataSource_* methods. This opens an
        % ODBC connection to a caller-supplied connection string, so without a check any account could
        % make the backend dial an address of its choosing and tell from the reply whether a host
        % answered - an outbound-connection primitive and a port scanner.
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataSources),
        ConnectionString = ArgMap:get_string("connectionString"),
        DataSourceName = ArgMap:get_string("dataSourceName"),
        try
            dataSources::validateConnectionString(ConnectionString, DataSourceName),
            ErrorMessage = ""
        catch _ do
            ErrorMessage = "Cannot connect to DataSource"
        end try.

end implement dataSourceService
