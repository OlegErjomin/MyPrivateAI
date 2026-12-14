% Copyright (c) PDC A/S

namespace wwPlatform

implement perfStatistics
    open core, appSettings, attrQueryService, dbManagement, pfc\log

class facts
    logPerfStats : boolean := false.

clauses
    init(ODBCConnection) :-
        log::write(log::debug, "Init Performance Statistics"),
        addActionButtonListener("CopySQLToClipboard", copySQLToClipboard),
        addActionButtonListener("ClearStatistics", clearStatistics),
        appSettings::register(ODBCConnection,
            [
                setting("logging/LoggingPerformanceStats", bool([default(false), apply({ (_, Val) :- logPerfStats := Val })]),
                    layout("logging", "logging",
                        help(onelineelem("Record query performance statistics"),
                            "Stores timing for every AQL query in wwStatAQL. Useful when investigating slow screens, but it adds a database write per query - leave it off in normal operation.")))
            ]).

%=====================================================================================================
% Log performance statistics
%=====================================================================================================
constants
    sql_GetAQLId = @"SELECT Id FROM wwStatAQL WHERE HASH=?".
    sql_GetSQLId = @"SELECT Id FROM wwStatSQL WHERE HASH=?".
    sql_GetParamId = @"SELECT Id FROM wwStatParams WHERE HASH=?".
    sql_UpdateSQL = @"UPDATE wwStatSQL SET SQL = ? WHERE Id = ?".
    sql_InsertAQL = @"INSERT INTO wwStatAQL (AQL, HASH) VALUES (?,?)".
    sql_InsertSQL = @"INSERT INTO wwStatSQL (SQL, HASH) VALUES (?,?)".
    sql_InsertParams = @"INSERT INTO wwStatParams (Params, HASH) VALUES (?,?)".
    sql_InsertQueryToStats = @"INSERT INTO wwStatistics (AQLID, SQLID, PARAMID, DATASOURCEID, USERID, WSID, WIDGETID, STARTCALL, QUERYTIME, SUCCEEDED)
     VALUES (?,?,?,?,?,?,?,?,?,?)".
    sql_InsertError = @"INSERT INTO wwStatErrors(QueryId, Error) VALUES(?,?)".

clauses
    logPerformanceStats(ODBCConnection, AQL, SQL, SQLWithParameters, Parameters, DataSourceID, UserID, WSID, WidgetID, StartTimePerf, ExecTime,
            Succeeded, ServerType, Error) :-
        if true = logPerfStats then
            try
                if ServerType = oracle then
                    ParametersNorm = if Parameters = "" then " " else Parameters end if,
                    WidgetIDValue = core::real(WidgetID)
                else
                    ParametersNorm = Parameters,
                    WidgetIDValue = integer64(WidgetID)
                end if,
                % wwStatistics.succeeded is smallint in PostgreSQL, which does not accept a boolean parameter
                SucceededValue = if ServerType = postgreSql then integer(if Succeeded = true then 1 else 0 end if) else boolean(Succeeded) end if,
                ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
                dbUtils::transaction(ODBCConnection,
                    {  :-
                        HashedAQL = cryptography::base64_encode(cryptography::sha1(binary::mkBinary(AQL))),
                        AQLId = getAQLOrSQLId(ODBCConnection, AQL, "", HashedAQL, tuple(sql_GetAQLId, sql_InsertAQL), "wwStatAQL"),
                        HashedSQL = cryptography::base64_encode(cryptography::sha1(binary::mkBinary(SQL))),
                        SQLId = getAQLOrSQLId(ODBCConnection, SQL, SQLWithParameters, HashedSQL, tuple(sql_GetSQLId, sql_InsertSQL), "wwStatSQL"),
                        HashedParams = cryptography::base64_encode(cryptography::sha1(binary::mkBinary(ParametersNorm))),
                        ParamId = getParamId(ODBCConnection, ParametersNorm, HashedParams, tuple(sql_GetParamId, sql_InsertParams)),
                        ODBCConnection:execCommand(sql_InsertQueryToStats,
                            [
                                integer(AQLId),
                                integer(SQLId),
                                integer(ParamId),
                                integer(DataSourceID),
                                integer(UserID),
                                integer(WSID),
                                WidgetIDValue,
                                gmtTimeValue(StartTimePerf),
                                core::real(ExecTime),
                                SucceededValue
                            ]),
                        QueryId = dbUtils::getIdentityValue(ODBCConnection, "wwStatistics"),
                        insertError(ODBCConnection, QueryId, Error)
                    })
            catch _ do
                succeed %serviceException::userError("Performance statistics could not be added")
            end try
        end if.

class predicates
    getAQLOrSQLId : (odbcConnection ODBCConnection, string AQLorSQL, string SQLWithParameters, string HashedAQLorSQL,
        tuple{string SqlGet, string SqlInsert}, string TableName) -> integer Id.
clauses
    getAQLOrSQLId(ODBCConnection, _AQLorSQL, SQLWithParameters, HashedAQLorSQL, tuple(SqlGet, _), _) = Id :-
        Stmt = ODBCConnection:execDirect(SqlGet, [string(HashedAQLorSQL)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_integer(1)
            end if,
            Stmt:fetch(),
            !,
            Id = Stmt:getColumnValue_integer(1),
            if SqlGet = sql_GetSQLId then
                ODBCConnection:execCommand(sql_UpdateSQL, [string(SQLWithParameters), integer(Id)])
            end if
        finally
            Stmt:free()
        end try.
    getAQLOrSQLId(ODBCConnection, AQLorSQL, SQLWithParameters, HashedAQLorSQL, tuple(_, SqlInsert), TableName) = Id :-
        AQLOrSQLNorm = if SqlInsert = sql_InsertSQL then SQLWithParameters else AQLorSQL end if,
        ODBCConnection:execCommand(SqlInsert, [string(AQLOrSQLNorm), string(HashedAQLorSQL)]),
        Id = dbUtils::getIdentityValue(ODBCConnection, TableName).

class predicates
    getParamId : (odbcConnection ODBCConnection, string Params, string HashedParams, tuple{string SqlGet, string SqlInsert}) -> integer Id.
clauses
    getParamId(ODBCConnection, _Params, HashedParams, tuple(SqlGet, _)) = Id :-
        Stmt = ODBCConnection:execDirect(SqlGet, [string(HashedParams)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_integer(1)
            end if,
            Stmt:fetch(),
            !,
            Id = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try.
    getParamId(ODBCConnection, Params, HashedParams, tuple(_, SqlInsert)) = Id :-
        ODBCConnection:execCommand(SqlInsert, [string(Params), string(HashedParams)]),
        Id = dbUtils::getIdentityValue(ODBCConnection, "wwStatParams").

clauses
    isLogEnabled() = logPerfStats.

class predicates
    insertError : (odbcConnection ODBCConnection, integer QueryId, string Error).
clauses
    insertError(ODBCConnection, QueryId, Error) :-
        if Error <> "" then
            ODBCConnection:execCommand(sql_InsertError, [integer(QueryId), string(Error)])
        end if.

%=====================================================================================================
% Reactions to Buttons
%=====================================================================================================
class predicates
    copySQLToClipboard : actionButtonListener.
clauses
    copySQLToClipboard(ODBCConnection, UserID, _DataSourceID, Parameters) = json::o(Result) :-
        appPermissions::checkPermission(ODBCConnection, UserID, appPermissions::permission_EditEntityModel),
        try
            Result = jsonObject::new(),
            if QueryID = Parameters:tryGet_integer("queryID") then
                tuple(SQL, Error) = getSQLToCopy(ODBCConnection, QueryID),
                Result:set_string("result", SQL),
                Result:set_string("error", Error)
            else
                serviceException::userError("Query is not selected.")
            end if
        catch _ do
            serviceException::userError("copySQLToClipboard failed.")
        end try.

constants
    sql_GetSQLByQueryID : string = @"SELECT SQL FROM wwStatSQL LEFT JOIN wwStatistics ON wwStatistics.SQLID = wwStatSQL.ID WHERE wwStatistics.ID=?".

class predicates
    getSQLToCopy : (odbcConnection ODBCConnectio, integer QueryID) -> tuple{string SQL, string Error}.
clauses
    getSQLToCopy(ODBCConnection, QueryID) = tuple(SQL, Error) :-
        Stmt = ODBCConnection:execDirect(sql_GetSQLByQueryID, [integer(QueryID)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            if Stmt:fetch() then
                SQL = Stmt:getColumnValue_string(1),
                Error = ""
            else
                SQL = "",
                Error = string::format("SQL does not exist for QueryID=%d", QueryID)
            end if
        finally
            Stmt:free()
        end try.

% Clear Statistics older than a specified date
class predicates
    clearStatistics : actionButtonListener.
clauses
    clearStatistics(ODBCConnection, UserID, _DataSourceID, Parameters) = json::o(Result) :-
        appPermissions::checkPermission(ODBCConnection, UserID, appPermissions::permission_EditEntityModel),
        try
            Result = jsonObject::new(),
            if ClearDate = Parameters:tryGet_string("ClearDate") then
                Ret = clearStat(ODBCConnection, ClearDate),
                Result:set_string("result", Ret)
            else
                serviceException::userError("Specify date.")
            end if
        catch _ do
            serviceException::userError("clearStatistics failed.")
        end try.

constants
    sqlCleanStatisticsMSSQL = @"DELETE FROM wwStatistics WHERE STARTCALL < ?".
    sqlCleanStatisticsOracle = @"DELETE FROM wwStatistics WHERE STARTCALL < to_date(:Param01, 'YYYY-MM-DD')".
    sqlCleanStatisticsPostgreSql = @"DELETE FROM wwStatistics WHERE STARTCALL < CAST(? AS date)".
    sqlClearAQL = @"DELETE FROM wwStatAQL WHERE wwStatAQL.ID NOT IN (SELECT DISTINCT AQLID FROM wwStatistics)".
    sqlClearSQL = @"DELETE FROM wwStatSQL WHERE wwStatSQL.ID NOT IN (SELECT DISTINCT SQLID FROM wwStatistics)".
    sqlClearParams = @"DELETE FROM wwStatParams WHERE wwStatParams.ID NOT IN (SELECT DISTINCT PARAMID FROM wwStatistics)".
    sqlClearErrors = @"DELETE FROM wwStatErrors WHERE wwStatErrors.QUERYID NOT IN (SELECT DISTINCT ID FROM wwStatistics)".

class predicates
    clearStat : (odbcConnection ODBCConnection, string Date) -> string Result.
clauses
    clearStat(ODBCConnection, Date) = Return :-
        try
            dbUtils::transaction(ODBCConnection,
                {  :-
                    ServerType = getServerType(ODBCConnection),
                    % First delete from wwStatistics
                    SQL =
                        if ServerType = ms_sql then
                            sqlCleanStatisticsMSSQL
                        elseif ServerType = postgreSql then
                            sqlCleanStatisticsPostgreSql
                        else
                            sqlCleanStatisticsOracle
                        end if,
                    ODBCConnection:execCommand(SQL, [string(Date)]),
                    % Then delete from other tables if there is no reference from/to deleted wwStatistics record
                    ODBCConnection:execCommand(sqlClearAQL),
                    ODBCConnection:execCommand(sqlClearSQL),
                    ODBCConnection:execCommand(sqlClearParams),
                    ODBCConnection:execCommand(sqlClearErrors)
                }),
            Return = "Success"
        catch _ do
            log::write(log::error, "Clear Statistics failed."),
            Return = "Failure"
        end try.

end implement perfStatistics
