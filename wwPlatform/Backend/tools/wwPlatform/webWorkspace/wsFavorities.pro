% Copyright PDC

namespace wwPlatform

implement wsFavorities
    open core, common, pfc\log\

%=====================================================================================================
% Initialization
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init wsFavorities"),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites, clearCache),
        UserStore:addUserDeleteListener(onUserDelete),
        wsManager::addDeleteListener(onWSDelete),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% cache handling; should be safe!
%    - Cleared when recent ws tablem users or workspaces are updated in another process
%    - Content cleared on all update operations
%    - Updated on read operation
%=====================================================================================================
class facts
    favoritiesCache : mapM{integer UserID, fvTuple*} := mapM_redBlack_cas::new().

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        favoritiesCache:clear().

%=====================================================================================================
% Return the list of Favorites
%=====================================================================================================
constants
    sql_Get : string = "SELECT wSID,name FROM wwWorkSpaceFavorites WHERE userID =?".

clauses
    get(ODBCConnection, UserID) = List :-
        if List = favoritiesCache:tryGet(UserID) then
        else
            Stmt = ODBCConnection:execDirect(sql_Get, [integer(UserID)]),
            try
                if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                    Stmt:bindCol_string(2, 1024)
                end if,
                List =
                    [ favorite(WSID, Name) ||
                        Stmt:fetch_nd(),
                        WSId = Stmt:getColumnValue_integer(1),
                        Name = Stmt:getColumnValue_string(2)
                    ]
            finally
                Stmt:free()
            end try,
            favoritiesCache:set(UserID, List)
        end if.

%=====================================================================================================
% Add a Workspace to the favorites list
%=====================================================================================================
constants
    sql_Add : string = "INSERT INTO wwWorkSpaceFavorites (userID,wSID,name) VALUES (?,?,?)".
    sql_AddSystemVersioned : string = "INSERT INTO wwWorkSpaceFavorites (userID,wSID,name, SysUser) VALUES (?,?,?,?)".

clauses
    add(ODBCConnection, UserID, WSID, Name) :-
        if appPermissions::hasPermission(ODBCConnection, UserID, appPermissions::permission_ShowFavourites) then
            checkNameLength(Name),
            checkNotExistAlready(ODBCConnection, UserID, WSID),
            checkNameNotExistAlready(ODBCConnection, UserID, Name),
            favoritiesCache:removeKey(UserID),
            if dataSources::isSysUserExists(ODBCConnection, "wwWorkSpaceFavorites") then
                ODBCConnection:execCommand(sql_AddSystemVersioned, [integer(UserID), integer(WSID), string(Name), integer(UserID)])
            else
                ODBCConnection:execCommand(sql_Add, [integer(UserID), integer(WSID), string(Name)])
            end if,
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites)
        end if.

%=====================================================================================================
% Rename a Favorite
%=====================================================================================================
constants
    sql_Rename : string = "UPDATE wwWorkSpaceFavorites SET name=? WHERE userID=? AND wSID=?".
    sql_RenameSystemVersioned : string = "UPDATE wwWorkSpaceFavorites SET name=?, SysUser=? WHERE userID=? AND wSID=?".

clauses
    rename(ODBCConnection, UserID, WSID, Name) :-
        checkNameLength(Name),
        checkExist(ODBCConnection, UserID, WSID),
        checkNameNotExistAlready(ODBCConnection, UserID, Name),
        favoritiesCache:removeKey(UserID),
        if dataSources::isSysUserExists(ODBCConnection, "wwWorkSpaceFavorites") then
            ODBCConnection:execCommand(sql_RenameSystemVersioned, [string(Name), integer(UserID), integer(UserID), integer(WSID)])
        else
            ODBCConnection:execCommand(sql_Rename, [string(Name), integer(UserID), integer(WSID)])
        end if,
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites).

%=====================================================================================================
% Delete a Favorite
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwWorkSpaceFavorites WHERE userID=? AND wSID=?".

clauses
    delete(ODBCConnection, UserID, WSID) :-
        checkExist(ODBCConnection, UserID, WSID),
        favoritiesCache:removeKey(UserID),
        ODBCConnection:execCommand(sql_Delete, [integer(UserID), integer(WSID)]),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites).

%=====================================================================================================
% Clean-up after User delete
%=====================================================================================================
constants
    sql_onUserDelete : string = "DELETE FROM wwWorkSpaceFavorites WHERE userID=?".

class predicates
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    onUserDelete(ODBCConnection, UserID, _) :-
        favoritiesCache:removeKey(UserID),
        ODBCConnection:execCommand(sql_onUserDelete, [integer(UserID)]),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites).

%=====================================================================================================
% Clean-up after WS delete
%=====================================================================================================
constants
    sql_onWSDelete : string = "DELETE FROM wwWorkSpaceFavorites WHERE wSID=?".

class predicates
    onWSDelete : (odbcConnection, integer WSID).
clauses
    onWSDelete(ODBCConnection, WSID) :-
        ODBCConnection:execCommand(sql_onWSDelete, [integer(WSID)]),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceFavorites),
        favoritiesCache:clear().

%=====================================================================================================
% Utility Predicates
%=====================================================================================================
class predicates
    checkNameNotExistAlready : (odbcConnection, integer UserID, string Name).
clauses
    checkNameNotExistAlready(ODBCConnection, UserID, Name) :-
        if favorite(_, Name) in get(ODBCConnection, UserID) then
            serviceException::userError("Favorite does already exist")
        end if.

class predicates
    checkNotExistAlready : (odbcConnection, integer UserID, integer WSID).
clauses
    checkNotExistAlready(ODBCConnection, UserID, WSID) :-
        if favorite(WSID, _) in get(ODBCConnection, UserID) then
            serviceException::userError("Favorite does already exist")
        end if.

class predicates
    checkExist : (odbcConnection, integer UserID, integer WSID).
clauses
    checkExist(ODBCConnection, UserID, WSID) :-
        if not(favorite(WSID, _) in get(ODBCConnection, UserID)) then
            serviceException::userErrorf("Favorite does not exist")
        end if.

%=====================================================================================================
% Validate database
%=====================================================================================================
constants
    sql_GetAllUsers : string = "SELECT DISTINCT userID FROM wwWorkSpaceFavorites".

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
            Stmt:closeCursor()
        end try.

class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(ODBCConnection, UserStore) :-
        UsersIDList = UserStore:getAllUsers(ODBCConnection),
        IDList = getIDListFromDB(ODBCConnection, sql_GetAllUsers),
        if ID in IDList and not(ID in UsersIDList) then
            log::writef(log::error, "wwWorkSpaceFavorites refers to not existing User IDs")
        end if.

end implement wsFavorities
