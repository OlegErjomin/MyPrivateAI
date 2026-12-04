% Copyright PDC

namespace wwPlatform

implement wsRecent
    open core, appPermissions, pfc\log\

constants
    maxNoOfRecent : integer = 5.

%=====================================================================================================
% Initialization
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init wsRecent"),
        cleanTable(ODBCConnection),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceRecent, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces, clearCache),
        UserStore:addUserDeleteListener(onUserDelete),
        wsManager::addOpenListener(onWorkSpaceOpen),
        wsManager::addDeleteListener(onWorkSpaceDelete),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% Leave no more than maxNoOfRecent in the table
%=====================================================================================================
constants
    sqlCleanTableMSSQL : string =
        ";with temp as(select userID, wSID, timeAccessed from (select ROW_NUMBER() over (partition by userID order by timeAccessed desc) as RowNumber, userID, wSID, timeAccessed from wwWorkSpaceRecent) as a where RowNumber > %)"
        "delete from wwWorkSpaceRecent from wwWorkSpaceRecent A inner join temp B on A.wSID = B.wSID".
    sqlCleanTableOracle : string =
        "delete from WWWORKSPACERECENT WHERE rowid NOT IN"
        " (SELECT rowid FROM (SELECT rowid FROM WWWORKSPACERECENT ORDER BY timeAccessed DESC) WHERE rownum <= %);".
    sqlCleanTablePostgreSQL : string =
        "DELETE FROM WWWORKSPACERECENT WHERE ctid NOT IN (SELECT ctid FROM WWWORKSPACERECENT ORDER BY timeAccessed DESC LIMIT %);".

class predicates
    cleanTable : (odbcConnection ODBCConnection).
clauses
    cleanTable(ODBCConnection) :-
        SQLServerType = dbmanagement::getServerType(ODBCConnection),
        Temp =
            if SQLServerType = dbmanagement::ms_sql then
                sqlCleanTableMSSQL
            elseif SQLServerType = dbmanagement::oracle then
                sqlCleanTableOracle
            else
                sqlCleanTablePostgreSQL
            end if,
        SQLCommand = string::format(Temp, maxNoOfRecent),
        ODBCConnection:execCommand(SQLCommand).

%=====================================================================================================
% Cache handling
%    - Cleared when recent ws tablem users or workspaces are updated in another process
%    - Updated on OpenWS events, this is harmless even if transactions should be rolled back
%=====================================================================================================
class facts
    recentsCache : mapM{integer UserID, tuple{gmtTimeValue TimeAccessed, integer WSID}*} := mapM_redBlack_cas::new().

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        recentsCache:clear().

%=====================================================================================================
% Get the list of recent opened Workspaces for GUI when the user actually wants to open this list
% This is a seldom operation so here we just obtain results from SQL server...
%=====================================================================================================
constants
    sql_GetRecentsList : string = @"SELECT wwWorkSpaceRecent.wSID, wwWorkspaces.name, wwWorkspaces.dirID
                                                    FROM wwWorkSpaceRecent,wwWorkspaces WHERE wwWorkSpaceRecent.userID =?
                                                    AND wwWorkSpaceRecent.wSID=wwWorkspaces.wSID
                                                    ORDER BY wwWorkSpaceRecent.timeAccessed DESC".

clauses
    get(ODBCConnection, UserID) = ResultList :-
        Stmt = ODBCConnection:execDirect(sql_GetRecentsList, [integer(UserID)]),
        try
            if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024)
            end if,
            List1 =
                [ tuple(WSID, Name, DirID) ||
                    Stmt:fetch_nd(),
                    WSId = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2),
                    DirId = Stmt:getColumnValue_integer(3)
                ]
        finally
            Stmt:free()
        end try,
        ResultList =
            [ recent(WSID, Name, DirID, DirPath) ||
                tuple(WSID, Name, DirID) in List1,
                DirPath = dirManager::getPath(ODBCConnection, DirID)
            ].

%=====================================================================================================
% Get the list of recent WS from cache, or load into cache
%=====================================================================================================
constants
    sql_GetRecentsCachedList : string = "SELECT wSID, timeAccessed FROM wwWorkSpaceRecent WHERE userID=?".

class predicates
    getRecentsCachedList : (odbcConnection ODBCConnection, integer UserID) -> tuple{gmtTimeValue TimeStamp, integer WSID}*.
clauses
    getRecentsCachedList(ODBCConnection, UserID) = List :-
        if List = recentsCache:tryGet(UserID) then
        else
            Stmt = ODBCConnection:execDirect(sql_GetRecentsCachedList, [integer(UserID)]),
            try
                List =
                    [ tuple(TimeAccessed, WSID) ||
                        Stmt:fetch_nd(),
                        WSId = Stmt:getColumnValue_integer(1),
                        TimeAccessed = Stmt:getColumnValue_gmtTimeValue(2)
                    ]
            finally
                Stmt:free()
            end try,
            recentsCache:set(UserID, List)
        end if.

%=====================================================================================================
% onWorkSpaceOpen - is called, when user opens a workspace - update both DB and cache
%=====================================================================================================
constants
    sql_CreateRecent : string = "INSERT INTO wwWorkSpaceRecent (userID,wSID,timeAccessed) VALUES (?,?,?)".
    sql_CreateRecentSystemVersioned : string = "INSERT INTO wwWorkSpaceRecent (userID,wSID,timeAccessed, SysUser) VALUES (?,?,?,?)".
    sql_delRecent : string = "DELETE FROM wwWorkSpaceRecent WHERE userID=? AND wSID=?".
    sql_UpdateTimeStamp : string = "UPDATE wwWorkSpaceRecent SET timeAccessed=? WHERE userID =? AND wSID=?".
    sql_UpdateTimeStampSystemVersioned : string = "UPDATE wwWorkSpaceRecent SET timeAccessed=?, SysUser=? WHERE userID =? AND wSID=?".

class predicates
    onWorkSpaceOpen : (odbcConnection, integer UserID, integer WSID, boolean AddToRecent).
clauses
    onWorkSpaceOpen(ODBCConnection, UserID, WSID, AddToRecent) :-
        if true = AddToRecent and hasPermission(ODBCConnection, UserID, permission_ShowRecent) then
            Now = time::getCurrentGmtTimeValue(),
            OldRecentList = getRecentsCachedList(ODBCConnection, UserID),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            if tuple(_, WSID) in OldRecentList then
                if dataSources::isSysUserExists(ODBCConnection, "wwWorkSpaceRecent") then
                    ODBCConnection:execCommand(sql_UpdateTimeStampSystemVersioned,
                        [gmtTimeValue(Now), integer(UserID), integer(UserID), integer(WSID)])
                else
                    ODBCConnection:execCommand(sql_UpdateTimeStamp, [gmtTimeValue(Now), integer(UserID), integer(WSID)])
                end if,
                OldRecentListUpdated =
                    [ tuple(Time, WS) ||
                        tuple(Time, WS) in OldRecentList,
                        WS <> WSID
                    ]
            else
                if list::length(OldRecentList) >= maxNoOfRecent and OldRecentList = [tuple(_, FirstWSId) | OldRecentListUpdated] then
                    ODBCConnection:execCommand(sql_delRecent, [integer(UserID), integer(FirstWSId)])
                else
                    OldRecentListUpdated = OldRecentList
                end if,
                try
                    if dataSources::isSysUserExists(ODBCConnection, "wwWorkSpaceRecent") then
                        ODBCConnection:execCommand(sql_CreateRecentSystemVersioned,
                            [integer(UserID), integer(WSID), gmtTimeValue(Now), integer(UserID)])
                    else
                        ODBCConnection:execCommand(sql_CreateRecent, [integer(UserID), integer(WSID), gmtTimeValue(Now)])
                    end if
                catch _ do
                    % Optimistic strategy, Ignore eventual claches this is safe for the Recent handling
                    succeed
                end try
            end if,
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceRecent),
            NewRecentList = list::append(OldRecentListUpdated, [tuple(Now, WSID)]),
            recentsCache:set(UserID, NewRecentList)
        end if.

%=====================================================================================================
% Clean-up after deletion of a User
%=====================================================================================================
constants
    sql_userDeleteAction : string = "DELETE FROM wwWorkSpaceRecent WHERE userID=?".

class predicates
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    onUserDelete(ODBCConnection, UserID, _) :-
        ODBCConnection:execCommand(sql_userDeleteAction, [integer(UserID)]),
        recentsCache:removeKey(UserID),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceRecent).

%=====================================================================================================
% When a WS is deleted, remove this WS from all users
%=====================================================================================================
constants
    sql_wsDeleteAction : string = "DELETE FROM wwWorkSpaceRecent WHERE wSID=?".

class predicates
    onWorkSpaceDelete : (odbcConnection, integer WSID).
clauses
    onWorkSpaceDelete(ODBCConnection, WSID) :-
        ODBCConnection:execCommand(sql_wsDeleteAction, [integer(WSID)]),
        recentsCache:clear(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceRecent).

%=====================================================================================================
% Validate database
%=====================================================================================================
constants
    sql_GetAllUsers : string = "SELECT DISTINCT userID FROM wwWorkSpaceRecent".

class predicates
    getIDListFromDB : (odbcConnection ODBCConnection, string SQLQuery) -> integer* IdList.
clauses
    getIDListFromDB(ODBCConnection, SQLQuery) = IDList :-
        Stmt = ODBCConnection:execDirect(SQLQuery, []),
        try
            IDList =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1),
                    ID <> 0
                ]
        finally
            Stmt:free()
        end try.

class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(ODBCConnection, UserStore) :-
        UsersIDList = UserStore:getAllUsers(ODBCConnection),
        IDList = getIDListFromDB(ODBCConnection, sql_GetAllUsers),
        if ID in IDList and not(ID in UsersIDList) then
            log::writef(log::error, "wwWorkSpaceRecent refers to not existing User IDs")
        end if.

end implement wsRecent
