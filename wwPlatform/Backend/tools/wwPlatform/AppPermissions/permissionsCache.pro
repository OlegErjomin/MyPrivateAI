% Copyright (c) Prolog Development Center A/S

implement permissionsCache
    open core

class facts
    userStore : security\userstore := erroneous.
    userMapCache : mapM{integer User, integer* PermissionList} := mapM_redBlack::new().
    dbCache : mapM{integer UserOrGroup, integer* PermissionList} := erroneous.

%=====================================================================================================
% Initialize
%=====================================================================================================
clauses
    init(UserStore) :-
        userStore := UserStore.

%=====================================================================================================
% Return a list of permissions for a given User
%=====================================================================================================
clauses
    getUserPermissions(ODBCConnection, User) = PermissionList :-
        if PermissionList = userMapCache:tryGet(User) then
        else
            GroupList = userStore:getGroupsWhereMemberBelongs(ODBCConnection, User),
            GroupListNegative = [ -Group || Group in GroupList ],
            UserOrGroupList = [User | GroupListNegative],
            if isErroneous(dbCache) then
                readPermissionsTable(ODBCConnection)
            end if,
            PermissionList =
                [ Permission ||
                    ID in UserOrGroupList,
                    PermissionList = dbCache:tryGet(ID),
                    Permission in PermissionList
                ],
            userMapCache:set(User, PermissionList)
        end if.

%=====================================================================================================
% Clear cache because permission DB has been updated
%=====================================================================================================
clauses
    clearUserMap(_) :-
        userMapCache:clear().

%=====================================================================================================
% Clear all cache
%=====================================================================================================
clauses
    clearAll(_) :-
        dbCache := erroneous,
        userMapCache:clear().

%=====================================================================================================
% Reload Permission table
%=====================================================================================================
constants
    sql_GetAllPermissions = "SELECT permissionID, groupOrUserID FROM wwGlobalPermissions".

class predicates
    readPermissionsTable : (odbcConnection).
clauses
    readPermissionsTable(ODBCConnection) :-
        dbCache := mapM_redBlack::new(),
        Stmt = ODBCConnection:execDirect(sql_GetAllPermissions),
        foreach Stmt:fetch_nd() do
            Permission = Stmt:getColumnValue_integer(1),
            GroupOrUserID = Stmt:getColumnValue_integer(2),
            if OldValue = dbCache:tryGet(GroupOrUserID) then
                dbCache:set(GroupOrUserID, [Permission | OldValue])
            else
                dbCache:set(GroupOrUserID, [Permission])
            end if
        end foreach.

end implement permissionsCache
