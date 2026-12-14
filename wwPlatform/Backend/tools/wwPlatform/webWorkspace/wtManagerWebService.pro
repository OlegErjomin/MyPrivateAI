% Copyright PDC

namespace wwPlatform

implement wtManagerWebService
    open wtManager, core, dbutils, json, methodContext, appPermissions

%=====================================================================================================
% Store reference to appContext Object
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_Name("widgetTemplate_GetData", widgetTemplate_GetData),
        Service:setProc_Name("widgetTemplate_GetName", widgetTemplate_GetName),
        Service:setProc_Name("widgetTemplate_GetDirContent", widgetTemplate_GetDirContent),
        Service:setProc_Name("widgetTemplate_GetAll", widgetTemplate_GetAll),
        Service:setProc_Name("widgetTemplate_Create", widgetTemplate_Create),
        Service:setProc_Name("widgetTemplate_Update", widgetTemplate_Update),
        Service:setProc_Name("widgetTemplate_Move", widgetTemplate_Move),
        Service:setProc_Name("widgetTemplate_Rename", widgetTemplate_Rename),
        Service:setProc_Name("widgetTemplate_Delete", widgetTemplate_Delete),
        Service:setProc_name("widgetTemplate_GetPath", widgetTemplate_GetPath).

%=====================================================================================================
%METHOD: widgetTemplate_GetData(wtid:integer) : data:string
%=====================================================================================================
class predicates
    widgetTemplate_GetData : wwMethod.
clauses
    widgetTemplate_GetData(Context, ArgMap) = s(Data) :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        WTId = ArgMap:get_integer("wtid"),
        Data = wtManager::getData(ODBCConnection, WTId, User).

%=====================================================================================================
%METHOD: widgetTemplate_GetName(wtid:integer) : name:string
%=====================================================================================================
class predicates
    widgetTemplate_GetName : wwMethod.
clauses
    widgetTemplate_GetName(Context, ArgMap) = s(Name) :-
        ODBCConnection = Context:odbcConnection,
        WTId = ArgMap:get_integer("wtid"),
        Name = wtManager::getName(ODBCConnection, WTId).

%=====================================================================================================
%METHOD: widgetTemplate_GetDirContent(dirid:integer) : {wtid:integer, name:string}[]      //Retrieve all WidgetTemplates from a subdir
%=====================================================================================================
class predicates
    widgetTemplate_GetDirContent : wwMethod.
clauses
    widgetTemplate_GetDirContent(Context, ArgMap) = a(JSONList) :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        List = wtManager::getDirContent(ODBCConnection, DirID, User),
        JSONList =
            [ o(WTObject) ||
                tuple(WTID, Name) in List,
                WTObject = jsonObject::new(),
                WTObject:set_integer("wtid", WTId),
                WTObject:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: widgetTemplate_GetAll()->{wtid:integer, name:string, dirid:integer, dirpath:string[] }[]   // Retrieve all visible WidgetTemplates
%=====================================================================================================
class predicates
    widgetTemplate_GetAll : wwMethod.
clauses
    widgetTemplate_GetAll(Context, _ArgMap) = a(JSONList) :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        WTList = wtManager::getAllVisible(ODBCConnection, User),
        JSONList =
            [ o(Object) ||
                tuple(WTID, Name, DirID, DirPath) in WTList,
                Object = jsonObject::new(),
                Object:set_integer("wtid", WTID),
                Object:set_string("name", Name),
                Object:set_integer("dirid", DirID),
                JSONDirPath = [ s(X) || X in DirPath ],
                Object:set_array("dirpath", JSONDirPath)
            ].

%=====================================================================================================
%METHOD: widgetTemplate_Create(name:string, dirid:integer, data:string, overwite?:boolean) : wtid:integer
%=====================================================================================================
class predicates
    widgetTemplate_Create : wwMethod.
clauses
    widgetTemplate_Create(Context, ArgMap) = r(WTID) :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        checkPermission(ODBCConnection, User, permission_EditWorkspaces),
        Name = ArgMap:get_string("name"),
        DirID = ArgMap:get_integer("dirid"),
        Data = ArgMap:get_string("data"),
        Overwrite = ArgMap:get_boolean_default("overwrite", false),
        WTID = transactionFunc(ODBCConnection, {  = wtManager::create(ODBCConnection, Name, DirID, Data, User, Overwrite) }).

%=====================================================================================================
%METHOD: widgetTemplate_Update(wtid:integer, data:string)
%=====================================================================================================
class predicates
    widgetTemplate_Update : wwMethod.
clauses
    widgetTemplate_Update(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        checkPermission(ODBCConnection, User, permission_EditWorkspaces),
        WTID = ArgMap:get_integer("wtid"),
        Data = ArgMap:get_string("data"),
        transaction(ODBCConnection, {  :- wtManager::update(ODBCConnection, WTID, User, Data) }).

%=====================================================================================================
%METHOD: widgetTemplate_Rename(wtid:integer, name:string)
%=====================================================================================================
class predicates
    widgetTemplate_Rename : wwMethod.
clauses
    widgetTemplate_Rename(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        checkPermission(ODBCConnection, User, permission_EditWorkspaces),
        WTID = ArgMap:get_integer("wtid"),
        Name = ArgMap:get_string("name"),
        transaction(ODBCConnection, {  :- wtManager::rename(ODBCConnection, WTID, User, Name) }).

%=====================================================================================================
%METHOD: widgetTemplate_Delete(wtid:integer)
%=====================================================================================================
class predicates
    widgetTemplate_Delete : wwMethod.
clauses
    widgetTemplate_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        checkPermission(ODBCConnection, User, permission_EditWorkspaces),
        WTID = ArgMap:get_integer("wtid"),
        transaction(ODBCConnection, {  :- wtManager::delete(ODBCConnection, WTID, User) }).

%=====================================================================================================
%METHOD: widgetTemplate_Move(wtid:integer, newdirid:integer)
%=====================================================================================================
class predicates
    widgetTemplate_Move : wwMethod.
clauses
    widgetTemplate_Move(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        User = Context:userId,
        checkPermission(ODBCConnection, User, permission_EditWorkspaces),
        WTID = ArgMap:get_integer("wtid"),
        DirID = ArgMap:get_integer("newdirid"),
        Overwrite = ArgMap:get_boolean_default("overwrite", false),
        transaction(ODBCConnection, {  :- wtManager::move(ODBCConnection, WTID, DirID, User, Overwrite) }).

%=====================================================================================================
%METHOD: widgetTemplate_GetPath(wtid:integer) : {dirpath:string[]}
%=====================================================================================================
class predicates
    widgetTemplate_GetPath : wwMethod.
clauses
    widgetTemplate_GetPath(Context, ArgMap) = o(O) :-
        ODBCConnection = Context:odbcConnection,
        WSID = ArgMap:get_integer("wtid"),
        DirPath = transactionFunc(ODBCConnection, {  = wtManager::getDirPath(ODBCConnection, WSID) }),
        O = jsonObject::new(),
        JSONDirPath = [ s(X) || X in DirPath ],
        O:set_array("dirpath", JSONDirPath).

end implement wtManagerWebService
