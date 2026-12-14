% Copyright PDC

namespace wwPlatform

implement dbmanagement
    open core, pfc\log\, dbUtils

constants
    scriptMsSqlDirRelativePath = @"dbscripts\MsSqlServer\".
    scriptOracleSqlDirRelativePath = @"dbscripts\Oracle\".
    scriptPostgreSqlDirRelativePath = @"dbscripts\PostgreSQL\".
    dbCreationScriptName = "ww_tabledef.sql".
    dbInitScriptName = "ww_initialize.sql".

class facts
    odbcConnectionString : string := erroneous.
    sqlServerType : sqlServerType := erroneous.
    dbVersion : string := erroneous.
    sqlInitScripts : string* := []. % Filenames
    separatorForScriptFile : string := ";".

%=====================================================================================================
% Return Script based on SQL Server type
%=====================================================================================================
clauses
    onsqltyp(MSSQLQuery, OracleQuery) = if sqlServerType = ms_sql then MSSQLQuery else OracleQuery end if.

class predicates
    onsqltyp : (string MSSQLQuery, string OracleQuery, string PostgreSqlQuery) -> string Query.
clauses
    onsqltyp(MSSQLQuery, OracleQuery, PostgreSqlQuery) =
        if sqlServerType = ms_sql then MSSQLQuery elseif sqlServerType = postgreSql then PostgreSqlQuery else OracleQuery end if.

%=====================================================================================================
% getServerType
%=====================================================================================================
clauses
    getServerType(ODBCConnection) = SerVerType :-
        SQLServerName = OdbcConnection:getInfo(odbc_native::sql_dbms_name),
        SerVerType =
            if string::equalIgnoreCase(SQLServerName, "oracle") then
                oracle
            elseif string::equalIgnoreCase(SQLServerName, "microsoft sql server") then
                ms_sql
            elseif string::equalIgnoreCase(SQLServerName, "postgresql") then
                postgreSql
            else
                exception::raise_definiteUser(string::concat("Can't recognize SQL server type: ", SQLServerName))
            end if.

%=====================================================================================================
% getServerVer
%=====================================================================================================
clauses
    getServerVer(ODBCConnection) = Version :-
        SVer = OdbcConnection:getInfo(odbc_native::sql_dbms_ver),
        if [SVer1 | _] = string::split_delimiter(SVer, ".") then
            Version = toTerm(SVer1)
        else
            exception::raise_definiteUser(string::concat("Impossible to retrieve SQL version: ", SVer))
        end if.

%=====================================================================================================
% Execute SQL Query list
%=====================================================================================================
class predicates
    executeQueryList : (odbcConnection ODBCConnection, string* SQLCommandList).
clauses
    executeQueryList(ODBCConnection, SQLCommandList) :-
        foreach ListElem in SQLCommandList do
            SQLCommand = string::trim(ListElem),
            try
                if SQLCommand <> "" then
                    log::write(log::debug, "SQL Command:\n", SQLCommand),
                    ODBCConnection:execCommand(SQLCommand),
                    log::write(log::debug, "-- Success\n")
                end if
            catch TraceId do
                exception::continue_user(TraceID, "executeQueryList failed")
            end try
        end foreach.

%=====================================================================================================
% Run initialization scripts
%=====================================================================================================
clauses
    runSQLInitScripts(OdbcConnection) :-
        foreach ScriptFileName in sqlInitScripts do
            runScript(ODBCConnection, ScriptFileName, separatorForScriptFile)
        end foreach.

%=====================================================================================================
% Run script
%=====================================================================================================
class predicates
    runScript : (odbcConnection ODBCConnection, string ScriptFileName, string Separator).
clauses
    runScript(ODBCConnection, ScriptFileName, Separator) :-
        if file::existExactFile(ScriptFileName) then
            Script = file::readString(ScriptFileName),
            if sqlServerType = ms_sql then
                Replacement = string::concat(Separator, "\n"),
                SQLCommand = string::replaceAll(Script, "\nGO\n", Replacement),
                SQLCommandList = string::split_delimiter(SQLCommand, Separator)
            elseif sqlServerType = postgreSql then
                % Comments are removed first, so that a separator inside a comment does not split a statement
                SQLCommandList = string::split_delimiter(stripComment(Script), Separator)
            else
                SList = string::split_delimiter(Script, "\n/\n"),
                SQLCommandList = [ stripComment(S) || S in SList ]
            end if,
            executeQueryList(ODBCConnection, SQLCommandList)
        else
            log::write(log::error, "Database creation script does not exist: ", ScriptFileName),
            windowsAPI::exitProcess(1)
        end if.

class predicates
    stripComment : (string StringWithComments) -> string Stripped.
clauses
    stripComment(InputString) = Result :-
        SList = string::split_delimiter(InputString, "/*"),
        SkippedList =
            [ StringWithOutComments ||
                S in SList,
                StringWithOutComments = if Position = string::search(S, "*/") then string::fromPosition(S, Position + 2) else S end if
            ],
        Result = string::concatList(SkippedList).

%=====================================================================================================
% Find min path from A to B
%=====================================================================================================
class predicates
    path_nd : (A Start, A Finish, tuple{A, A, F}* Seen, tuple{A, A, F}* Map) -> tuple{A, A, F}* Path nondeterm.
clauses
    path_nd(X, X, Seen, _Map) = Seen :-
        !.

    path_nd(A, B, Seen, Map) = Path :-
        tuple(A, X, FileName) in Map,
        not(tuple(A, _, _) in Seen),
        Path = path_nd(X, B, [tuple(A, X, FileName) | Seen], Map).

class predicates
    minPath : (A Start, A Finish, tuple{A, A, B}* Map) -> tuple{A, A, B}* MinPath.
clauses
    minPath(StartVersion, FinishVersion, Map) = Result :-
        Paths = [ P || P = path_nd(StartVersion, FinishVersion, [], Map) ],
        Min = if [] = Paths then [] else list::minimumBy({ (A, B) = ::compare(list::length(A), list::length(B)) }, Paths) end if,
        Result = list::reverse(Min).

%=====================================================================================================
% Collect script files to run
%=====================================================================================================
class predicates
    collectScriptFilesToRun : (string Dir) -> tuple{string From, string To, string FileName}* ScriptFileList.
clauses
    collectScriptFilesToRun(Dir) = ScriptFileList :-
        DBVersion = string::replaceAll(dbVersion, ".", ""),
        ProgramVersion = string::replaceAll(ww_dataModelConstants::wwVersion, ".", ""),
        UpgradeList =
            [ tuple(From, To, FileName) ||
                FileName = directory::getFilesInDirectory_nd(Dir, "*to*.sql"),
                string::hasPrefixCaseNeutral(FileName, Dir, ShortFileName),
                [From, To] = string::split_delimiter(string::replaceAll(ShortFileName, ".sql", ""), "to"),
                From >= DBVersion,
                To <= ProgramVersion
            ],
        ScriptFileList = minPath(DBVersion, ProgramVersion, UpgradeList),
        if DBVersion >< ProgramVersion and ScriptFileList = [] then
            ErrorMessage = string::format("Missing script file in update from version: % to version: %", DBVersion, ProgramVersion),
            exception::raise_definiteUser(ErrorMessage)
        end if.

%=====================================================================================================
% Create and initialize "ww" tables
%=====================================================================================================
clauses
    create(ConnectionString) :-
        ODBCConnection = openConnection(ConnectionString, open_create, false),
        ScriptDirRelativePath = onsqltyp(scriptMsSqlDirRelativePath, scriptOracleSqlDirRelativePath, scriptPostgreSqlDirRelativePath),
        CreateDBScriptFileName = string::concat(fileName::getPath(mainExe::getFileName()), ScriptDirRelativePath, dbCreationScriptName),
        InitDBScriptFileName = string::concat(fileName::getPath(mainExe::getFileName()), ScriptDirRelativePath, dbInitScriptName),
        transaction(ODBCConnection,
            {  :-
                log::write(log::info, "Create DB Tables"),
                runScript(ODBCConnection, CreateDBScriptFileName, separatorForScriptFile),
                log::write(log::info, "Initialize DB Tables"),
                runScript(ODBCConnection, InitDBScriptFileName, separatorForScriptFile)
            }),
        log::write(log::info, "Creation completed successfully"),
        ODBCConnection:disconnect().

%=====================================================================================================
% Update "ww" tables to newest version
%=====================================================================================================
clauses
    update(ConnectionString) :-
        ODBCConnection = openConnection(ConnectionString, open_upgrade, false),
        updateDB(ODBCConnection),
        ODBCConnection:disconnect().

class predicates
    updateDB : (odbcConnection ODBCConnection).
clauses
    updateDB(ODBCConnection) :-
        ScriptFileList =
            collectScriptFilesToRun(onsqltyp(scriptMsSqlDirRelativePath, scriptOracleSqlDirRelativePath, scriptPostgreSqlDirRelativePath)),
        transaction(ODBCConnection,
            {  :-
                foreach tuple(FromVersion, ToVersion, ScriptFile) in ScriptFileList do
                    log::writef(log::info, "Upgrade from version: % to version: % by file: %", FromVersion, ToVersion, ScriptFile),
                    ScriptFullFileName =
                        if filename::isAbsolutePath(ScriptFile) then
                            ScriptFile
                        else
                            filename::createPath(filename::getPath(mainExe::getFilename()), ScriptFile)
                        end if,
                    runScript(ODBCConnection, ScriptFullFileName, separatorForScriptFile)
                end foreach
            }).

%=====================================================================================================
% Helper for running SQL script
%=====================================================================================================
class predicates
    runSQLScriptInner : (odbcConnection ODBCConnection, string ScriptFileName, string Separator).
clauses
    runSQLScriptInner(ODBCConnection, ScriptFileName, Separator) :-
        ScriptFullFileName =
            if filename::isAbsolutePath(ScriptFileName) then
                ScriptFileName
            else
                filename::createPath(filename::getPath(mainExe::getFilename()), ScriptFileName)
            end if,
        transaction(ODBCConnection, {  :- runScript(ODBCConnection, ScriptFullFileName, Separator) }).

%=====================================================================================================
% Run sql script
%=====================================================================================================
clauses
    runSQLScript(ConnectionString, ScriptFileName, Separator) :-
        ODBCConnection = openConnection(ConnectionString, open_usage, false),
        runSQLScriptInner(ODBCConnection, ScriptFileName, Separator).

%=====================================================================================================
% Run sql script on data source
%=====================================================================================================
clauses
    runDataSourceSQLScript(ConnectionString, ScriptFileName, Separator) :-
        ODBCConnection = dbmanagement::getODBCConnectionForDataSource(ConnectionString, ""),
        sqlServerType := getServerType(ODBCConnection),
        runSQLScriptInner(ODBCConnection, ScriptFileName, Separator).

%=====================================================================================================
% Open database for Creation, Update or Ussage mode
%=====================================================================================================
constants
    mssql_ExistwwVersionTable = "SELECT count (*) FROM [INFORMATION_SCHEMA].[TABLES] WHERE Table_name = 'wwVersion'".
    orasql_ExistwwVersionTable = "select count(*) from user_tables where table_name = 'WWVERSION'".
    pgsql_ExistwwVersionTable =
        "SELECT CAST(count(*) AS integer) FROM information_schema.tables WHERE table_name = 'wwversion' AND table_schema = current_schema()".
    sql_GetVersion = "SELECT versionStr FROM wwVersion".

domains
    openMode = open_create; open_upgrade; open_usage; open_nocheck.

domains
    calledFrom = calledFromOpenCheckVersion; other.

class predicates
    openConnection : (string ConnectionString, openMode Operation, boolean AutoUpgradeDb, boolean IsService = false, string ServiceKey = "",
        calledFrom CalledFrom = other) -> odbcConnection ODBCConnection.
clauses
    openConnection(ConnectionString, Operation, AutoUpgradeDb, _IsService, _ServiceKey, CalledFrom) = ODBCConnection :-
        % must be called before any ODBC operations
        odbcEnvironment::connectionPooling := odbcEnvironment::one,
        log::write(log::info, "Open DB: ", ConnectionString),
        OdbcConnection = odbcConnection::new(),
        % See: https://docs.oracle.com/database/121/ADFNS/adfns_odbc.htm#ADFNS1183  for Driver parameters
        try
            if ConnStrOut = OdbcConnection:driverConnect(nullHandle, ConnectionString, odbc_native::sql_driver_noprompt) then
                log::writeF(log::debug, "driverConnect succeeded. ConnStrOut=%s", ConnStrOut)
            end if
        catch TraceId do
            log::write(log::debug, "driverConnect failed."),
            Dump = exceptionDump::dumpToString(TraceId),
            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
            then
                if CalledFrom = calledFromOpenCheckVersion and
                    integer(NativeErrorCode) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorCode_parameter) and NativeErrorCode = 53
                then
                    % Exit service with error. The service will be restarted
                    log::write(log::error, "Could not open a connection to SQL Server."),
                    log::write(log::error, "Service stopped and will be restarted automatically."),
                    windowsAPI::exitProcess(1)
                else
                    ErrorMessage = string::format("SQL ERROR during startup: %, \nConnection string is: %", NativeMessage, ConnectionString),
                    exception::raise_definiteUser(ErrorMessage)
                end if
            else
                ErrorMessage = string::concat("Open DB connection\n", Dump),
                log::writeException(log::fatal, TraceId, ErrorMessage)
            end if
        end try,
        sqlServerType := getServerType(ODBCConnection),
        Stmt = ODBCConnection:execDirect(onsqltyp(mssql_ExistwwVersionTable, orasql_ExistwwVersionTable, pgsql_ExistwwVersionTable)),
        try
            Stmt:bindCol_integer(1),
            WWVersionExists = if Stmt:fetch() then Stmt:getColumnValue_integer(1) else 0 end if
        finally
            Stmt:free(),
            ODBCConnection:commit()
        end try,
        if 1 = WWVersionExists then
            if Operation = open_create then
                exception::raise_definiteUser("Database tables has already been created.")
            else
                Stmt1 = ODBCConnection:execDirect(sql_GetVersion),
                try
                    if oracle = sqlServerType then
                        Stmt1:bindCol_string(1, 1024)
                    end if,
                    if not(Stmt1:fetch()) then
                        exception::raise_definiteUser(
                            string::concat("Version table does not exist in database. (Use -CreateDB option): ", ConnectionString))
                    end if,
                    dbVersion := string::replaceAll(Stmt1:getColumnValue_string(1), ".", "")
                finally
                    Stmt1:free(),
                    ODBCConnection:commit()
                end try,
                if Operation = open_upgrade and ww_dataModelConstants::wwVersion = dbVersion then
                    exception::raise_definiteUser(
                        string::concat("Database version is already up to date= ", dbVersion, "  Connection string: ", ConnectionString))
                elseif Operation = open_usage and ww_dataModelConstants::wwVersion >< dbVersion then
                    if false = AutoUpgradeDb then
                        if ww_dataModelConstants::wwVersion > dbVersion then
                            exception::raise_definiteUser(
                                "DB version is older than Program version. Please upgrade the database by -UpgradeDB option.")
                        else
                            exception::raise_definiteUser("Program version is older than DB version. You need a new version of the Program")
                        end if
                    else
                        % REVISIT: checkServiceAccountPermissions(ODBCConnection, IsService, ServiceKey),
                        updateDB(ODBCConnection)
                    end if
                end if
            end if
        elseif Operation >< open_create then
            Msg = string::concat("Proper SQL Tables for application does not exist in database. (Use -CreateDB option): ", ConnectionString),
            exception::raise_definiteUser(Msg)
        end if,
        odbcConnectionString := ConnectionString.

%=====================================================================================================
% Check if service account has db_owner
%=====================================================================================================
/*
class predicates
    checkServiceAccountPermissions : (odbcConnection ODBCConnection, boolean IsService, string ServiceKey).
clauses
    checkServiceAccountPermissions(ODBCConnection, true, ServiceKey) :-
        SCMH = service_native::openSCManager(nullString, nullString, service_native::sc_manager_all_access),
        if SCMH <> nullHandle then
            Service = service_native::openService(SCMH, ServiceKey, service_native::service_query_config),
            if Service <> nullHandle then
                ServiceConfig = service_api::queryServiceConfig(Service),
                ServiceConfig = service_native::query_service_config(_, _, _, _, _, _, _, ServiceStartName, _),
                DBOwners = getDBOwners(ODBCConnection),
                ServiceStartNameLowerCase = string::toLowerCase(ServiceStartName),
                if ServiceStartNameLowerCase = "localsystem" then
                    log::writef(log::warn, "Make sure that service account '%s' has db_owner permissions to upgrade the database.",
                        ServiceStartNameLowerCase)
                elseif not(ServiceStartNameLowerCase in DBOwners) then
                    Error = string::format(@!Service Account '%s' does not have db_owner permissions to upgrade the database.
Run dashboard as an application to upgrade the database and make sure that the UserID/Password has db_Owner permissions.
Then stop the application and restart the service!,
                            ServiceStartName),
                    exception::raise_definiteUser(Error)
                end if
            end if
        end if.
    checkServiceAccountPermissions(_, false, _).

constants
    sql_GetDBOwners : string = "SELECT user_name(member_principal_id) FROM sys.database_role_members WHERE user_name(role_principal_id)='db_owner'".

class predicates
    getDBOwners : (odbcConnection ODBCConnection) -> string* DBOwnerList.
clauses
    getDBOwners(ODBCConnection) = DBOwnerList :-
        Stmt = ODBCConnection:execDirect(sql_GetDBOwners, []),
        try
            if oracle = sqlServerType then
                Stmt:bindCol_string(1, 1024)
            end if,
            DBOwnerList =
                [ DBOwner ||
                    Stmt:fetch_nd(),
                    DBOwner = string::toLowerCase(Stmt:getColumnValue_string(1))
                ]
        finally
            Stmt:free()
        end try.
*/
%=====================================================================================================
% Open database in normal ussage mode
%=====================================================================================================
clauses
    openCheckversion(ConnectionString, AutoUpgradeDb, IsService, ServiceKey) = ODBCConnection :-
        ODBCConnection = openConnection(ConnectionString, open_usage, AutoUpgradeDb, IsService, ServiceKey, calledFromOpenCheckVersion).

%=====================================================================================================
% Open database without checking
%=====================================================================================================
clauses
    openNoCheck(ConnectionString) = openConnection(ConnectionString, open_nocheck, false).

%=====================================================================================================
% Return Connectionstring
%=====================================================================================================
clauses
    getConnectionString() = odbcConnectionString.

%=====================================================================================================
% getServerType - ms_sql by default
%=====================================================================================================
clauses
    getServerTypeFromConnectionStr(ODBCConnection, ConnectionString) = ServerType :-
        if ConnectionString >< "" then
            DataSourceConnection = dbmanagement::getODBCConnectionForDataSource(ConnectionString, ""),
            try
                ServerType = dbmanagement::getServerType(DataSourceConnection)
            catch _TraceId do
                ServerType = ms_sql
            finally
                DataSourceConnection:disconnect()
            end try
        else
            ServerType = getServerType(ODBCConnection)
        end if.

%=====================================================================================================
% Get
%=====================================================================================================
clauses
    tryGetSQLErrorInfo(TraceId) = NativeMessage :-
        D = exception::tryGetDescriptor(TraceId, odbc_exception::native),
        string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter).

%=====================================================================================================
% Return ODBCConnection
%=====================================================================================================
clauses
    getODBCConnection() = ODBCConnection :-
        ODBCConnection = odbcConnection::new(),
        if _ = OdbcConnection:driverConnect(nullHandle, odbcConnectionString, odbc_native::sql_driver_noprompt) then
            succeed
        else
            exception::raise_definiteUser("Cannot connect to DataSource")
        end if.

%=====================================================================================================
% Return ODBCConnection for datasource
%=====================================================================================================
clauses
    getODBCConnectionForDataSource(ConnectionString, TimeZone) = ODBCConnection :-
        ODBCConnection = odbcConnection::new(),
        ODBCConnection:timeFormatter :=
            if "" = TimeZone then timeFormatter::new_UTC() else timeFormatter::new(time_api::getTimeZoneInformation(TimeZone)) end if,
        if _ = OdbcConnection:driverConnect(nullHandle, ConnectionString, odbc_native::sql_driver_noprompt) then
        else
            exception::raise_definiteUser("Cannot connect to DataSource")
        end if.

%=====================================================================================================
% Convert workspaces
%=====================================================================================================
clauses
    convertWorkspaces(ConnectionString, FromWS, ToWs) :-
        ODBCConnection = openConnection(ConnectionString, open_usage, false),
        if Src = dataSources::tryGetIDByName(ODBCConnection, FromWS) and Dest = dataSources::tryGetIDByName(ODBCConnection, ToWS) then
            wsManager::convertWorkspaces(ODBCConnection, Src, Dest)
        end if,
        ODBCConnection:disconnect().

end implement dbmanagement
