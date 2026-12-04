% Copyright PDC

namespace wwPlatform

implement themeManagerService
    open core, dbUtils, json, methodContext, appPermissions

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service, _UserStore) :-
        Service:setProc_name("theme_Get", theme_Get),
        Service:setProc_name("theme_GetList", theme_GetList),
        Service:setProc_name("theme_Create", theme_Create),
        Service:setProc_name("theme_Update", theme_Update),
        Service:setProc_name("theme_Rename", theme_Rename),
        Service:setProc_name("theme_Delete", theme_Delete).

%=====================================================================================================
%METHOD: theme_Get(id:integer) : string
%=====================================================================================================
class predicates
    theme_Get : wwMethod.
clauses
    theme_Get(Context, ArgMap) = s(Data) :-
        ODBCConnection = Context:odbcConnection,
        ID = ArgMap:get_integer("id"),
        Data = themeManager::get(ODBCConnection, ID).

%=====================================================================================================
%METHOD: theme_GetList() : {id:string, name:string, data:string, updatedBy:string, dateCreated:string}[]
%=====================================================================================================
class predicates
    theme_GetList : wwMethod.
clauses
    theme_GetList(Context, _ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        TList = themeManager::getList(ODBCConnection),
        TimeFormatter = timeFormatter::new_utc(),
        List =
            [ o(WSObject) ||
                tuple(ID, Name, Data, WhenUpdated) in TList,
                WSObject = jsonObject::new(),
                WSObject:set_integer("id", ID),
                WSObject:set_string("name", Name),
                WSObject:set_string("data", Data),
                WSObject:set_string("dateCreated", TimeFormatter:formatDateTime(time::newFromLocalTime(WhenUpdated), "yyyy/MM/dd - ", "HH:mm:ss")),
                WSObject:set_string("updatedBy", "")
            ].

%=====================================================================================================
%METHOD: theme_Create(name:string, data:string) : integer
%=====================================================================================================
class predicates
    theme_Create : wwMethod.
clauses
    theme_Create(Context, ArgMap) = r(ID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditThemes),
        Name = ArgMap:get_string("name"),
        Data = ArgMap:get_string("data"),
        ID = transactionFunc(ODBCConnection, {  = themeManager::create(ODBCConnection, Name, Data, CurrentUser) }).

%=====================================================================================================
%METHOD: theme_Update(id:integer, data:string)
%=====================================================================================================
class predicates
    theme_Update : wwMethod.
clauses
    theme_Update(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditThemes),
        ID = ArgMap:get_integer("id"),
        Data = ArgMap:get_string("data"),
        transaction(ODBCConnection, {  :- themeManager::update(ODBCConnection, ID, Data, CurrentUser) }).

%=====================================================================================================
%METHOD: theme_Rename(id:integer, NewName:string)
%=====================================================================================================
class predicates
    theme_Rename : wwMethod.
clauses
    theme_Rename(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditThemes),
        ID = ArgMap:get_integer("id"),
        NewName = ArgMap:get_string("NewName"),
        transaction(ODBCConnection, {  :- themeManager::rename(ODBCConnection, ID, NewName, CurrentUser) }).

%=====================================================================================================
%METHOD: theme_Delete(id:integer)
%=====================================================================================================
class predicates
    theme_Delete : wwMethod.
clauses
    theme_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditThemes),
        ID = ArgMap:get_integer("id"),
        transaction(ODBCConnection, {  :- themeManager::delete(ODBCConnection, ID) }).

end implement themeManagerService
