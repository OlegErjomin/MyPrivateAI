% Copyright PDC

namespace wwPlatform

implement dataPermissionsService
    open core, json, methodContext, dbUtils, appPermissions

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("dataPermission_GetDef", dataPermission_GetDef),
        Service:setProc_Name("dataPermission_GetAll", dataPermission_GetAll),
        Service:setProc_Name("dataPermission_InsertDef", dataPermission_InsertDef),
        Service:setProc_Name("dataPermission_UpdateDef", dataPermission_UpdateDef),
        Service:setProc_Name("dataPermission_DeleteDef", dataPermission_DeleteDef),
        Service:setProc_Name("dataPermission_Get", dataPermission_Get),
        Service:setProc_Name("dataPermission_Set", dataPermission_Set).

%=====================================================================================================
% dataPermissions is a single integer CRUD bitmask, not a list of integers.
%METHOD: dataPermission_InsertDef(entity:string*, title:string, dataPermissions:integer, dataFilter?:object*, dataSourceID:integer) -> r(GroupID)
%=====================================================================================================
class predicates
    dataPermission_InsertDef : wwMethod.
clauses
    dataPermission_InsertDef(Context, ArgMap) = r(DataPermissionGroupID) :-
        ODBCConnection = Context:odbcConnection,
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        CurrentUser = Context:userId,
        EListJson = ArgMap:get_array("entity"),
        EList = [ Entity || s(Entity) in EListJson ],
        Title = ArgMap:get_string("title"),
        DataPermissions = convert(unsigned, ArgMap:get_integer("dataPermissions")),
        DataFilter = ArgMap:get_array_optional("dataFilter"),
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataPermissions),
        DataPermissionGroupID =
            transactionFunc(ODBCConnection,
                {  =
                    dataPermissions::insertDataPermissionDefList(ODBCConnection, DataSourceID, EList, Title, DataPermissions, DataFilter, CurrentUser)
                }).

%=====================================================================================================
%METHOD: dataPermission_UpdateDef(dataPermissionGroupID:integer, entity:string[], title?:string, dataPermissions?:integer, dataFilter?:object*)
%=====================================================================================================
class predicates
    dataPermission_UpdateDef : wwMethod.
clauses
    dataPermission_UpdateDef(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DataPermissionGroupID = ArgMap:get_integer("dataPermissionGroupID"),
        EListJson = ArgMap:get_array("entity"),
        EntityList = [ Entity || s(Entity) in EListJson ],
        Title = ArgMap:get_string_optional("title"),
        DataPermissions = ArgMap:get_integer_optional("dataPermissions"),
        DataFilter = ArgMap:get_array_optional("dataFilter"),
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataPermissions),
        transaction(ODBCConnection,
            {  :-
                dataPermissions::updateDataPermissionDefByUser(ODBCConnection, DataPermissionGroupID, EntityList, Title, DataPermissions, DataFilter,
                    CurrentUser)
            }).

%=====================================================================================================
%METHOD: dataPermission_DeleteDef(DataPermissionGroupID:integer)
%=====================================================================================================
class predicates
    dataPermission_DeleteDef : wwMethod.
clauses
    dataPermission_DeleteDef(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DataPermissionGroupID = ArgMap:get_integer("dataPermissionGroupID"),
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataPermissions),
        transaction(ODBCConnection, {  :- dataPermissions::deleteDataPermissionDefByUser(ODBCConnection, DataPermissionGroupID) }).

%=====================================================================================================
% Note the parameter name: this reads dataPermissionGroupID, while dataPermission_Get below reads
% dataPermissionID - two different names for the same identifier on two neighbouring methods.
%METHOD: dataPermission_GetDef(dataPermissionGroupID:integer) -> { entity:string, title:string, dataPermissions:integer, dataFilter:object* }
%=====================================================================================================
class predicates
    dataPermission_GetDef : wwMethod.
clauses
    dataPermission_GetDef(Context, ArgMap) = o(JsonDef) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditDataPermissions),
        DataPermissionGroupID = ArgMap:get_integer("dataPermissionGroupID"),
        tuple(EntityList, Title, CRUD, AQLFilter) =
            transactionFunc(ODBCConnection, {  = dataPermissions::getDataPermissionDef(ODBCConnection, DataPermissionGroupID) }),
        JsonDef = jsonObject::new(),
        JsonDef:set_array("entity", EntityList),
        JsonDef:set_string("title", Title),
        JsonDef:set_real("dataPermissions", CRUD),
        JsonDef:set_array("dataFilter", AQLFilter).

%=====================================================================================================
%METHOD: dataPermission_GetAll(dataSourceID:integer) -> { dataPermissionGroupID:integer, title:string, userOrNegativeGroup:integer*, aqlUsers:string** }[]
%=====================================================================================================
class predicates
    dataPermission_GetAll : wwMethod.
clauses
    dataPermission_GetAll(Context, ArgMap) = a(JsonDefinitions) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditDataPermissions),
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        Definitions = transactionFunc(ODBCConnection, {  = dataPermissions::getAllDataPermissions(ODBCConnection, DataSourceID) }),
        JsonDefinitions =
            [ o(JsonDef) ||
                tuple(DataPermissionID, Title, UserAndGroupList, UserAttributeRefList) in Definitions,
                JsonDef = jsonObject::new(),
                JsonDef:set_real("dataPermissionGroupID", DataPermissionID),
                JsonDef:set_string("title", Title),
                UserGroupList = [ r(UserOrGroup) || UserOrGroup in UserAndGroupList ],
                JsonDef:set_array("userOrNegativeGroup", UserGroupList),
                JSONAqlUserList =
                    [ a(JSONAttributeRef) ||
                        UserAttributeRef in UserAttributeRefList,
                        JSONAttributeRef = [ s(Attribute) || Attribute in UserAttributeRef ]
                    ],
                JsonDef:set_array("aqlUsers", JSONAqlUserList)
            ].

%=====================================================================================================
%METHOD: dataPermission_Get(dataPermissionID:integer) -> {userOrNegativeGroup:integer*, aqlUsers:string**}
%=====================================================================================================
class predicates
    dataPermission_Get : wwMethod.
clauses
    dataPermission_Get(Context, ArgMap) = o(UsersObject) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditDataPermissions),
        DataPermissionID = ArgMap:get_integer("dataPermissionID"),
        tuple(UsersOrGroups, UserAttributeRefList) =
            transactionFunc(ODBCConnection, {  = dataPermissions::getUsersForDataPermission(ODBCConnection, DataPermissionID) }),
        UsersObject = jsonObject::new(),
        UserGroupList = [ r(UserOrGroup) || UserOrGroup in UsersOrGroups ],
        UsersObject:set_array("userOrNegativeGroup", UserGroupList),
        JSONAqlUserList =
            [ a(JSONAttributeRef) ||
                UserAttributeRef in UserAttributeRefList,
                JSONAttributeRef = [ s(Attribute) || Attribute in UserAttributeRef ]
            ],
        UsersObject:set_array("aqlUsers", JSONAqlUserList).

%=====================================================================================================
%METHOD: dataPermission_Set(dataPermissionID:integer,userOrNegativeGroup:integer*, aqlUsers:string**)
%=====================================================================================================
class predicates
    dataPermission_Set : wwMethod.
clauses
    dataPermission_Set(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        appPermissions::checkPermission(ODBCConnection, CurrentUser, appPermissions::permission_EditDataPermissions),
        DataPermissionGroupID = ArgMap:get_integer("dataPermissionGroupID"),
        UserOrGroupJSONList = if L = ArgMap:tryGet_array("userOrNegativeGroup") then L else [] end if,
        UserOrGroupList = [ math::ceil(UserOrGroup) || r(UserOrGroup) in UserOrGroupJSONList ],
        AqlUserJSONList = ArgMap:get_array("aqlUsers"),
        UserAttributeRefList =
            [ Attributeref ||
                JSONAttributeSpec in AqlUserJSONList,
                if JSONAttributeSpec = a(AttributeSpec) then
                else
                    serviceException::frontendError("aqlUsers parameter must be an array of arrays of strings")
                end if,
                Attributeref =
                    [ Attr ||
                        JSONAttr in AttributeSpec,
                        if JSONAttr = s(Attr) then
                        else
                            serviceException::frontendError("aqlUsers parameter must be an array of arrays of strings")
                        end if
                    ]
            ],
        transaction(ODBCConnection,
            {  :-
                dataPermissions::setUsersForDataPermission(ODBCConnection, DataPermissionGroupID, UserOrGroupList, UserAttributeRefList, CurrentUser)
            }).

end implement dataPermissionsService
