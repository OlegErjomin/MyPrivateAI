% Copyright PDC

namespace wwPlatform

implement appPermissions
    open core, appPermissionsDefinition, pfc\log, json

class facts
    userStore : userstore := erroneous.

%=====================================================================================================
% Initialize
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init AppPermissions"),
        userStore := UserStore,
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwAppPermissions, clearAllCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearUserMap),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, clearUserMap),
        UserStore:addUserDeleteListener(removeUserAction),
        UserStore:addUserGroupDeleteListener(removeGroupAction),
        UserStore:addUserGroupUpdateListener(groupUpdatedAction),
        UserStore:addUserGroupsUpdateListener(groupsUpdatedAction),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
%
% Cache Handling
%
%=====================================================================================================
domains
    permissionTable = mapM{integer UserOrGroup, integer* PermissionList}.

class facts
    userMapToPermissions : mapM{integer User, integer* PermissionList} := mapM_redBlack_cas::new().
    permissionsTableCache : permissionTable := erroneous.
    cs : criticalSection := criticalSection::new() [immediate].

%=====================================================================================================
% Clear cache because permission DB has been updated
%=====================================================================================================
class predicates
    clearUserMap : (_).
clauses
    clearUserMap(_) :-
        userMapToPermissions:clear().

%=====================================================================================================
% Clear all cache
%=====================================================================================================
class predicates
    clearAllCache : (odbcConnection).
clauses
    clearAllCache(ODBCConnection) :-
        permissionsTableCache := erroneous,
        clearUserMap(ODBCConnection).

%=====================================================================================================
% Reload Permission table
%=====================================================================================================
class predicates
    readPermissionsTable : (odbcConnection) -> permissionTable.
clauses
    readPermissionsTable(ODBCConnection) = DBCache :-
        cs:enter(),
        if isErroneous(permissionsTableCache) then
            DBCache = mapM_redBlack::new(),
            Stmt = ODBCConnection:execDirect(sql_GetAllPermissions),
            try
                foreach Stmt:fetch_nd() do
                    Permission = Stmt:getColumnValue_integer(1),
                    GroupOrUserID = Stmt:getColumnValue_integer(2),
                    if OldValue = DBCache:tryGet(GroupOrUserID) then
                        DBCache:set(GroupOrUserID, [Permission | OldValue])
                    else
                        DBCache:set(GroupOrUserID, [Permission])
                    end if
                end foreach
            finally
                Stmt:free()
            end try,
            permissionsTableCache := DBCache
        else
            DBCache = permissionsTableCache
        end if,
        cs:leave().

%=====================================================================================================
% getPermissionDefinitions
%=====================================================================================================
clauses
    getPermissionDefinitions() = appPermissionDefinitions.

%=====================================================================================================
% errorIfPermissionUnknown
%=====================================================================================================
class predicates
    errorIfPermissionUnknown : (permissionID PermissionID).
clauses
    errorIfPermissionUnknown(PermissionID) :-
        if not(p(PermissionID, _, _) in appPermissionDefinitions) then
            serviceException::frontendErrorf("PermissionID='%' is not defined", PermissionID)
        end if.

%=====================================================================================================
% Get list of users/groups IDs for a given permission
%=====================================================================================================
constants
    sql_GetUsersAndGroups = "SELECT groupOrUserID FROM wwAppPermissions WHERE permissionId=?".

clauses
    getUsersAndGroupsForPermission(ODBCConnection, PermissionID) = UsersOrGroupsIDs :-
        Stmt = ODBCConnection:execDirect(sql_GetUsersAndGroups, [integer(PermissionID)]),
        try
            UsersOrGroupsIDs =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Get existing assignments for all Permissions for editing in GUI
%=====================================================================================================
constants
    sql_GetAllPermissions = "SELECT permissionId, groupOrUserID FROM wwAppPermissions".

clauses
    getAllPermissions(ODBCConnection) = List :-
        PermissionMap = mapM_redBlack_cas::new(),
        Stmt = ODBCConnection:execDirect(sql_GetAllPermissions),
        try
            foreach Stmt:fetch_nd() do
                PermissionID = Stmt:getColumnValue_integer(1),
                UserOrGroupID = Stmt:getColumnValue_integer(2),
                if Value = PermissionMap:tryGet(PermissionID) then
                    PermissionMap:set(PermissionID, [UserOrGroupID | Value])
                else
                    PermissionMap:set(PermissionID, [UserOrGroupID])
                end if
            end foreach
        finally
            Stmt:free()
        end try,
        List = [ X || X = PermissionMap:getAll_nd() ].

%=====================================================================================================
% setPermissions
%=====================================================================================================
constants
    sql_AddPermission = "INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (?,?)".
    sql_AddPermissionSystemVersioned = "INSERT INTO wwAppPermissions(groupOrUserID,permissionId, SysUser) VALUES (?,?,?)".
    sql_DeletePermissionID = "DELETE FROM wwAppPermissions WHERE permissionId=?".

clauses
    setUsersAndGroupsForPermission(ODBCConnection, CurrentUser, PermissionID, UserOrGroupIDs) :-
        errorIfPermissionUnknown(PermissionID),
        ODBCConnection:execCommand(sql_DeletePermissionID, [integer(PermissionID)]),
        foreach UserOrGroupID in UserOrGroupIDs do
            if dataSources::isSysUserExists(ODBCConnection, "wwAppPermissions") then
                ODBCConnection:execCommand(sql_AddPermissionSystemVersioned, [integer(UserOrGroupID), integer(PermissionID), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_AddPermission, [integer(UserOrGroupID), integer(PermissionID)])
            end if
        end foreach,
        clearAllCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwAppPermissions).

%=====================================================================================================
% removeUserOrGroupPermissions - Delete Permissions for a User or a Group
%=====================================================================================================
class predicates
    removeUserAction : (odbcConnection ODBCConnection, integer UserID, integer _CurrentUser).
clauses
    removeUserAction(ODBCConnection, UserID, _CurrentUser) :-
        removeUserOrGroup(ODBCConnection, UserID).

class predicates
    removeGroupAction : (odbcConnection ODBCConnection, integer GroupID).
clauses
    removeGroupAction(ODBCConnection, GroupID) :-
        removeUserOrGroup(ODBCConnection, -GroupID).

constants
    sql_removeUserOrGroupPermissions : string = "DELETE FROM wwAppPermissions WHERE groupOrUserID=?".

class predicates
    removeUserOrGroup : (odbcConnection ODBCConnection, integer UserOrGroupID).
clauses
    removeUserOrGroup(ODBCConnection, UserOrGroupID) :-
        ODBCConnection:execCommand(sql_removeUserOrGroupPermissions, [integer(UserOrGroupID)]),
        clearUserMap(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwAppPermissions).

%=====================================================================================================
% Groups content updated - just clear opur cache for now...
%=====================================================================================================
class predicates
    groupUpdatedAction : (odbcConnection ODBCConnection, integer GroupID).
    groupsUpdatedAction : (odbcConnection ODBCConnection).

clauses
    groupUpdatedAction(ODBCConnection, _) :-
        clearUserMap(ODBCConnection).

    groupsUpdatedAction(ODBCConnection) :-
        clearUserMap(ODBCConnection).

%=====================================================================================================
% Return a list of permissions for a given User
%=====================================================================================================
clauses
    getUserPermissions(ODBCConnection, User) = PermissionList :-
        if PermissionList = userMapToPermissions:tryGet(User) then
        else
            GroupList1 = userStore:getGroupsWhereMemberBelongs(ODBCConnection, User),
            GroupList = list::removeDuplicates(GroupList1),
            GroupListNegative = [ -Group || Group in GroupList ],
            UserOrGroupList = [User | GroupListNegative],
            PermissionTable = readPermissionsTable(ODBCConnection),
            PermissionList =
                [ Permission ||
                    UserOrGroup in UserOrGroupList,
                    PermissionList = PermissionTable:tryGet(UserOrGroup),
                    Permission in PermissionList
                ],
            userMapToPermissions:set(User, PermissionList)
        end if.

%=====================================================================================================
% Check if permission is Granted - otherwise FAIL
%=====================================================================================================
clauses
    hasPermission(ODBCConnection, UserID, Permission) :-
        UserPermissions = getUserPermissions(ODBCConnection, UserID),
        Permission in UserPermissions.

%=====================================================================================================
% Check if permission is Granted - otherwise invoke error
%=====================================================================================================
clauses
    checkPermission(ODBCConnection, UserID, Permission) :-
        if UserID >< 0 and not(hasPermission(ODBCConnection, UserID, Permission)) then
            if p(Permission, _, PermissionText) in appPermissionDefinitions then
                serviceException::userErrorf("Error: This operation require '%' permission!", PermissionText)
            else
                serviceException::frontendErrorf("Unknown permissionID: %", Permission)
            end if
        end if.

%=====================================================================================================
% Validate Permissions
%=====================================================================================================
class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(ODBCConnection, UserStore) :-
        PermissionTable = readPermissionsTable(ODBCConnection),
        if tuple(_, PermissionList) in PermissionTable %
            and
            ID in PermissionList %
            and
            (ID > permission_LastPermission
                or ID <= 0 %
                ) and
            [] = wwPlatform\appPermissionsDefinition::extPermissionDefinitions
        then
            log::writef(log::error, "Invalid permission ID(%d) in wwAppPermissions database!", ID)
        end if,
        GroupsList = UserStore:getAllGroups(ODBCConnection),
        UsersList = UserStore:getAllUsers(ODBCConnection),
        if tuple(UserOrGroup, _) in PermissionTable and not((UserOrGroup in UsersList or -UserOrGroup in GroupsList)) then
            log::writef(log::error, "wwAppPermissions refers to not existing User/Group IDs!")
        end if.

%=====================================================================================================
% Export/Import App Permissions
%=====================================================================================================
clauses
    export(ODBCConnection) = a(JSONLIST) :-
        Permissions = getAllPermissions(ODBCConnection),
        JSONLIST =
            [ o(APObject) ||
                tuple(Permission, UserAndGroupsList) in Permissions,
                APObject = jsonObject::new(),
                APObject:set_integer("permission", Permission),
                Users =
                    [ s(UserEmail) ||
                        UserID in UserAndGroupsList,
                        UserID > 0,
                        try
                            User = userStore:getUserById(ODBCConnection, UserID),
                            UserEmail = User:eMail
                        catch _ do
                            fail
                        end try
                    ],
                Groups =
                    [ s(GroupName) ||
                        Group in UserAndGroupsList,
                        Group < 0,
                        try
                            GroupName = userStore:getGroupName(ODBCConnection, -Group)
                        catch _ do
                            fail
                        end try
                    ],
                APObject:set_array("Users", Users),
                APObject:set_array("Groups", Groups)
            ].

clauses
    import(ODBCConnection, ImportAsJSON) = Messages :-
        try
            Messages = setM_redBlack::new(),
            PermissionMap = mapM_redBlack_cas::new(),
            if a(List) = ImportAsJSON then
                foreach V in List do
                    if V = o(O) and Permission = O:tryGet_integer("permission") then
                        UserList =
                            if Users = O:tryGet_array("Users") then
                                [ UserID ||
                                    s(UserEmail) in Users,
                                    U = userStore:tryGetUserByEmail(ODBCConnection, UserEmail, false),
                                    UserID = U:id
                                ]
                            else
                                []
                            end if,
                        GroupList =
                            if Groups = O:tryGet_array("Groups") then
                                [ -GroupID ||
                                    s(GroupName) in Groups,
                                    GroupID = userStore:getGroupId(ODBCConnection, GroupName)
                                ]
                            else
                                []
                            end if,
                        UserOrGroupList = list::append(UserList, GroupList),
                        PermissionMap:set(Permission, UserOrGroupList)
                    end if
                end foreach,
                PermissionDefinitionList = getPermissionDefinitions(),
                foreach p(PermissionID, _Name, PermissionDescription) in PermissionDefinitionList do
                    UserOrGroups = if UorG = PermissionMap:tryGet(PermissionID) then UorG else [] end if,
                    setUsersAndGroupsForPermission(ODBCConnection, userStore::user_administrator, PermissionID, UserOrGroups),
                    Error = false,
                    Msg = string::format("Application Permission '%s'  updated", PermissionDescription),
                    Messages:insert(tuple(Error, Msg))
                end foreach
            else
                exception::raise_DefiniteUser("Invalid format for Application Permissions Import")
            end if
        catch TraceId do
            exception::continue_unknown(TraceId)
        finally
            clearAllCache(ODBCConnection)
        end try.

end implement appPermissions
