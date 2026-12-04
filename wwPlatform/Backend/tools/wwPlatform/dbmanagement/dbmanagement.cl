% Copyright PDC

namespace wwPlatform

class dbmanagement

constants
    msSqlServer2016 = 13.

domains
    sqlServerType = oracle; ms_sql; postgreSql.

predicates
    create : (string ConnectionString).
    update : (string ConnectionString).
    runSQLScript : (string ConnectionString, string ScriptFileName, string Separator).
    runDataSourceSQLScript : (string ConnectionString, string ScriptFileName, string Separator).
    openCheckversion : (string ConnectionString, boolean AutoUpgradeDb, boolean IsService, string ServiceKey) -> odbcConnection ODBCConnection.
    openNoCheck : (string ConnectionString) -> odbcConnection ODBCConnection.
    getConnectionString : () -> string ConnectionString.
    getODBCConnection : () -> odbcConnection.
    getODBCConnectionForDataSource : (string ConnectionString, string TimeZone) -> odbcConnection ODBCConnection.
    tryGetSQLErrorInfo : (exception::traceId TraceId) -> string NativeMessage determ.
    getServerTypeFromConnectionStr : (odbcConnection, string ConnectionString) -> sqlServerType ServerType.
    convertWorkspaces : (string DbConnectionString, string FromWS, string ToWs).

predicates
    getServerType : (odbcConnection) -> sqlServerType.
    onsqltyp : (Query MSSQLQuery, Query OracleQuery) -> Query Query.
    getServerVer : (odbcConnection) -> integer Version.

predicates
    runSQLInitScripts : (odbcConnection).

properties
    sqlInitScripts : string*. % Filenames

properties
    separatorForScriptFile : string.

end class dbmanagement
