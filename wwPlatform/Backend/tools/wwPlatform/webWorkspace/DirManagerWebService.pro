% Copyright PDC

namespace wwPlatform

implement dirManagerWebService
    open core, dbUtils, json, methodContext

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("dir_Create", dir_Create),
        Service:setProc_Name("dir_Delete", dir_Delete),
        Service:setProc_Name("dir_Rename", dir_Rename),
        Service:setProc_Name("dir_Move", dir_Move),
        Service:setProc_Name("dir_GetRoles", dir_GetRoles),
        Service:setProc_Name("dir_GetPermissionNames", dir_GetPermissionNames),
        Service:setProc_Name("dir_GetUsersAndGroupsForAddPermissions", dir_GetUsersAndGroupsForAddPermissions),
        Service:setProc_Name("dir_GetSubDirTree", dir_GetSubDirTree),
        Service:setProc_Name("dir_GetDirPermissions", dir_GetDirPermissions),
        Service:setProc_Name("dir_SetDirPermissions", dir_SetDirPermissions),
        Service:setProc_Name("dir_CreateHomeDir", dir_CreateHomeDir),
        Service:setProc_Name("dir_DeleteHomeDir", dir_DeleteHomeDir),
        Service:setProc_Name("dir_IsHomeDir", dir_IsHomeDir).

%=====================================================================================================
%METHOD: dir_Create(parent:integer,name:string,owner?:integer) : dirid:integer
%=====================================================================================================
class predicates
    dir_Create : wwMethod.
clauses
    dir_Create(Context, ArgMap) = r(DirID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        Owner = ArgMap:get_integer_default("owner", CurrentUser),
        Name = ArgMap:get_string("name"),
        Parent = ArgMap:get_integer("parent"),
        % Argument order is (Owner, Parent, Name, CurrentUser) - see dirManager::create. Passing these
        % transposed made checkFolderManagePermission run against the caller-supplied "owner" instead of
        % the caller, so dir_Create(owner: N) checked N's permissions, and owner: 0 skipped the check
        % entirely via the "if User >< 0" guard in checkFolderManagePermission.
        DirID = transactionFunc(ODBCConnection, {  = dirManager::create(ODBCConnection, Owner, Parent, Name, CurrentUser) }).

%=====================================================================================================
%METHOD: dir_Rename(dirid:integer,name:string)
%=====================================================================================================
class predicates
    dir_Rename : wwMethod.
clauses
    dir_Rename(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        Name = ArgMap:get_string("name"),
        transaction(ODBCConnection, {  :- dirManager::rename(ODBCConnection, User, DirID, Name) }).

%=====================================================================================================
%METHOD: dir_Delete(dirid:integer, deleteNonEmpty:boolean)
%=====================================================================================================
class predicates
    dir_Delete : wwMethod.
clauses
    dir_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        if UserID = wsHomeDIr::tryGetUserForHomeDir(ODBCConnection, DirID) then
            HomeDirArgMap = jsonObject::new(),
            HomeDirArgMap:set_integer("userid", UserID),
            _ = dir_DeleteHomeDir(Context, HomeDirArgMap)
        else
            DeleteNonEmpty = ArgMap:get_boolean_default("deleteNonEmpty", false),
            transaction(ODBCConnection, {  :- dirManager::delete(ODBCConnection, User, DirID, DeleteNonEmpty) })
        end if.

%=====================================================================================================
%METHOD: dir_Move(dirid:integer,newParent:integer)   // Moves a directory to new Parent
%=====================================================================================================
class predicates
    dir_Move : wwMethod.
clauses
    dir_Move(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        Parent = ArgMap:get_integer("newParent"),
        transaction(ODBCConnection, {  :- dirManager::move(ODBCConnection, User, DirID, Parent) }).

%=====================================================================================================
%METHOD: dir_GetSubDirTree(dirid:integer) : {dirid:integer, name:string, Dirtree:dirtree }[]
%=====================================================================================================
class predicates
    dir_GetSubDirTree : wwMethod.
clauses
    dir_GetSubDirTree(Context, ArgMap) = a(Result) :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        List = dirManager::getVisibleSubDirTree(ODBCConnection, DirID, User),
        Result = convertDirList2json(List).

%=====================================================================================================
%METHOD: dir_GetDirPermissions(dirid:integer,userid?:integer) : {inherited:{userid:integer,permissions:integer}*, specific:(userid:integer,permissionsadded:integer,permissionsdenied:integer)*, usernames:{userid:integer,name:string}* }
%=====================================================================================================
class predicates
    dir_GetDirPermissions : wwMethod.
clauses
    dir_GetDirPermissions(Context, ArgMap) = o(Result) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        %User = ArgMap:get_integer_Default("userid", CurrentUser),
        DirID = ArgMap:get_integer("dirid"),
        dirPermissions::checkFolderManagePermission(ODBCConnection, DirID, CurrentUser),
        tuple(SpecificPermissionsList, InheritedPermissionsList, UserListWithNames) = dirPermissions::get(ODBCConnection, DirID),
        SpecificPermissions =
            [ o(JSONObject) ||
                dirPermissions::p(UserID, PermissionsAdded, PermissionsDenied) in SpecificPermissionsList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("userid", UserID),
                JSONObject:set_integer("permissionsadded", convert(integer, PermissionsAdded)),
                JSONObject:set_integer("permissionsdenied", convert(integer, PermissionsDenied))
            ],
        InheritedPermissions =
            [ o(JSONObject) ||
                dirPermissions::p(UserID, Permissions) in InheritedPermissionsList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("userid", UserID),
                JSONObject:set_integer("permissions", convert(integer, Permissions))
            ],
        UserNames =
            [ o(JSONObject) ||
                tuple(UserID, Name) in UserListWithNames,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("userid", UserID),
                JSONObject:set_string("name", Name)
            ],
        Result = jsonObject::new(),
        Result:set_array("usernames", UserNames),
        Result:set_array("specific", SpecificPermissions),
        Result:set_array("inherited", InheritedPermissions).

%=====================================================================================================
%METHOD: dir_SetDirPermissions(dirid:integer,permissions:{ userid:integer, permissionsadded:integer, permissionsdenied:integer }*)
%=====================================================================================================
class predicates
    dir_SetDirPermissions : wwMethod.
clauses
    dir_SetDirPermissions(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        NewPermisionDef = ArgMap:get_Array("permissions"),
        SpecificPermissionsList =
            [ dirPermissions::p(UserID, PermissionsAdded, PermissionsDenied) ||
                o(JSONObject) in NewPermisionDef,
                UserID = JSONObject:get_integer("userid"),
                PermissionsAdded = convert(dirPermissions::permissions, JSONObject:get_integer("permissionsadded")),
                PermissionsDenied = convert(dirPermissions::permissions, JSONObject:get_integer("permissionsdenied"))
            ],
        transaction(ODBCConnection, {  :- dirPermissions::set(ODBCConnection, DirID, CurrentUser, SpecificPermissionsList) }).

%=====================================================================================================
% The field is emitted as "userid", not "userorgroupid" as it was documented, even though a negative
% value means a group. Groups are still negative; only the key name is different from the old comment.
%METHOD: dir_GetUsersAndGroupsForAddPermissions()->{userid:integer, name:string }[]   // Retrieve the complete set of Users ad Groups(Which are negative)
%=====================================================================================================
class predicates
    dir_GetUsersAndGroupsForAddPermissions : wwMethod.
clauses
    dir_GetUsersAndGroupsForAddPermissions(Context, _ArgMap) = a(JSONUserList) :-
        ODBCConnection = Context:odbcConnection,
        UserList = dirPermissions::getUsersAndGroups(ODBCConnection),
        JSONUserList =
            [ o(JSONObject) ||
                tuple(UserID, Name) in UserList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("userid", UserID),
                JSONObject:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: dir_GetRoles()->{id:integer, name:string, permissions:integer }[]   // Retrieve the set of Roles
%=====================================================================================================
class predicates
    dir_GetRoles : wwMethod.
clauses
    dir_GetRoles(Context, _ArgMap) = a(JSONList) :-
        ODBCConnection = Context:odbcConnection,
        RoleList = dirPermissions::getRoles(ODBCConnection),
        JSONList =
            [ o(Object) ||
                tuple(ID, Name, Permissions) in RoleList,
                Object = jsonObject::new(),
                Object:set_integer("id", ID),
                Object:set_string("name", Name),
                Object:set_integer("permissions", convert(integer, Permissions))
            ].

%=====================================================================================================
%METHOD: dir_GetPermissionNames()->{id:integer, description:string }[]   // Retrieve the set of defined Permissions
%=====================================================================================================
class predicates
    dir_GetPermissionNames : wwMethod.
clauses
    dir_GetPermissionNames(Context, _ArgMap) = a(JSONList) :-
        ODBCConnection = Context:odbcConnection,
        PermissionList = dirPermissions::getNames(ODBCConnection),
        JSONList =
            [ o(Object) ||
                tuple(ID, Description) in PermissionList,
                Object = jsonObject::new(),
                Object:set_integer("id", ID),
                Object:set_string("description", Description)
            ].

%=====================================================================================================
%METHOD: dir_CreateHomeDir(userid:integer, name:string)
%=====================================================================================================
class predicates
    dir_CreateHomeDir : wwMethod.
clauses
    dir_CreateHomeDir(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer("userid"),
        DisplayName = ArgMap:get_string("name"),
        CreateHomeDirOptional = if CreateHomeDir = ArgMap:tryGet_boolean("createHomeDir") then some(CreateHomeDir) else none end if,
        wSHomeDir::createIfNotExist(ODBCConnection, UserID, DisplayName, 0, CurrentUser, CreateHomeDirOptional).

%=====================================================================================================
%METHOD: dir_DeleteHomeDir(userid:integer)
%=====================================================================================================
class predicates
    dir_DeleteHomeDir : wwMethod.
clauses
    dir_DeleteHomeDir(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer("userid"),
        wSHomeDir::delete(ODBCConnection, UserID, CurrentUser).

%=====================================================================================================
%METHOD: dir_IsHomeDir(dirid:integer)
%=====================================================================================================
class predicates
    dir_IsHomeDir : wwMethod.
clauses
    dir_IsHomeDir(Context, ArgMap) = RetVal :-
        ODBCConnection = Context:odbcConnection,
        DirID = ArgMap:get_integer("dirid"),
        RetVal = if _ = wsHomeDir::tryGetUserForHomeDir(ODBCConnection, DirID) then t else f end if.

%=====================================================================================================
% convertDirList2json
%=====================================================================================================
class predicates
    convertDirList2json : (dirManager::subdir*) -> jsonValue*.
clauses
    convertDirList2json([]) = [] :-
        !.

    convertDirList2json([dirManager::subdir(ChildDirId, Name, SubDirList) | T]) = [o(O) | TConverted] :-
        O = jsonObject::new(),
        O:set_integer("dirid", ChildDirId),
        O:set_string("name", Name),
        ConvertedSubDirList = convertDirList2json(SubDirList),
        O:set_array("subdirlist", ConvertedSubDirList),
        TConverted = convertDirList2json(T).

end implement dirManagerWebService
