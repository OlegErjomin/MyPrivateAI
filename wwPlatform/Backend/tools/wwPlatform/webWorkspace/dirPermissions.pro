% Copyright PDC

namespace wwPlatform

implement dirPermissions
    open core, pfc\log\

%=====================================================================================================
% Initialization
%=====================================================================================================
class facts
    userStore : userstore := erroneous.

clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init dirPermissions"),
        userStore := UserStore,
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirPermissions, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, clearCache),
        dirManager::addDeleteListener(onDirDelete),
        UserStore:addUserDeleteListener(onUserDelete),
        UserStore:addUserGroupBeforeDeleteListener(beforeUserGroupDelete),
        UserStore:addUserGroupDeleteListener(onUserGroupDelete),
        UserStore:addUserGroupUpdateListener({ (O, _) :- clearCache(O) }),
        UserStore:addUserGroupsUpdateListener(clearCache),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% cache handling
% There are few dirpermission entries, so the table is loaded into a memory collection during any first read operation
% All updates to the tree will clear the Cache
%
% There might be a lot of users and a map of(Dir,User)->EffectivePermisison is built up during ussage
%=====================================================================================================
domains
    permissionsTable = tuple{integer Dir, integer User, unsigned PermissionAdded, unsigned PermissionDeleted}*.

class facts
    permissionsCache : mapM{tuple{integer Dir, integer User}, unsigned Permission} := mapM_redBlack_cas::new().
    tableCache : permissionsTable := erroneous.
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        cs:enter(),
        permissionsCache:clear(),
        tableCache := erroneous,
        cs:leave().

constants
    sql_GetAll : string = @"SELECT wwDirPermissions.userID, dirID, permissionsAdded, permissionsDenied FROM wwDirPermissions
     LEFT JOIN wwUsers on wwUsers.userId=wwDirPermissions.userID
	 WHERE wwUsers.isActive =1 or wwUsers.isActive is NULL".

class predicates
    getTableCache : (odbcConnection) -> permissionsTable.
clauses
    getTableCache(ODBCConnection) = TableCache :-
        cs:enter(),
        if isErroneous(tableCache) then
            Stmt = ODBCConnection:execDirect(sql_GetAll),
            try
                TableCache =
                    [ tuple(Dir, User, PermissionsAdded, PermissionsDenied) ||
                        Stmt:fetch_nd(),
                        User = Stmt:getColumnValue_integer(1),
                        Dir = Stmt:getColumnValue_integer(2),
                        PermissionsAdded = convert(unsigned, Stmt:getColumnValue_integer(3)),
                        PermissionsDenied = convert(unsigned, Stmt:getColumnValue_integer(4))
                    ]
            finally
                Stmt:free()
            end try,
            tableCache := TableCache
        else
            TableCache = tableCache
        end if,
        cs:leave().

class predicates
    handleUpdates : (odbcConnection).
clauses
    handleUpdates(ODBCConnection) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirPermissions).

%=====================================================================================================
% Action before UserGroup is deleted: Check that no permissions are assigned to the group
%=====================================================================================================
constants
    sql_userGroupBeforeDeleteAction =
        "SELECT wwDirTree.name From wwDirTree, wwDirPermissions WHERE wwDirTree.dirID=wwDirPermissions.dirID AND wwDirPermissions.userID=?".

class predicates
    beforeUserGroupDelete : (odbcConnection, integer GroupId).
clauses
    beforeUserGroupDelete(ODBCConnection, GroupID) :-
        Stmt = ODBCConnection:execDirect(sql_userGroupBeforeDeleteAction, [integer(-GroupID)]),
        try
            if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 1024)
            end if,
            DirListWithReferences =
                [ GroupName ||
                    Stmt:fetch_nd(),
                    GroupName = Stmt:getColumnValue_string(1)
                ]
        finally
            Stmt:free()
        end try,
        if list::length(DirListWithReferences) > 0 then
            serviceException::userErrorf("Error Group refered in permissions for the folder(s): %", toString(DirListWithReferences))
        end if.

%=====================================================================================================
% Action when Dir is deleted: Delete all Permissions for the Dir
%=====================================================================================================
constants
    sql_dirDeleteAction : string = "DELETE FROM wwDirPermissions WHERE dirID=?".

class predicates
    onDirDelete : (odbcconnection, integer Dir).
clauses
    onDirDelete(ODBCConnection, Dir) :-
        if tuple(Dir, _, _, _) in getTableCache(ODBCConnection) then
            ODBCConnection:execCommand(sql_dirDeleteAction, [integer(Dir)]),
            handleUpdates(ODBCConnection)
        else
            permissionsCache:clear()
        end if.

%=====================================================================================================
% Action when a User is deleted: remove all permissions for the User
%=====================================================================================================
class predicates
    onUserDelete : (odbcconnection, integer User, integer CurrentUser).
clauses
    onUserDelete(ODBCConnection, User, _) :-
        removeAllUserOrGroupPermissions(ODBCConnection, User).

%=====================================================================================================
% Action when a UserGroup is deleted: remove all permissions for the group
%=====================================================================================================
class predicates
    onUserGroupDelete : (odbcconnection, integer Group).
clauses
    onUserGroupDelete(ODBCConnection, Group) :-
        removeAllUserOrGroupPermissions(ODBCConnection, -Group).

%=====================================================================================================
% Local common predicate to remove permisisons for a User or a UserGroup
%=====================================================================================================
constants
    sql_removeAllUserOrGroupPermissions : string = "DELETE FROM wwDirPermissions WHERE userID=?".

class predicates
    removeAllUserOrGroupPermissions : (odbcconnection, integer UserOrGroup).
clauses
    removeAllUserOrGroupPermissions(ODBCConnection, UserOrGroup) :-
        if tuple(_, UserOrGroup, _, _) in getTableCache(ODBCConnection) then
            ODBCConnection:execCommand(sql_removeAllUserOrGroupPermissions, [integer(UserOrGroup)]),
            handleUpdates(ODBCConnection)
        else
            permissionsCache:clear()
        end if.

%=====================================================================================================
% set a User's Permissions for a Dir
%=====================================================================================================
constants
    sql_GetDirUserPermissions : string = "SELECT permissionsAdded FROM wwDirPermissions WHERE dirID=? AND userID=?".
    sql_UpdateDirUserPermissions : string = "UPDATE wwDirPermissions SET permissionsAdded=? WHERE dirID=? AND userID=?".
    sql_UpdateDirUserPermissionsSystemVersioned : string = "UPDATE wwDirPermissions SET permissionsAdded=?, SysUser=? WHERE dirID=? AND userID=?".
    sql_InsertDirUserPermissions : string = "INSERT INTO wwDirPermissions (dirID,userID,permissionsAdded,permissionsDenied )VALUES (?,?,?,?)".
    sql_InsertDirUserPermissionsSystemVersioned : string =
        "INSERT INTO wwDirPermissions (dirID,userID,permissionsAdded,permissionsDenied,SysUser) VALUES (?,?,?,?,?)".

clauses
    setForUser(ODBCConnection, Dir, UserID, Permissions, CurrentUser) :-
        Stmt = ODBCConnection:execDirect(sql_GetDirUserPermissions, [integer(Dir), integer(UserID)]),
        try
            if Stmt:fetch() then
                OldPermissions = convert(permissions, Stmt:getColumnValue_integer(1)),
                NewPermissions = OldPermissions ++ Permissions,
                if dataSources::isSysUserExists(ODBCConnection, "wwDirPermissions") then
                    ODBCConnection:execCommand(sql_UpdateDirUserPermissionsSystemVersioned,
                        [integer(convert(integer, NewPermissions)), integer(CurrentUser), integer(Dir), integer(UserID)])
                else
                    ODBCConnection:execCommand(sql_UpdateDirUserPermissions,
                        [integer(convert(integer, NewPermissions)), integer(Dir), integer(UserID)])
                end if
            elseif dataSources::isSysUserExists(ODBCConnection, "wwDirPermissions") then
                ODBCConnection:execCommand(sql_InsertDirUserPermissionsSystemVersioned,
                    [integer(Dir), integer(UserID), integer(convert(integer, Permissions)), integer(0), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_InsertDirUserPermissions,
                    [integer(Dir), integer(UserID), integer(convert(integer, Permissions)), integer(0)])
            end if
        finally
            Stmt:free()
        end try,
        handleUpdates(ODBCConnection).

%=====================================================================================================
% get to be used for Frontend editing purposes
%=====================================================================================================
clauses
    get(ODBCConnection, Dir) = tuple(Specific, Inherited, ReturnUserNames) :-
        [Specific | T] == getSpecificDirPermissions(ODBCConnection, Dir),
        Inherited = calculateEffectivePermissions(ODBCConnection, T),
        UserOrGroupsList =
            list::removeDuplicates(
                [ User ||
                    p(User, _) in Inherited
                    or
                    p(User, _, _) in Specific
                ]),
        UserList =
            [ User ||
                User in UserOrGroupsList,
                User > 0
            ],
        GroupList =
            [ -Group ||
                Group in UserOrGroupsList,
                Group < 0
            ],
        ReturnUserNames =
            [ tuple(UserID, Name) ||
                tuple(UserID, Name) in userStore:lookupUserNames(ODBCConnection, UserList)
                or
                tuple(GroupID, Name) in userStore:lookupGroupNames(ODBCConnection, GroupList),
                UserID = -GroupID
            ].

% For each Dir up in the Parent tree, collect the list of Additions and Denials for this Dir
constants
    sql_GetSpecificDirPermissions : string = "SELECT userID,permissionsAdded,permissionsDenied FROM wwDirPermissions WHERE dirID=?".

class predicates
    getSpecificDirPermissions : (odbcConnection, integer Dir) -> specificPermissionTuple**.
clauses
    getSpecificDirPermissions(_, 0) = [] :-
        !.

    getSpecificDirPermissions(ODBCConnection, Dir) = [SpecificPermissions | Result] :-
        Stmt = ODBCConnection:execDirect(sql_GetSpecificDirPermissions, [integer(Dir)]),
        try
            SpecificPermissions =
                [ p(UserID, PermissionsAdded, PermissionsDenied) ||
                    Stmt:fetch_nd(),
                    UserID = Stmt:getColumnValue_integer(1),
                    PermissionsAdded = convert(permissions, Stmt:getColumnValue_integer(2)),
                    PermissionsDenied = convert(permissions, Stmt:getColumnValue_integer(3))
                ]
        finally
            Stmt:free()
        end try,
        ParentID = dirManager::getParent(ODBCConnection, Dir),
        Result = getSpecificDirPermissions(ODBCConnection, ParentID).

%From the list of direct permissions, Calculate the efficient permissions
class predicates
    calculateEffectivePermissions : (odbcConnection, specificPermissionTuple**) -> inheritedPermissionTuple*.
clauses
    calculateEffectivePermissions(ODBCConnection, Input) = EffectiveUserPermissionList :-
        GroupsWithEffectToTheRestMap = collectMapForAffectedOtherMembers(ODBCConnection, Input),
        EffectiveUserPermissionMap = mapM_redBlack::new(),
        setEffectivePermissionsInMap(Input, EffectiveUserPermissionMap, GroupsWithEffectToTheRestMap),
        EffectiveUserPermissionList = [ p(UserOrGroupID, Permissions) || tuple(UserOrGroupID, Permissions) = EffectiveUserPermissionMap:getAll_nd() ].

class predicates
    setEffectivePermissionsInMap : (specificPermissionTuple**, mapM{integer User, permissions}, mapM{integer User, integer* Group}).
clauses
    setEffectivePermissionsInMap([], _, _).

    setEffectivePermissionsInMap([H | T], EffectiveUserPermissionMap, GroupsWithEffectToTheRestMap) :-
        setEffectivePermissionsInMap(T, EffectiveUserPermissionMap, GroupsWithEffectToTheRestMap),
        % Start from the Root
        foreach p(UserOrGroupID, PermissionsAdded, PermissionsDenied) in H do
            updatePermission(EffectiveUserPermissionMap, UserOrGroupID, PermissionsAdded, PermissionsDenied),
            if UserOrGroupID < 0 and AffectedOtherMembers = GroupsWithEffectToTheRestMap:tryGet(-UserOrGroupID) then
                foreach Member in AffectedOtherMembers do
                    updatePermission(EffectiveUserPermissionMap, Member, PermissionsAdded, PermissionsDenied)
                end foreach
            end if
        end foreach.

class predicates
    updatePermission : (mapM{integer User, permissions}, integer User, permissions Added, permissions Denied).
clauses
    updatePermission(Map, Member, PermissionsAdded, PermissionsDenied) :-
        if OldPermission = Map:tryGet(Member) then
            Map:set(Member, (OldPermission ++ PermissionsAdded) ** ~~PermissionsDenied)
        else
            Map:set(Member, PermissionsAdded)
        end if.

class predicates
    collectMapForAffectedOtherMembers : (odbcConnection, specificPermissionTuple**) -> mapM{integer User, integer* Group}.
clauses
    collectMapForAffectedOtherMembers(ODBCConnection, Input) = GroupsWithEffectToTheRestMap :-
        UserAndGroupList =
            list::removeDuplicates(
                [ Member ||
                    OneLevel in Input,
                    p(Member, _, _) in OneLevel
                ]),
        GroupsList =
            [ -Group ||
                Group in UserAndGroupList,
                Group < 0
            ],
        GroupsWithEffectToTheRestMap = mapM_redBlack::new(),
        if list::length(GroupsList) > 0 then
            GroupMemberMap = userStore:getGroupMemberMap(ODBCConnection),
            foreach Group in GroupsList do
                ExpandedGroupMembers = getExpandedGroupMembers(Group, GroupMemberMap),
                AffectedOtherMembers = list::intersection(UserAndGroupList, ExpandedGroupMembers),
                if list::length(AffectedOtherMembers) > 0 then
                    GroupsWithEffectToTheRestMap:set(Group, AffectedOtherMembers)
                end if
            end foreach
        end if.

class predicates
    getExpandedGroupMembers : (integer Group, mapM{integer Group, integer* Members}) -> integer* ExpandedMemberList.
clauses
    getExpandedGroupMembers(Group, GroupMemberMap) = ExpandedMemberList :-
        ExpandedMemberList =
            if DirectMembers = GroupMemberMap:tryGet(Group) then
                [ Member ||
                    Member in DirectMembers
                    or
                    X in DirectMembers,
                    X < 0,
                    L = getExpandedGroupMembers(-X, GroupMemberMap),
                    Member in L
                ]
            else
                []
            end if.

%=====================================================================================================
% set after Frontend editing
%=====================================================================================================
clauses
    set(ODBCConnection, Dir, CurrentUser, SpecificPermissionTupleList) :-
        try
            checkFolderManagePermission(ODBCConnection, Dir, CurrentUser),
            checkIfFolderWillBeBlocked(ODBCConnection, Dir, CurrentUser, SpecificPermissionTupleList),
            onDirDelete(ODBCConnection, Dir),
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree),
            foreach p(UserID, PermissionsAdded, PermissionsDenied) in SpecificPermissionTupleList do
                if dataSources::isSysUserExists(ODBCConnection, "wwDirPermissions") then
                    ODBCConnection:execCommand(sql_InsertDirUserPermissionsSystemVersioned,
                        [
                            integer(Dir),
                            integer(UserID),
                            integer(convert(integer, PermissionsAdded)),
                            integer(convert(integer, PermissionsDenied)),
                            integer(CurrentUser)
                        ])
                else
                    ODBCConnection:execCommand(sql_InsertDirUserPermissions,
                        [integer(Dir), integer(UserID), integer(convert(integer, PermissionsAdded)), integer(convert(integer, PermissionsDenied))])
                end if
            end foreach
        catch TraceId do
            if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                serviceException::userError(ErrorMessage)
            else
                serviceException::userError("Permissions could not be set")
            end if
        end try,
        handleUpdates(ODBCConnection).

clauses
    setFromImport(ODBCConnection, Dir, SpecificPermissionTupleList) :-
        try
            ODBCConnection:execCommand(sql_dirDeleteAction, [integer(Dir)]),
            foreach p(UserID, PermissionsAdded, PermissionsDenied) in SpecificPermissionTupleList do
                if dataSources::isSysUserExists(ODBCConnection, "wwDirPermissions") then
                    ODBCConnection:execCommand(sql_InsertDirUserPermissionsSystemVersioned,
                        [
                            integer(Dir),
                            integer(UserID),
                            integer(convert(integer, PermissionsAdded)),
                            integer(convert(integer, PermissionsDenied)),
                            integer(userStore::user_administrator)
                        ])
                else
                    ODBCConnection:execCommand(sql_InsertDirUserPermissions,
                        [integer(Dir), integer(UserID), integer(convert(integer, PermissionsAdded)), integer(convert(integer, PermissionsDenied))])
                end if
            end foreach
        catch TraceId do
            if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                serviceException::userError(ErrorMessage)
            else
                serviceException::userError("Permissions could not be set")
            end if
        end try,
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirPermissions).

%=====================================================================================================
% getUserDirPermissions - will calculate effective permissions for a user on a given Dir
% Result will be Cached!
%=====================================================================================================
clauses
    getForUser(_, _, 0) = permission_All :-
        !.
    getForUser(_, 0, _) = 0 :-
        !.

    getForUser(ODBCConnection, Dir, User) = Permissions :-
        if Permissions = permissionsCache:tryGet(tuple(Dir, User)) then
        else
            ParentID = dirManager::getParent(ODBCConnection, Dir),
            ParentPermissions = getForUser(ODBCConnection, ParentID, User),
            Permissions = calcUserPermissionsForSubDir(ODBCConnection, Dir, User, ParentPermissions),
            permissionsCache:set(tuple(Dir, User), Permissions)
        end if.

class predicates
    calcUserPermissionsForSubDir : (odbcConnection, integer Dir, integer User, dirPermissions::permissions ParentPermissions)
        -> dirPermissions::permissions.
clauses
    calcUserPermissionsForSubDir(ODBCConnection, Dir, User, ParentPermissions) = ResultPermissions :-
        PermissionDefinitions = getTableCache(ODBCConnection),
        UserAndGroupList = getUserAndGroupsWhereUserBelongs(ODBCConnection, User),
        PermissionsVar = varM_unsigned::new(ParentPermissions),
        foreach tuple(Dir, UserOrGroup, _PermissionsAdded, PermissionsDenied) in PermissionDefinitions and UserOrGroup in UserAndGroupList do
            PermissionsVar:value := PermissionsVar:value ** ~~PermissionsDenied
        end foreach,
        foreach tuple(Dir, UserOrGroup, PermissionsAdded, _PermissionsDenied) in PermissionDefinitions and UserOrGroup in UserAndGroupList do
            PermissionsVar:value := PermissionsVar:value ++ PermissionsAdded
        end foreach,
        ResultPermissions = PermissionsVar:value.

class predicates
    getUserAndGroupsWhereUserBelongs : (odbcConnection, integer User) -> integer* UserAndGroupList.
clauses
    getUserAndGroupsWhereUserBelongs(ODBCConnection, UserID) = UserAndGroupList :-
        Groups = userStore:getGroupsWhereMemberBelongs(ODBCConnection, UserID),
        NegativeGroups = [ -Group || Group in Groups ],
        UserAndGroupList = [UserId | NegativeGroups].

%=====================================================================================================
% Get the full user and groupnames list to be used when adding permissions
%=====================================================================================================
clauses
    getUsersAndGroups(ODBCConnection) =
        [ tuple(UserID, Name) ||
            tuple(UserID, Name) in userStore:getAllUsersWithNames(ODBCConnection)
            or
            tuple(GroupID, Name) in userStore:getAllGroupsWithNames(ODBCConnection),
            UserID = -GroupID
        ].

%=====================================================================================================
% A number of convenient checkPermission predicates
%=====================================================================================================
class predicates
    checkIfFolderWillBeBlocked : (odbcConnection, integer DirID, integer User, specificPermissionTuple*).
clauses
    checkIfFolderWillBeBlocked(ODBCConnection, Dir, User, SpecificPermissionTupleList) :-
        Permission = getForUser(ODBCConnection, Dir, User),
        UserAndGroupList = getUserAndGroupsWhereUserBelongs(ODBCConnection, User),
        PermissionsVar = varM_unsigned::new(Permission),
        foreach p(UserOrGroup, _PermissionsAdded, PermissionsDenied) in SpecificPermissionTupleList and UserOrGroup in UserAndGroupList do
            PermissionsVar:value := PermissionsVar:value ** ~~PermissionsDenied
        end foreach,
        foreach p(UserOrGroup, PermissionsAdded, _PermissionsDenied) in SpecificPermissionTupleList and UserOrGroup in UserAndGroupList do
            PermissionsVar:value := PermissionsVar:value ++ PermissionsAdded
        end foreach,
        NewEffectivePermissions = PermissionsVar:value,
        if NewEffectivePermissions ** permission_ManageSubfolders = 0 then
            exception::raise_definiteUser("You will not be able to change permissions to the folder again. Please review 'Deny' permissions")
        elseif NewEffectivePermissions ** permission_ViewFolder = 0 then
            exception::raise_definiteUser("You will never see the folder again. Please review 'Deny' permissions")
        end if.

clauses
    checkFolderManagePermission(ODBCConnection, Dir, User) :-
        if User >< 0 then
            Permission = getForUser(ODBCConnection, Dir, User),
            errorIfNotSet(ODBCConnection, permission_ManageSubfolders, Dir, Permission)
        end if.

    checkFolderViewPermission(ODBCConnection, Dir, User) :-
        if User >< 0 then
            Permission = getForUser(ODBCConnection, Dir, User),
            errorIfNotSet(ODBCConnection, permission_ViewFolder, Dir, Permission)
        end if.

    checkFolderSaveNewPermission(ODBCConnection, Dir, User) :-
        if User >< 0 then
            Permissions = getForUser(ODBCConnection, Dir, User),
            EditOwn = permission_EditOwn ** Permissions,
            EditAll = permission_EditAll ** Permissions,
            if 0 = EditOwn and 0 = EditAll then
                serviceException::userError("Insufficient permissions for operation")
            end if
        end if.

    checkWSUpdatePermission(ODBCConnection, Dir, User, OldUser) :-
        if User >< 0 then
            Permissions = getForUser(ODBCConnection, Dir, User),
            if 0 = permission_EditAll ** Permissions then
                if 0 = permission_EditOwn ** Permissions or User <> OldUser then
                    serviceException::userError("Insufficient permissions for operation")
                end if
            end if
        end if.

    isSet(TestPermission, Permissions) :-
        0 >< TestPermission ** Permissions.

    errorIfNotSet(ODBCConnection, TestPermission, DirId, Permissions) :-
        Check = TestPermission ** Permissions,
        if TestPermission <> Check then
            Path = dirManager::getPath(ODBCConnection, DirId),
            permission2msg(TestPermission, Permission),
            Error = string::format("Missing '%s' permission for '%s' folder", Permission, string::concatWithDelimiter(Path, @"\")),
            serviceException::userError(Error)
        end if.

class predicates
    permission2msg : (permissions Permission, string PermissionStr [out]).
clauses
    permission2msg(permission_ViewFolder, "View Folder") :-
        !.
    permission2msg(permission_EditOwn, "Edit Own") :-
        !.
    permission2msg(permission_EditAll, "Edit All") :-
        !.
    permission2msg(permission_ManageSubfolders, "Manage Folders") :-
        !.
    permission2msg(_, "Unknown").

%=====================================================================================================
% getRoles
%=====================================================================================================
class facts
    rolesCache : tuple{integer RoleID, string RoleName, permissions}* := erroneous.

constants
    sql_Roles : string = "SELECT id,name,permissions FROM wwRoles".

clauses
    getRoles(ODBCConnection) = Roles :-
        if isErroneous(rolesCache) then
            Stmt = ODBCConnection:execDirect(sql_Roles),
            try
                if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                    Stmt:bindCol_string(2, 1024)
                end if,
                Roles =
                    [ tuple(ID, Name, Permissions) ||
                        Stmt:fetch_nd(),
                        ID = Stmt:getColumnValue_integer(1),
                        Name = Stmt:getColumnValue_string(2),
                        Permissions = convert(permissions, Stmt:getColumnValue_integer(3))
                    ]
            finally
                Stmt:free()
            end try,
            rolesCache := Roles
        else
            Roles = rolesCache
        end if.

%=====================================================================================================
% getNames
%=====================================================================================================
class facts
    permissionNamesCache : tuple{integer PermissionID, string PermissionName}* := erroneous.

constants
    sql_PermissionNames : string = "SELECT id,description FROM wwDirPermissionsDef".

clauses
    getNames(ODBCConnection) = PermissionNames :-
        if isErroneous(permissionNamesCache) then
            Stmt = ODBCConnection:execDirect(sql_PermissionNames),
            try
                if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                    Stmt:bindCol_string(2, 102400)
                end if,
                PermissionNames =
                    [ tuple(ID, Description) ||
                        Stmt:fetch_nd(),
                        ID = Stmt:getColumnValue_integer(1),
                        Description = Stmt:getColumnValue_string(2)
                    ],
                permissionNamesCache := PermissionNames
            finally
                Stmt:free()
            end try
        else
            PermissionNames = permissionNamesCache
        end if.

%=====================================================================================================
% Validate database
%=====================================================================================================
class predicates
    validate : (odbcConnection ODBCConnection, userstore).
clauses
    validate(ODBCConnection, UserStore) :-
        TableCache = getTableCache(ODBCConnection),
        if tuple(_, _, PermissionAdded, PermissionDeleted) in TableCache and (PermissionAdded > permission_Max or PermissionDeleted > permission_Max)
        then
            log::writef(log::error, "wwDirPermissionsDef contains invalid permissions")
        end if,
        GroupsList = UserStore:getAllGroups(ODBCConnection),
        UsersList = UserStore:getAllUsers(ODBCConnection),
        if tuple(_, UserOrGroup, _, _) in TableCache and not((UserOrGroup in UsersList or -UserOrGroup in GroupsList)) then
            log::writef(log::error, "wwDirPermissions refers to not existing User/Group IDs!")
        end if.

end implement dirPermissions
