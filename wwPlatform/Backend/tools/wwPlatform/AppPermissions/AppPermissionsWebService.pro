% Copyright PDC

namespace wwPlatform

implement appPermissionsWebService
    open core, json, methodContext, appPermissions, dbUtils

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("permission_GetUserPermissions", permission_GetUserPermissions),
        Service:setProc_Name("permission_GetDefinitions", permission_GetDefinitions),
        Service:setProc_Name("permission_GetAll", permission_GetAll),
        Service:setProc_Name("permission_Set", permission_Set).

%=====================================================================================================
%METHOD: permission_GetUserPermissions(userID:integer) -> {permissionIDList:integer[]}
%=====================================================================================================
class predicates
    permission_GetUserPermissions : wwMethod.
clauses
    permission_GetUserPermissions(Context, _ArgMap) = o(PermisisonObject) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserPermissions = appPermissions::getUserPermissions(ODBCConnection, CurrentUser),
        UserPermissionList = [ r(ID) || ID in UserPermissions ],
        PermisisonObject = jsonObject::new(),
        PermisisonObject:set_array("permissionIDList", UserPermissionList).

%=====================================================================================================
%METHOD: permission_GetDefinitions() -> { definitions:{permissionID:integer, name:string, label:string}* }
%=====================================================================================================
class predicates
    permission_GetDefinitions : wwMethod.
clauses
    permission_GetDefinitions(_Context, _ArgMap) = o(PermissionDefinitionsObject) :-
        Permissions = appPermissions::getPermissionDefinitions(),
        PermissionList =
            [ o(Obj) ||
                appPermissions::p(ID, Name, Label) in Permissions,
                Obj = jsonObject::new(),
                Obj:set_integer("permissionID", ID),
                Obj:set_string("name", Name),
                Obj:set_string("label", Label)
            ],
        PermissionDefinitionsObject = jsonObject::new(),
        PermissionDefinitionsObject:set_array("definitions", PermissionList).

%=====================================================================================================
%METHOD: permission_GetAll() -> {permissionID:integer, userOrNegativeGroup:integer*}*
%=====================================================================================================
class predicates
    permission_GetAll : wwMethod.
clauses
    permission_GetAll(Context, _ArgMap) = a(AllPermissionsJSONList) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditGlobalPermission),
        AllPermissionsList = appPermissions::getAllPermissions(ODBCConnection),
        AllPermissionsJSONList =
            [ o(Object) ||
                tuple(PermissionID, UsersOrGroups) in AllPermissionsList,
                UsersOrGroupsList = [ r(ID) || ID in UsersOrGroups ],
                Object = jsonObject::new(),
                Object:set_integer("permissionID", PermissionID),
                Object:set_array("userOrNegativeGroup", UsersorGroupsList)
            ].

%=====================================================================================================
%METHOD: permission_Set(permissionID:integer, userOrNegativeGroup:integer*)
%=====================================================================================================
class predicates
    permission_Set : wwMethod.
clauses
    permission_Set(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        checkPermission(ODBCConnection, Context:userId, permission_EditGlobalPermission),
        PermissionID = ArgMap:get_integer("permissionID"),
        UserOrGroupJSONList = ArgMap:get_array("userOrNegativeGroup"),
        UserOrGroupList = [ math::ceil(ID) || r(ID) in UserOrGroupJSONList ],
        transaction(ODBCConnection,
            {  :- appPermissions::setUsersAndGroupsForPermission(ODBCConnection, Context:userId, PermissionID, UserOrGroupList) }).

end implement appPermissionsWebService
