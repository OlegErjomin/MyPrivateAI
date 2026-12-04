% Copyright PDC

namespace wwPlatform

implement wsManagerWebService
    open core, dbUtils, json, methodContext, appPermissions

%=====================================================================================================
% Object Initialization
%=====================================================================================================
class facts
    userStore : userStore := erroneous.

clauses
    init(Service, UserStore) :-
        userStore := UserStore,
        Service:setProc_name("workspace_AddFavorite", workspace_AddFavorite),
        Service:setProc_name("workspace_DelFavorite", workspace_DelFavorite),
        Service:setProc_name("workspace_RenameFavorite", workspace_RenameFavorite),
        Service:setProc_name("workspace_GetFavorites", workspace_GetFavorites),
        Service:setProc_name("workspace_GetRecent", workspace_GetRecent),
        Service:setProc_name("workspace_GetHomeDirContent", workspace_GetHomeDirContent),
        Service:setProc_name("workspace_GetHomeDir", workspace_GetHomeDir),
        Service:setProc_name("workspace_GetData", workspace_GetData),
        Service:setProc_name("workspace_GetDataEx", workspace_GetDataEx),
        Service:setProc_name("workspace_GetName", workspace_GetName),
        Service:setProc_name("workspace_GetInfo", workspace_GetInfo),
        Service:setProc_name("workspace_LookupByGuid", workspace_LookupByGuid),
        Service:setProc_name("workspace_GetDirContent", workspace_GetDirContent),
        Service:setProc_name("workspace_Create", workspace_Create),
        Service:setProc_name("workspace_Update", workspace_Update),
        Service:setProc_name("workspace_Rename", workspace_Rename),
        Service:setProc_name("workspace_Delete", workspace_Delete),
        Service:setProc_name("workspace_Move", workspace_Move),
        Service:setProc_name("workspace_GetDir", workspace_GetDir),
        Service:setProc_name("workspace_GetDependenciesDown", workspace_GetDependenciesDown),
        Service:setProc_name("workspace_GetDependenciesUp", workspace_GetDependenciesUp),
        Service:setProc_name("workspace_OnOpen", workspace_OnOpen),
        Service:setProc_name("workspace_GetDefaultWorkspaces", workspace_GetDefaultWorkspaces).

%=====================================================================================================
%METHOD: workspace_GetHomeDir(userid?:string) : dirid:integer    // Look up homedir for a user
%=====================================================================================================
class predicates
    workspace_GetHomeDir : wwMethod.
clauses
    workspace_GetHomeDir(Context, ArgMap) = r(DirID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        DirID = wsHomeDir::get(ODBCConnection, UserID).

%=====================================================================================================
%METHOD: workspace_GetRecent(userid?:integer) : {wsid:integer, name:string, dirid:integer, dirpath:string[]}[]        // Retrieve the Recent opened workspaces for a user.
%=====================================================================================================
class predicates
    workspace_GetRecent : wwMethod.
clauses
    workspace_GetRecent(Context, ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        RecentList = wsRecent::get(ODBCConnection, UserID),
        List =
            [ o(JSONObject) ||
                wsRecent::recent(WSID, Name, DirID, DirPath) in RecentList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("wsid", WSID),
                JSONObject:set_string("name", Name),
                JSONObject:set_integer("dirid", DirID),
                JSONDirPath = [ s(X) || X in DirPath ],
                JSONObject:set_array("dirpath", JSONDirPath)
            ].

%=====================================================================================================
%METHOD: workspace_GetFavorites(userid?:integer) : {wsid:integer, name:string}[]        // Retrieve the Favorite workspaces for a user.
%=====================================================================================================
class predicates
    workspace_GetFavorites : wwMethod.
clauses
    workspace_GetFavorites(Context, ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        FVList = wsFavorities::get(ODBCConnection, UserID),
        List =
            [ o(JSONObject) ||
                wsFavorities::favorite(WSID, Name) in FVList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("wsid", WSID),
                JSONObject:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: workspace_GetHomedirContent() : {wsid:integer, name:string}[]        // Retrieve the Favorite workspaces for a user.
%=====================================================================================================
class predicates
    workspace_GetHomedirContent : wwMethod.
clauses
    workspace_GetHomedirContent(Context, _ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DirID = wsHomeDir::get(ODBCConnection, CurrentUser),
        WSList = wsManager::getDirContent(ODBCConnection, DirID, CurrentUser),
        List =
            [ o(WSObject) ||
                tuple(WSID, WSName, _, _, _, _, GUID) in WSList,
                WSObject = jsonObject::new(),
                WSObject:set_integer("wsid", WSID),
                WSObject:set_string("name", WSName),
                WSObject:set_string("guid", GUID)
            ].

%=====================================================================================================
%METHOD: workspace_AddFavorite(wsid:integer, userid?:integer, name?:string)
%=====================================================================================================
class predicates
    workspace_AddFavorite : wwMethod.
clauses
    workspace_AddFavorite(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        WSID = ArgMap:get_integer("wsid"),
        WSName = wsManager::getName(ODBCConnection, WSID),
        Name = ArgMap:get_string_Default("name", WSName),
        transaction(ODBCConnection, {  :- wsFavorities::add(ODBCConnection, UserID, WSID, Name) }).

%=====================================================================================================
%METHOD: workspace_DelFavorite( wsid:integer, userid?:integer)
%=====================================================================================================
class predicates
    workspace_DelFavorite : wwMethod.
clauses
    workspace_DelFavorite(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        WSID = getWSID(ArgMap, "workspace_DelFavorite"),
        transaction(ODBCConnection, {  :- wsFavorities::delete(ODBCConnection, UserID, WSID) }).

%=====================================================================================================
%METHOD: workspace_RenameFavorite(wsid:integer, name:string, userid?:integer)
%=====================================================================================================
class predicates
    workspace_RenameFavorite : wwMethod.
clauses
    workspace_RenameFavorite(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        WSID = getWSID(ArgMap, "workspace_RenameFavorite"),
        Name = ArgMap:get_string("name"),
        transaction(ODBCConnection, {  :- wsFavorities::rename(ODBCConnection, UserID, WSID, Name) }).

%=====================================================================================================
%METHOD: workspace_GetData(wsid:integer) : data:string
%=====================================================================================================
class predicates
    workspace_GetData : wwMethod.
clauses
    workspace_GetData(Context, ArgMap) = s(Data) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        WSID = getWSID(ArgMap, "workspace_GetData"),
        AddToHistory = ArgMap:get_boolean_default('addToHistory', true),
        tuple(Data, _Owner, _Permissions, _Name, _Dir, _, _, _, _GUID) = wsManager::getData(ODBCConnection, CurrentUser, WSID, AddToHistory).

%=====================================================================================================
%METHOD: workspace_GetDataEx(wsid:integer) : {data:string, name:string, dir_for_ws_permissions:integer, ownerid:integer, dirpath:string[], diridpath:integer[] }
%=====================================================================================================
class predicates
    workspace_GetDataEx : wwMethod.
clauses
    workspace_GetDataEx(Context, ArgMap) = o(JSONObject) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        WSID = getWSID(ArgMap, "workspace_GetDataEx"),
        AddToHistory = ArgMap:get_boolean_default('addToHistory', true),
        tuple(Data, Owner, Permissions, Name, _Dir, DirPath, DirIDPath, DateUpdated, GUID) =
            wsManager::getData(ODBCConnection, CurrentUser, WSID, AddToHistory),
        JSONDirPath = [ s(X) || X in DirPath ],
        JSONDirIDPath = [ r(X) || X in DirIDPath ],
        JSONObject = jsonObject::new(),
        JSONObject:set_integer("dir_for_ws_permissions", convert(integer, Permissions)),
        JSONObject:set_integer("ownerid", Owner),
        JSONObject:set_string("data", Data),
        JSONObject:set_string("name", Name),
        JSONObject:set_array("dirpath", JSONDirPath),
        JSONObject:set_array("diridpath", JSONDirIDPath),
        JSONObject:set_string("guid", GUID),
        JSONObject:set_string("dateUpdated", iso8601::formatAsISO8601DateTime(DateUpdated)).

%=====================================================================================================
%METHOD: workspace_GetName(wsid:integer) : name:string
%=====================================================================================================
class predicates
    workspace_GetName : wwMethod.
clauses
    workspace_GetName(Context, ArgMap) = s(Name) :-
        ODBCConnection = Context:odbcConnection,
        WSID = getWSID(ArgMap, "workspace_GetName"),
        Name = wsManager::getName(ODBCConnection, WSID).

%=====================================================================================================
%METHOD: workspace_GetInfo(wsid:integer) : { name:string, dirid:integer, guid:string}
%=====================================================================================================
class predicates
    workspace_GetInfo : wwMethod.
clauses
    workspace_GetInfo(Context, ArgMap) = o(WSObject) :-
        ODBCConnection = Context:odbcConnection,
        WSID = getWSID(ArgMap, "workspace_GetInfo"),
        tuple(WSName, DirId, _, _, _, _, GUID) = wsManager::getInfo(ODBCConnection, WSID),
        WSObject = jsonObject::new(),
        WSObject:set_string("name", WSName),
        WSObject:set_integer("dirid", DirId),
        WSObject:set_string("guid", GUID).

%=====================================================================================================
%METHOD: workspace_LookupByGuid(guid:string) : { wsid:integer}
%=====================================================================================================
class predicates
    workspace_LookupByGuid : wwMethod.
clauses
    workspace_LookupByGuid(Context, ArgMap) = o(WSObject) :-
        ODBCConnection = Context:odbcConnection,
        Guid = ArgMap:get_string("guid"),
        if WSID = wsManager::tryGetWSIDByGuid(ODBCConnection, Guid) then
            WSObject = jsonObject::new(),
            WSObject:set_integer("wsid", WSID)
        else
            serviceException::userErrorf("Workspace with GUID % is not found", Guid)
        end if.

%=====================================================================================================
%METHOD: workspace_GetDirContent(dirid:integer) : {wsid:integer, name:string, owner:string, dateCreated:string, updatedBy?:string, dateUpdated?:string}[]
%=====================================================================================================
class predicates
    workspace_GetDirContent : wwMethod.
clauses
    workspace_GetDirContent(Context, ArgMap) = a(List) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DirID = ArgMap:get_integer("dirid"),
        WSList = wsManager::getDirContent(ODBCConnection, DirID, CurrentUser),
        List =
            [ o(WSObject) ||
                tuple(WSID, WSName, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) in WSList,
                WSObject = jsonObject::new(),
                WSObject:set_integer("wsid", WSID),
                WSObject:set_string("name", WSName),
                WSObject:set_string("owner", userStore:getUserName(ODBCConnection, Owner)),
                WSObject:set_string("dateCreated", iso8601::formatAsISO8601DateTime(DateCreated)),
                if integer(UpdatedByID) = UpdatedBy then
                    WSObject:set_string("updatedBy", userStore:getUserName(ODBCConnection, UpdatedByID))
                end if,
                WSObject:set_string("dateUpdated", iso8601::formatAsISO8601DateTime(DateUpdated)),
                WSObject:set_string("guid", GUID)
            ].

%=====================================================================================================
%METHOD: workspace_Create(name:string, dirid:integer, data:string, owneruserid?:integer, overwrite?:boolean) : wsid:integer
%=====================================================================================================
class predicates
    workspace_Create : wwMethod.
clauses
    workspace_Create(Context, ArgMap) = r(WSID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
        Owner = ArgMap:get_integer_default("owneruserid", CurrentUser),
        WSName = ArgMap:get_string("name"),
        DirID = ArgMap:get_integer("dirid"),
        Data = ArgMap:get_string("data"),
        Overwrite = ArgMap:get_boolean_default("overwrite", false),
        Temp = guid::fromNativeGuid(guid::create()),
        GUID = string::subString(Temp, 1, string::length(Temp) - 2),
        WSID = transactionFunc(ODBCConnection, {  = wsManager::create(ODBCConnection, WSName, DirID, CurrentUser, Data, Owner, Overwrite, GUID) }).

%=====================================================================================================
%METHOD: workspace_Update(wsid:integer, data:string, dateLastUpdated:string) -> { dateUpdated:string, updatedBy?:integer }
%=====================================================================================================
% dateLastUpdated is REQUIRED, despite having been left out of the documented signature - a caller written
% against the old comment fails outright on the missing parameter.
%
% It is an optimistic-concurrency check, and the failure mode is silent. If the client's stamp is older
% than the stored dateUpdated the write is SKIPPED and the response carries dateUpdated and updatedBy
% instead - HTTP 200, no error member. So a client that sends a stale stamp loses its write, and the only
% signal that it happened is the presence of updatedBy in the reply. Check for it.
%=====================================================================================================
class predicates
    workspace_Update : wwMethod.
clauses
    workspace_Update(Context, ArgMap) = Result :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
        WSID = getWSID(ArgMap, "workspace_Update"),
        Data = ArgMap:get_string("data"),
        LastUpdatedFromClient = ArgMap:get_string("dateLastUpdated"),
        tuple(_Name, _DirId, _Owner, _DateCreated, DateUpdated, UpdatedByVal, _) = wsManager::getInfo(ODBCConnection, WSID),
        JSONObjectResult = jsonObject::new(),
        if LastUpdatedFromClientGMT = iso8601::tryGetFromISO8601DateTime(LastUpdatedFromClient) and integer(UpdatedBy) = UpdatedByVal and
            LastUpdated = time::newFromGMT(DateUpdated) and FromClientGMT = time::newFromGMT(LastUpdatedFromClientGMT) and
            FromClientGMT:before(LastUpdated)
        then
            JSONObjectResult:set_string("dateUpdated", iso8601::formatAsISO8601DateTime(DateUpdated)),
            JSONObjectResult:set_integer("updatedBy", UpdatedBy)
        else
            transaction(ODBCConnection, {  :- wsManager::update(ODBCConnection, WSID, CurrentUser, Data) }),
            tuple(__Name, __DirId, __Owner, __DateCreated, DateUpdatedActual, _UpdatedByVal, _) = wsManager::getInfo(ODBCConnection, WSID),
            JSONObjectResult:set_string("dateUpdated", iso8601::formatAsISO8601DateTime(DateUpdatedActual))
        end if,
        Result = o(JSONObjectResult).

%=====================================================================================================
%METHOD: workspace_Rename(wsid:integer, name:string)
%=====================================================================================================
class predicates
    workspace_Rename : wwMethod.
clauses
    workspace_Rename(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
        WSID = getWSID(ArgMap, "workspace_Rename"),
        WSName = ArgMap:get_string("name"),
        transaction(ODBCConnection, {  :- wsManager::rename(ODBCConnection, WSID, CurrentUser, WSName) }).

%=====================================================================================================
%METHOD: workspace_Delete(wsid:integer)
%=====================================================================================================
class predicates
    workspace_Delete : wwMethod.
clauses
    workspace_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
        WSID = getWSID(ArgMap, "workspace_Delete"),
        transaction(ODBCConnection, {  :- wsManager::delete(ODBCConnection, WSID, CurrentUser) }).

%=====================================================================================================
% Both names were misspelled in the old comment: the method reads "NewDirID" (capital D), not "NewdirID",
% and "overwrite", not "overwite".
%METHOD: workspace_Move(wsid:integer, NewDirID:integer, overwrite?:boolean)
%=====================================================================================================
class predicates
    workspace_Move : wwMethod.
clauses
    workspace_Move(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
        WSID = getWSID(ArgMap, "workspace_Move"),
        NewDirID = ArgMap:get_integer("NewDirID"),
        Overwrite = ArgMap:get_boolean_default("overwrite", false),
        transaction(ODBCConnection, {  :- wsManager::move(ODBCConnection, WSID, NewDirID, CurrentUser, Overwrite) }).

%=====================================================================================================
%METHOD: workspace_GetDir(wsid:integer) : dirid:integer
%=====================================================================================================
class predicates
    workspace_GetDir : wwMethod.
clauses
    workspace_GetDir(Context, ArgMap) = r(DirID) :-
        ODBCConnection = Context:odbcConnection,
        WSID = getWSID(ArgMap, "workspace_GetDir"),
        DirID = wsManager::getDir(ODBCConnection, WSID).

%=====================================================================================================
%METHOD: workspace_GetDependenciesDown(wsid:integer) : {"Workspaces":"{WSName(DirPath) : {...}}}
%=====================================================================================================
class predicates
    workspace_GetDependenciesDown : wwMethod.
clauses
    workspace_GetDependenciesDown(Context, ArgMap) = o(JSONObjectResult) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        WSID = getWSID(ArgMap, "workspace_GetDependenciesDown"),
        WSTree = wsManager::getDependenciesDown(ODBCConnection, WSID, CurrentUser),
        O = jsonObject::new(),
        formTree(O, WSTree),
        JSONObjectResult = jsonObject::new(),
        JSONObjectResult:set_object("Workspaces", O).

class predicates
    formTree : (jsonObject JSONObject, wsManager::dependencyTree* Tree).
clauses
    formTree(_JSONObject, []) :-
        !.
    formTree(_JSONObject, [wSManager::nil | _]) :-
        !.
    formTree(JSONObject, [wsManager::tree(tuple(Name, DirPath), Subdir) | T]) :-
        Object = jsonObject::new(),
        formTree(Object, Subdir),
        Key = string::format("% (%)", Name, string::concatWithDelimiter(DirPath, @"\")),
        JSONObject:set_object(Key, Object),
        formTree(JSONObject, T).

%=====================================================================================================
%METHOD: workspace_GetDependenciesUp(wsid:integer) : [WSName1(DirPath1),...]
%=====================================================================================================
class predicates
    workspace_GetDependenciesUp : wwMethod.
clauses
    workspace_GetDependenciesUp(Context, ArgMap) = o(JSONObject) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        WSID = getWSID(ArgMap, "workspace_GetDependenciesUp"),
        WSList = wsManager::getDependenciesUp(ODBCConnection, WSID, CurrentUser),
        WSJSONList = [ s(Name) || Name in WSList ],
        JSONObject = jsonObject::new(),
        JSONObject:set_array("Workspaces", WSJSONList).

%=====================================================================================================
%METHOD: workspace_OnOpen(wsid:integer)
%=====================================================================================================
class predicates
    workspace_OnOpen : wwMethod.
clauses
    workspace_OnOpen(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        WSID = getWSID(ArgMap, "workspace_OnOpen"),
        transaction(ODBCConnection, {  :- wsManager::onOpen(ODBCConnection, WSID, CurrentUser) }).

%=====================================================================================================
%METHOD: workspace_GetDefaultWorkspaces() -> {"defaultWorkspaces" : [WS1, WS2,...]}
%=====================================================================================================
class predicates
    workspace_GetDefaultWorkspaces : wwMethod.
clauses
    workspace_GetDefaultWorkspaces(Context, _ArgMap) = DefaultWorkspaces :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        DefaultWorkspaces = wsManager::getDefaultWorkspaces(ODBCConnection, CurrentUser).

%=====================================================================================================
% Helper
%=====================================================================================================
class predicates
    getWSID : (jsonObject ArgMap, string Method) -> integer WSID.
clauses
    getWSID(ArgMap, Method) = WSIDNorm :-
        if json::r(WSID) = ArgMap:tryGet("wsid") then
            try
                WSIDNorm = math::round(WSID)
            catch _ do
                serviceException::frontendErrorf("Internal error: WSID (%) is invalid in %", WSID, Method)
            end try
        else
            serviceException::frontendErrorf("Internal error in %", Method)
        end if.

end implement wsManagerWebService
