% Copyright PDC

namespace wwPlatform

implement tableDispatcher
    open core, dbUtils, dbManagement, pfc\log, httpServerApi

constants
    sql_InsertNotification = "INSERT wwDBTableCounters(TableName,counter) SELECT ?,?".
    sql_InsertNotificationOracle = "INSERT INTO wwDBTableCounters(TableName,counter) VALUES (?,?)". % also PostgreSQL
    sql_ExistNotification = "SELECT TableName FROM wwDBTableCounters WHERE TableName=?".

class facts
    multipleServers : boolean := false.
    listner : (string TableName, listnerpredicate Listener).
    counter : (string TableName, integer Counter).
    cs : criticalSection := criticalSection::new() [immediate].
    sseHandler : requestHandler_sse := erroneous.

%=====================================================================================================
% Notify about update of an Items
%=====================================================================================================
clauses
    init(ODBCConnection, MultipleServers) :-
        log::write(log::debug, "Init TableDispatcher"),
        multipleServers := MultipleServers,
        checkCounters(ODBCConnection).

%=====================================================================================================
% Register listners for update notifications
%=====================================================================================================
clauses
    addListener(ODBCConnection, TableName, Listener) :-
        if multipleServers = true then
            transaction(ODBCConnection,
                {  :-
                    if not((Stmt = ODBCConnection:execDirect(sql_ExistNotification, [string(TableName)]) and Stmt:fetch() and Stmt:free())) then
                        % "INSERT table ... SELECT" without INTO is MS-SQL only
                        SQL = if getServerType(ODBCConnection) = ms_sql then sql_InsertNotification else sql_InsertNotificationOracle end if,
                        ODBCConnection:execCommand(SQL, [string(TableName), integer(0)])
                    end if
                }),
            assert(listner(TableName, Listener))
        end if.

%=====================================================================================================
% Check if Other processes has updated the counters
% First call to checkCounters will initialize the local counters
%=====================================================================================================
constants
    sql_GetCounters = "SELECT TableName, counter FROM wwDBTableCounters".

clauses
    checkCounters(ODBCConnection) :-
        if multipleServers = true then
            Stmt = ODBCConnection:execDirect(sql_GetCounters, []),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 1024)
                end if,
                List =
                    [ tuple(TableName, Counter) ||
                        Stmt:fetch_nd(),
                        TableName = Stmt:getColumnValue_string(1),
                        Counter = Stmt:getColumnValue_integer(2)
                    ]
            finally
                Stmt:free()
            end try,
            foreach tuple(TableName, Counter) in List do
                if not(counter(TableName, Counter)) then
                    cs:enter(),
                    retractAll(counter(TableName, _)),
                    assert(counter(TableName, Counter)),
                    cs:leave(),
                    foreach listner(TableName, Listener) do
                        Listener(ODBCConnection)
                    end foreach
                end if
            end foreach
        end if.

%=====================================================================================================
% Inform about update of a Table
% !!!! NOTICE!!!! This must be done inside same transaction as corresponding tables are updated!!!!!!!
%=====================================================================================================
constants
    sql_IncrementNotificationCounter = "UPDATE wwDBTableCounters SET counter=counter+1 WHERE TableName=?".
    sql_GetCounter = "SELECT counter FROM wwDBTableCounters WHERE TableName=?".

clauses
    tableUpdated(ODBCConnection, TableName) :-
        if multipleServers = true then
            ODBCConnection:execCommand(sql_IncrementNotificationCounter, [string(TableName)]),
            Stmt = ODBCConnection:execDirect(sql_GetCounter, [string(TableName)]),
            try
                if not(Stmt:fetch()) then
                    serviceException::internalError("Could not find counter in DB")
                end if,
                Counter = Stmt:getColumnValue_integer(1),
                sse_notifyTableUpdated(TableName, Counter)
            finally
                Stmt:free()
            end try,
            cs:enter(),
            retractAll(counter(TableName, _)),
            assert(counter(TableName, Counter)),
            cs:leave()
        end if.

%===================================================================================================
%  Return Table Counters to Client
%===================================================================================================
constants
    sql_GetTableCounters = "SELECT tableName, counter FROM wwDBTableCounters".

clauses
    getTableCounters(ODBCConnection) = Result :-
        Stmt = ODBCConnection:execDirect(sql_GetTableCounters),
        Result =
            [ tuple(TableName, Counter) ||
                Stmt:fetch_nd(),
                TableName = Stmt:getColumnValue_string(1),
                Counter = Stmt:getColumnValue_integer(2)
            ],
        Stmt:free().

%===================================================================================================
% SSE Notification
%==================================================================================================
class predicates
    sse_notifyTableUpdated : (string TableName, integer Counter).
clauses
    setSSEHandler(Handler) :-
        sseHandler := Handler.

    sse_notifyTableUpdated(TableName, Counter) :-
        if not(isErroneous(sseHandler)) then
            Json = jsonObject::new(),
            Json:set_string("table", TableName),
            Json:set_integer("counter", Counter),
            _F = sseHandler:notify_json("tableUpdate", json::o(Json))
        end if.

clauses
    sse_NotifyWorkspaceUpdated(ODBCConnection, WSID) :-
        if not(isErroneous(sseHandler)) then
            tuple(__Name, __DirId, __Owner, __DateCreated, DateUpdated, UpdatedByVal, _) = wsManager::getInfo(ODBCConnection, WSID),
            Json = jsonObject::new(),
            Json:set_integer("ws", WSID),
            Json:set_string("dateUpdated", iso8601::formatAsISO8601DateTime(DateUpdated)),
            if UpdatedByVal = integer(UpdatedBy) then
                Json:set_integer("updatedBy", UpdatedBy)
            end if,
            _F = sseHandler:notify_json("wsUpdate", json::o(Json))
        end if.

end implement tableDispatcher
