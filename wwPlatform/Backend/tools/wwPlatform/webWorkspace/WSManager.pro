% Copyright PDC

namespace wwPlatform

implement wSManager
    open core, dbutils, common, json, pfc\log, dbManagement, appSettings

%class facts
%    logStats : boolean := false.
clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init wSManager"),
        dataSources::addAQLRenameListener(onAQLRename),
        dataSources::addAQLValidationResponder(onAQLValidate),
        jsonWithAQL::addDataMigrateListner(onJSONMigration),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces, clearCache),
        dirManager::addBeforeDeleteListener(beforeDirDelete),
        dirManager::addDeleteContentListener(dirContentDeleteAction),
        importExport::addDataImportListner(onImportFailure),
        /* REVISIT:
        appSettings::register(ODBCConnection,
            [
                setting("logging/Logging Statistics", bool([default(false), apply({ (_, Val) :- logStats := Val })]),
                    layout("logging", "logging", onelineelem("Log usage statistics")))
            ]),
        */
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces),
        dirManager::clearDirCache(ODBCConnection),
        clearCache(ODBCConnection).

%=====================================================================================================
% Cache handling
%    - wsCache caches the workspace Data from a WS is first loaded: it is assumed that WS content can be big and is slow to access?????
%    - wsTableCache caches rest of table
%    ( If needed then a Dir->WS list can later be added... )
%=====================================================================================================
domains
    wsTableEntry = tuple{integer Dir, string Name, integer Owner, gmtTimeValue DateCreated, gmtTimeValue DateUpdated, value UpdatedBy, string GUID}.

% Caching of the DB table
class facts
    wsTableCache : mapM{integer WSID, wsTableEntry} := erroneous.
    %Definition string is read only when used
    wsStringCache : mapM{integer WSID, string Data} := mapM_redBlack_cas::new().
    %Used only under Validation and Renaming
    wsJSONCache : mapM{integer WSID, jsonValue} := mapM_redBlack_cas::new().
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        cs:enter(),
        wsTableCache := erroneous,
        wsStringCache:clear(),
        wsJSONCache:clear(),
        cs:leave().

class predicates
    clearwsTableCache : ().
clauses
    clearwsTableCache() :-
        cs:enter(),
        wsTableCache := erroneous,
        cs:leave().

constants
    sql_GetAll : string = "SELECT wSID,dirID,name,owner,dateCreated,dateUpdated,updatedBy,idguid FROM wwWorkspaces".

class predicates
    getWSTableCache : (odbcConnection) -> mapM{integer WSID, wsTableEntry}.
clauses
    getWSTableCache(ODBCConnection) = WSTableCache :-
        cs:enter(),
        if isErroneous(wsTableCache) then
            WSTableCache = mapM_redBlack::new(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            Stmt = ODBCConnection:execDirect(sql_GetAll),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(3, 1024),
                    Stmt:bindCol_string(8, 1024)
                end if,
                foreach Stmt:fetch_nd() do
                    WSID = Stmt:getColumnValue_integer(1),
                    Dir = Stmt:getColumnValue_integer(2),
                    Name = Stmt:getColumnValue_string(3),
                    Owner = Stmt:getColumnValue_integer(4),
                    DateCreated = Stmt:getColumnValue_gmtTimeValue(5),
                    DateUpdated = if Stmt:isNull(6) then 0 else Stmt:getColumnValue_gmtTimeValue(6) end if,
                    UpdatedBy = Stmt:getColumnValue(7),
                    GUID = Stmt:getColumnValue_string(8),
                    WSTableCache:set(WSID, tuple(Dir, Name, Owner, DateCreated, DateUpdated, UpdatedBy, GUID))
                end foreach
            finally
                Stmt:free()
            end try,
            wsTableCache := WSTableCache
        else
            WSTableCache = wsTableCache
        end if,
        cs:leave().

class predicates
    tryGetWSTableEntry : (odbcConnection, integer WS) -> wsTableEntry determ.
clauses
    tryGetWSTableEntry(ODBCConnection, WS) = Result :-
        WSTableCache = getWSTableCache(ODBCConnection),
        Result = WSTableCache:tryGet(WS).

class predicates
    getWSTableEntry : (odbcConnection, integer WS) -> wsTableEntry.
clauses
    getWSTableEntry(ODBCConnection, WS) = tryGetWSTableEntry(ODBCConnection, WS) otherwise serviceException::userError("Workspace does not exist").

constants
    sql_Get : string = "SELECT data FROM wwWorkspaces WHERE wSID=?".

class predicates
    getWSString : (odbcConnection, integer WS) -> string WSAsString.
clauses
    getWSString(ODBCConnection, WSID) = Result :-
        if Result = wsStringCache:tryGet(WSID) then
        else
            Stmt = ODBCConnection:execDirect(sql_Get, [integer(WSID)]),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 102400)
                end if,
                if not(Stmt:fetch()) then
                    serviceException::userError("Workspace does not exist")
                end if,
                Result = Stmt:getColumnValue_string(1)
            finally
                Stmt:free()
            end try,
            wsStringCache:set(WSID, Result)
        end if.

constants
    sql_GetAllWSStrings : string = "SELECT wSID, data FROM wwWorkspaces".

class predicates
    loadAllWSStrings : (odbcConnection).
clauses
    loadAllWSStrings(ODBCConnection) :-
        Stmt = ODBCConnection:execDirect(sql_GetAllWSStrings),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 102400)
            end if,
            foreach Stmt:fetch_nd() do
                WSID = Stmt:getColumnValue_integer(1),
                Data = Stmt:getColumnValue_string(2),
                wsStringCache:set(WSID, Data)
            end foreach
        finally
            Stmt:free()
        end try.

class predicates
    getWSJSON : (odbcConnection, integer WS) -> jsonValue.
clauses
    getWSJSON(ODBCConnection, WS) = WorkSpaceAsJSON :-
        if WorkSpaceAsJSON = wsJSONCache:tryGet(WS) then
        else
            Data = getWSString(ODBCConnection, WS),
            WorkSpaceAsJSON = json::fromString(Data),
            wsJSONCache:set(WS, WorkSpaceAsJSON)
        end if.

%=====================================================================================================
% Listeners handling
%=====================================================================================================
class facts
    openListener_db : (openListener).
    deleteListener_db : (deleteListener).

clauses
    addOpenListener(P) :-
        assert(openListener_db(P)).

clauses
    addDeleteListener(P) :-
        assert(deleteListener_db(P)).

class predicates
    notifyOpen : (odbcConnection ODBCConnection, integer UserId, integer WSID, boolean AddToRecent).
clauses
    notifyOpen(ODBCConnection, UserID, WSID, AddToRecent) :-
        foreach openListener_db(Listener) do
            Listener(ODBCConnection, UserID, WSID, AddToRecent)
        end foreach.

class predicates
    notifyDelete : (odbcConnection ODBCConnection, integer WSID).
clauses
    notifyDelete(ODBCConnection, WSID) :-
        wsStringCache:removeKey(WSID),
        wsJSONCache:removeKey(WSID),
        clearwsTableCache(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces),
        foreach deleteListener_db(Listener) do
            Listener(ODBCConnection, WSID)
        end foreach.

class predicates
    notifyCreate : (odbcConnection ODBCConnection).
clauses
    notifyCreate(ODBCConnection) :-
        clearwsTableCache(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces).

class predicates
    notifyRename : (odbcConnection ODBCConnection, integer WSID, string NewName).
clauses
    notifyRename(ODBCConnection, _WSID, _NewName) :-
        clearwsTableCache(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces).

class predicates
    notifyUpdate : (odbcConnection ODBCConnection, integer WSID).
clauses
    notifyUpdate(ODBCConnection, WSID) :-
        wsStringCache:removeKey(WSID),
        wsJSONCache:removeKey(WSID),
        clearwsTableCache(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces),
        tableDispatcher::sse_NotifyWorkspaceUpdated(ODBCConnection, WSID).

class predicates
    notifyMove : (odbcConnection ODBCConnection, integer WSID).
clauses
    notifyMove(ODBCConnection, _WSID) :-
        clearwsTableCache(),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces).

%=====================================================================================================
%=====================================================================================================
% Validate And Rename AQL references in Workspace definitions
%=====================================================================================================
%=====================================================================================================
%
%
%=====================================================================================================
% Validate all AQL references
%=====================================================================================================
class predicates
    onAQLValidate : dataSources::validationResponder.
clauses
    onAQLValidate(ODBCConnection) = S:getString() :-
        loadAllWSStrings(ODBCConnection),
        log::write(log::debug, "Validate Workspaces"),
        S = outputStream_string::new(),
        foreach tuple(WSID, tuple(DirId, WSName, _, _, _, _, _)) in getWSTableCache(ODBCConnection) do
            Workspace = getWSJSON(ODBCConnection, WSID),
            ErrorReports = setM_redBlack::new(),
            ErrorCallBack = { (tuple(Errortype, ErrorContent)) :- ErrorReports:insert(tuple(WSName, DirId, tuple(Errortype, ErrorContent))) },
            jsonWithAQL::validate(ODBCConnection, Workspace, ErrorCallBack, "workspace", [], WSName),
            foreach tuple(WSName, DirId, tuple(ErrorType, ErrorContent)) in ErrorReports do
                DirPathAsString = dirManager::getPathAsString(ODBCConnection, DirID),
                if ErrorType = jsonWithAQL::error_NotExistingWS then
                    S:writef("\nWorkspace '%\\%' refers to not existing workspace '%s'", DirPathAsString, WSName, ErrorContent)
                elseif ErrorType = jsonWithAQL::error_NotExistingTheme then
                    S:writef("\nWorkspace '%\\%' refers to not existing theme %", DirPathAsString, WSName, ErrorContent)
                elseif ErrorType = jsonWithAQL::error_InvalidAttrRef then
                    S:writef("\nINVALID Attribute reference in workspace '%\\%': %", DirPathAsString, WSName, ErrorContent)
                elseif ErrorType = jsonWithAQL::error_UnknownDataSource then
                    S:writef("\nUnknown DataSource % is referenced  in workspace '%\\%'", ErrorContent, DirPathAsString, WSName)
                else
                    serviceException::userError("Validation internal error. Unknown error type.")
                end if
            end foreach
        end foreach.

%=====================================================================================================
% Rename Entity references in Workspaces and Widgets
%=====================================================================================================
class predicates
    onAQLRename : dataSources::entityRenameListener.
clauses
    onAQLRename(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList) :-
        UpdateWSSet = mapM_redBlack::new(),
        foreach tuple(WSID, _) in getWSTableCache(ODBCConnection) do
            Workspace = getWSJSON(ODBCConnection, WSID),
            Updated = varM_boolean::new(false),
            CallBack = Updated:setTrue,
            jsonWithAQL::rename(ODBCConnection, Workspace, CallBack, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
                "workspace"),
            if true = Updated:value then
                UpdateWSSet:set(WSId, Workspace)
            end if
        end foreach,
        foreach tuple(WSID, WorkSpace) = UpdateWSSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            wsmanager::updateInternal(ODBCConnection, WSID, WorkSpaceAsString, UserID)
        end foreach.

%=====================================================================================================
% Migrate JSON Structures
%=====================================================================================================
class predicates
    onJSONMigration : jsonWithAQL::dataMigrateListner.
clauses
    onJSONMigration(ODBCConnection, UserID, NewVersionID) :-
        UpdateWSSet = mapM_redBlack::new(),
        foreach tuple(WSID, tuple(_, WSName, _, _, _, _, _)) in getWSTableCache(ODBCConnection) do
            Workspace = getWSJSON(ODBCConnection, WSID),
            Updated = varM_boolean::new(false),
            CallBack = Updated:setTrue,
            jsonWithAQL::dataMigrate(ODBCConnection, NewVersionID, WorkSpace, CallBack, "workspace", WSName),
            if true = Updated:value then
                UpdateWSSet:set(WSId, Workspace)
            end if
        end foreach,
        foreach tuple(WSID, WorkSpace) = UpdateWSSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            wsmanager::updateInternal(ODBCConnection, WSID, WorkSpaceAsString, UserID)
        end foreach.

%=====================================================================================================
% getDirRoot
%=====================================================================================================
class facts
    rootid : integer := erroneous.

clauses
    getDirRoot(ODBCConnection) = rootid :-
        if isErroneous(rootid) then
            rootid := dirManager::getSubDir(ODBCConnection, dirManager::dir_rootid, "WorkSpaces")
        end if.

%=====================================================================================================
%=====================================================================================================
% Method support
%=====================================================================================================
%=====================================================================================================
%
%
%=====================================================================================================
% Return the data for a workspace
%=====================================================================================================
clauses
    getData(ODBCConnection, UserID, WSID, AddToRecent) = Result :-
        Dir = getDir(ODBCConnection, WSID),
        dirPermissions::checkFolderViewPermission(ODBCConnection, Dir, UserID),
        Data = getWSString(ODBCConnection, WSID),
        Permissions = dirPermissions::getForUser(ODBCConnection, Dir, UserID),
        dirPermissions::errorIfNotSet(ODBCConnection, dirPermissions::permission_ViewFolder, Dir, Permissions),
        tuple(Name, _DirId, Owner, _DateCreated, LastUpdated, _UpdatedBy, Guid) = getInfo(ODBCConnection, WSID),
        tuple(DirPath, DirIDPath) = dirManager::getPathEx(ODBCConnection, Dir),
        Result = tuple(Data, Owner, Permissions, Name, Dir, DirPath, DirIDPath, LastUpdated, Guid),
        notifyOpen(ODBCConnection, UserID, WSID, AddToRecent).

%=====================================================================================================
% return the list of workspaces in a directory
%=====================================================================================================
clauses
    getDirContent(_ODBCConnection, -1, _UserID) = [] :-
        !.
    getDirContent(ODBCConnection, Dir, UserID) = List :-
        dirManager::checkExist(ODBCConnection, Dir),
        dirPermissions::checkFolderViewPermission(ODBCConnection, Dir, UserID),
        WSTableCache = getWSTableCache(ODBCConnection),
        List =
            [ tuple(WSId, WSName, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) ||
                tuple(WSID, tuple(Dir, WSName, Owner, DateCreated, DateUpdated, UpdatedBy, GUID)) in WSTableCache
            ].

%=====================================================================================================
% create a new workspace in a directory
%=====================================================================================================
constants
    sql_Create : string = "INSERT INTO wwWorkspaces (dirID,name,data,owner,dateCreated,updatedBy,idguid) VALUES (?,?,?,?,?,?,?)".
    sql_CreateWithTabLock : string =
        "INSERT INTO wwWorkspaces WITH(TABLOCK) (dirID,name,data,owner,dateCreated,updatedBy,idguid) VALUES (?,?,?,?,?,?,?)".
    sql_CreateSystemVersioned : string =
        "INSERT INTO wwWorkspaces (dirID,name,data,owner,dateCreated,updatedBy,idguid, SysUser) VALUES (?,?,?,?,?,?,?,?)".
    sql_CreateSystemVersionedWithTabLock : string =
        "INSERT INTO wwWorkspaces WITH(TABLOCK) (dirID,name,data,owner,dateCreated,updatedBy,idguid, SysUser) VALUES (?,?,?,?,?,?,?,?)".

clauses
    create(ODBCConnection, WSName, Dir, UserID, Data, Owner, Overwrite, GUID, WithTablock) = WSID :-
        checkNameLength(WSName),
        dirManager::checkExist(ODBCConnection, Dir),
        dirPermissions::checkFolderSaveNewPermission(ODBCConnection, Dir, UserID),
        ServerType = getServerType(ODBCConnection),
        if true = Overwrite and WSID = tryGetWSID(ODBCConnection, WSName, Dir) then
            update(ODBCConnection, WSID, UserID, Data)
        else
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            try
                ExistingOwnerID = if UserID = userStore::systemUser then userStore::user_administrator else UserID end if,
                if dataSources::isSysUserExists(ODBCConnection, "wwWorkspaces") then
                    SQL = if true = WithTablock then sql_CreateSystemVersionedWithTabLock else sql_CreateSystemVersioned end if,
                    ODBCConnection:execCommand(SQL,
                        [
                            integer(Dir),
                            string(WSName),
                            string(Data),
                            integer(ExistingOwnerID),
                            gmtTimeValue(Now),
                            integer(ExistingOwnerID),
                            string(GUID),
                            integer(Owner)
                        ])
                else
                    SQL = if WithTablock = true and ServerType = ms_sql then sql_CreateWithTabLock else sql_Create end if,
                    ODBCConnection:execCommand(SQL,
                        [
                            integer(Dir),
                            string(WSName),
                            string(Data),
                            integer(ExistingOwnerID),
                            gmtTimeValue(Now),
                            integer(ExistingOwnerID),
                            string(GUID)
                        ])
                end if,
                notifyCreate(ODBCConnection),
                WSID = getWSID(ODBCConnection, WSName, Dir)
            catch _ do
                serviceException::userError("Workspace could not be created")
            end try
        end if.

%=====================================================================================================
% update the content of a workspace
%=====================================================================================================
constants
    sql_Update : string = "UPDATE wwWorkspaces SET data=?,dateUpdated=?,updatedBy=? WHERE wSID=?".
    sql_UpdateSystemVersioned : string = "UPDATE wwWorkspaces SET data=?,dateUpdated=?,updatedBy=?, SysUser=? WHERE wSID=?".

clauses
    update(ODBCConnection, WSID, UserID, Data) :-
        checkExist(ODBCConnection, WSID),
        Dir = getDir(ODBCConnection, WSID),
        OldOwner = getOwner(ODBCConnection, WSID),
        dirPermissions::checkWSUpdatePermission(ODBCConnection, Dir, UserID, OldOwner),
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ExistingUserID = if UserID = userStore::systemUser then userStore::user_administrator else UserID end if,
        if dataSources::isSysUserExists(ODBCConnection, "wwWorkspaces") then
            ODBCConnection:execCommand(sql_UpdateSystemVersioned,
                [string(Data), gmtTimeValue(Now), integer(ExistingUserID), integer(ExistingUserID), integer(WSID)])
        else
            ODBCConnection:execCommand(sql_Update, [string(Data), gmtTimeValue(Now), integer(ExistingUserID), integer(WSID)])
        end if,
        notifyUpdate(ODBCConnection, WSID).

%=====================================================================================================
% update the content of a workspace based on Attribute renamings in Entity Model Editor
%=====================================================================================================
constants
    sql_UpdateInternal : string = "UPDATE wwWorkspaces SET data=? WHERE wSID=?".
    sql_UpdateInternalSystemVersioned : string = "UPDATE wwWorkspaces SET data=?, SysUser=? WHERE wSID=?".

class predicates
    updateInternal : (odbcConnection, integer WSID, string Data, integer CurrentUser).
clauses
    updateInternal(ODBCConnection, WSID, Data, CurrentUser) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwWorkspaces") then
            ODBCConnection:execCommand(sql_UpdateInternalSystemVersioned, [string(Data), integer(CurrentUser), integer(WSID)])
        else
            ODBCConnection:execCommand(sql_UpdateInternal, [string(Data), integer(WSID)])
        end if,
        notifyUpdate(ODBCConnection, WSID).

%=====================================================================================================
% rename a workspace
%=====================================================================================================
constants
    sql_Rename : string = "UPDATE wwWorkspaces SET name=? WHERE wSID=?".
    sql_RenameSystemVersioned : string = "UPDATE wwWorkspaces SET name=?, SysUser=? WHERE wSID=?".

clauses
    rename(ODBCConnection, WSID, UserID, NewName) :-
        checkNameLength(NewName),
        checkExist(ODBCConnection, WSID),
        Dir = getDir(ODBCConnection, WSID),
        dirPermissions::checkFolderManagePermission(ODBCConnection, Dir, UserID),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwWorkspaces") then
                Stmt = ODBCConnection:execDirect(sql_RenameSystemVersioned, [string(NewName), integer(UserID), integer(WSID)])
            else
                Stmt = ODBCConnection:execDirect(sql_Rename, [string(NewName), integer(WSID)])
            end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Workspace could not be renamed")
        end try,
        notifyRename(ODBCConnection, WSID, NewName).

%=====================================================================================================
% delete a workspace
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwWorkspaces WHERE wSID=?".

clauses
    delete(ODBCConnection, WSID, UserID) :-
        checkExist(ODBCConnection, WSID),
        Dir = getDir(ODBCConnection, WSID),
        dirPermissions::checkFolderManagePermission(ODBCConnection, Dir, UserID),
        notifyDelete(ODBCConnection, WSID),
        try
            Stmt = ODBCConnection:execDirect(sql_Delete, [integer(WSID)]),
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch TraceId do
            exception::continue_user(TraceId, "Workspace could not be deleted")
        end try.

%=====================================================================================================
% move a Ws to a new directory
%=====================================================================================================
constants
    sql_Move : string = "UPDATE wwWorkspaces SET dirID=? WHERE wSID=?".
    sql_MoveSystemVersioned : string = "UPDATE wwWorkspaces SET dirID=?, SysUser=? WHERE wSID=?".

clauses
    move(ODBCConnection, WSID, NewDir, User, Overwrite) :-
        dirManager::checkExist(ODBCConnection, NewDir),
        OldDir = getDir(ODBCConnection, WSID),
        dirPermissions::checkFolderManagePermission(ODBCConnection, OldDir, User),
        dirPermissions::checkFolderManagePermission(ODBCConnection, NewDir, User),
        if true = Overwrite and Name = tryGetNameByID(ODBCConnection, WSID) and
            tuple(NewDir, Name, _Owner, _DateCreated, _DateUpdated, _UpdatedBy, _GUID) in wsTableCache:valueList and
            ExistingWSID = tryGetWSID(ODBCConnection, Name, NewDir)
        then
            delete(ODBCConnection, ExistingWSID, User)
        end if,
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwWorkspaces") then
                Stmt = ODBCConnection:execDirect(sql_MoveSystemVersioned, [integer(NewDir), integer(User), integer(WSID)])
            else
                Stmt = ODBCConnection:execDirect(sql_Move, [integer(NewDir), integer(WSID)])
            end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Workspace could not be moved")
        end try,
        notifyMove(ODBCConnection, WSID).

%=====================================================================================================
% export
%=====================================================================================================
clauses
    export(ODBCConnection, User, HomeDir, DirExportList, ExportWSIDList, Accum) :-
        AllDirsToExport =
            [ X ||
                ExportDir in DirExportList,
                X = dirManager::getVisibleSubDir_nd(ODBCConnection, ExportDir, User)
            ],
        foreach tuple(WSID, tuple(Dir, Name, _, _, _, _, GUID)) in getWSTableCache(ODBCConnection) do
            if WSID in ExportWSIDList or Dir in AllDirsToExport then
                DirPath = dirManager::getPathFromTo(ODBCConnection, HomeDir, Dir),
                tuple(WSAsString, _, _, _, _, _, _, _, _) = getData(ODBCConnection, User, WSId, false),
                WSObject = jsonObject::fromString(WSAsString),
                jsonWithAQL::convertForExport(ODBCConnection, o(WSObject), "workspace", Dir),
                ExportAsSting = json::asString(o(WSObject)),
                if not(Accum:contains(tuple(WSID, Name, DirPath, ExportAsSting, GUID))) then
                    Accum:insert(tuple(WSID, Name, DirPath, ExportAsSting, GUID))
                end if
            end if
        end foreach.

%=====================================================================================================
% import Workspaces
%=====================================================================================================
domains
    wsList = tuple{string WSName, string* WSDirPath}*.
    wsDependencyMap = mapM{tuple{string WSName, string* WSDirPath}, wsList}.

clauses
    import(ODBCConnection, Workspaces, UserID, ImportDir, DropPath, Override, UseImportWSGUID) = Messages :-
        Messages = setM_redBlack::new(),
        WSDependencyMap = mapM_redBlack::new(),
        WSMap = mapM_redBlack::new(),
        foreach WS in Workspaces do
            JSONObject = jsonObject::fromString(WS),
            Name = JSONObject:get_string("name"),
            WSAsString = JSONObject:get_string("data"),
            WSObject = jsonObject::fromString(WSAsString),
            % REVISIT: should it be used somehow?
            % @@@ JHA the following is just to preserve GUIDs on read from Import file -
            % guids must be ensured to be globally unique.
            % I.e. if the guid exists in existing workspaces the it must be moved to the dir and name specified in the import file
            % if name and dir already exists, then the new imported workspace should get name "NNN(n)" or "NNN(n+1)" if NNN(n) already exists
            GUID = JSONObject:tryGet_string("guid") otherwise string::subString(guid::fromNativeGuid(guid::create()), 1, 36),
            checkNameLength(Name),
            dirManager::checkExist(ODBCConnection, ImportDir),
            dirPermissions::checkFolderSaveNewPermission(ODBCConnection, ImportDir, UserID),
            DirPath = if JSONDirPath = JSONObject:tryGet_array("dirpath") then [ Dir || s(Dir) in JSONDirPath ] else [] end if,
            ChildWorkspaces = jsonWithAQL::getChildWorkspacesAsNames(ODBCConnection, o(WSObject), DirPath),
            WSDependencyMap:set(tuple(Name, DirPath), ChildWorkspaces),
            WSMap:set(tuple(Name, DirPath), tuple(GUID, WSObject))
        end foreach,
        WSList = makeWSImportOrder(WSDependencyMap),
        WSFailedList = importWorkspacesInner(ODBCConnection, UserID, ImportDir, DropPath, Override, false, WSMap, WSList, Messages, UseImportWSGUID),
        if WSFailedList <> [] then
            _ = importWorkspacesInner(ODBCConnection, UserID, ImportDir, DropPath, Override, true, WSMap, WSFailedList, Messages, UseImportWSGUID)
        end if.

class predicates
    importWorkspacesInner : (odbcConnection ODBCConnection, integer UserID, integer ImportDir, boolean DropPath, boolean Override,
        boolean ReturnError, mapM{tuple{string Name, string* DirPath}, tuple{string GUID, jsonObject Obj}} WSMap, wsList WSList,
        setM{tuple{boolean IsError, string Message}} Messages, boolean UseImportWSGUID) -> wsList FailedWSList.
clauses
    importWorkspacesInner(ODBCConnection, UserID, ImportDir, DropPath, Override, ReturnError, WSMap, WSList, Messages, UseImportWSGUID) =
            WSFailedList:value :-
        WSFailedList = varM{tuple{string WSName, string* WSDirPath}*}::new([]),
        foreach tuple(Name, DirPath) in WSList do
%@@@ Get the GUID from imported object
            tuple(GUID, WSObject) = WSMap:get(tuple(Name, DirPath)),
            log::writef(log::debug, "Import WS %", Name),
            Dir = if DropPath = true then ImportDir else dirManager::createPathEx(ODBCConnection, UserID, ImportDir, DirPath) end if,
            if -1 = Dir then
                Messages:insert(
                    tuple(false,
                        string::format("Impossible to import Workspace '%s' because of directory: %", Name,
                            string::concatWithDelimiter(DirPath, "\\"))))
            else
                IsError = varM_boolean::new(false),
                jsonWithAQL::convertForImport(ODBCConnection, o(WSObject), "workspace", Dir, Name, Messages, ReturnError, IsError),
                if IsError:value = true then
                    WSFailedList:value := [tuple(Name, DirPath) | WSFailedList:value]
                else
                    ImportAsString = json::asString(o(WSObject)),
                    SPath = if DropPath = true then "" else string::concatWithDelimiter(DirPath, "\\") end if,
% @@@ JHA if workspace with GUID already exists we should infact update that workspace, not the workspace found by name here..
                    if UseImportWSGUID = true then
                        if WSIDExisting = tryGetWSIDByGuid(ODBCConnection, GUID) then
                            updateWS(ODBCConnection, WSIDExisting, UserID, Name, Spath, Override, ImportAsString, Messages)
                        else
                            _ = create(ODBCConnection, Name, Dir, UserID, ImportAsString, UserID, false, GUID, true),
                            Messages:insert(tuple(false, string::format("New Workspace '%s'(%s) is created", Name, SPath)))
                        end if
                    elseif WSID = tryGetWSID(ODBCConnection, Name, Dir) then
                        updateWS(ODBCConnection, WSID, UserID, Name, Spath, Override, ImportAsString, Messages)
                        % elseif  then
                    else
                        Temp = guid::fromNativeGuid(guid::create()),
                        GUIDNew = string::subString(Temp, 1, string::length(Temp) - 2),
                        _ = create(ODBCConnection, Name, Dir, UserID, ImportAsString, UserID, false, GUIDNew, true),
                        Messages:insert(tuple(false, string::format("New Workspace '%s'(%s) is created", Name, SPath)))
                    end if
                end if
            end if
        end foreach.

class predicates
    updateWS : (odbcConnection, integer WSID, integer UserID, string Name, string SPath, boolean Override, string Data,
        setM{tuple{boolean IsError, string Message}} Messages).
clauses
    updateWS(ODBCConnection, WSID, UserID, Name, SPath, Override, ImportAsString, Messages) :-
        if true = Override then
            update(ODBCConnection, WSID, UserID, ImportAsString),
            Messages:insert(tuple(false, string::format("Workspace#%d '%s'(%s) updated", WSID, Name, SPath)))
        else
            Messages:insert(tuple(true, string::format("Workspace '%s'(%s) already exists", Name, SPath)))
        end if.

%=====================================================================================================
% Make WS import order. First import workspaces that do not depend on others.
%=====================================================================================================
class predicates
    makeWSImportOrder : (wsDependencyMap) -> wsList WSList.
clauses
    makeWSImportOrder(WSDependencyMap) = Result:value :-
        Result = varM{tuple{string WSName, string* DirPath}*}::new([]),
        foreach tuple(tuple(WSName, WSPath), List) in WSDependencyMap do
            collectWS(Result, List, WSDependencyMap),
            if not(tuple(WSName, WSPath) in Result:value) then
                Result:value := list::append(Result:value, [tuple(WSName, WSPath)])
            end if
        end foreach.

%=====================================================================================================
% Collect workspaces recursively
%=====================================================================================================
class predicates
    collectWS : (varM{wsList}, wsList, wsDependencyMap).
clauses
    collectWS(_Result, [], _WSDependencyMap) :-
        !.
    collectWS(Result, List, WSDependencyMap) :-
        foreach tuple(WSName, WSPath) in List do
            if List = [] then
                if not(tuple(WSName, WSPath) in Result:value) then
                    Result:value := list::append(Result:value, [tuple(WSName, WSPath)])
                end if
            elseif ChildWSList = WSDependencyMap:tryGet(tuple(WSName, WSPath)) then
                collectWS(Result, ChildWSList, WSDependencyMap),
                if not(tuple(WSName, WSPath) in Result:value) then
                    Result:value := list::append(Result:value, [tuple(WSName, WSPath)])
                end if
            end if
        end foreach.

%=====================================================================================================
% Utility Predicates
%=====================================================================================================
clauses
    tryGetNameByID(ODBCConnection, WSID) = Name :-
        WSTableCache = getWSTableCache(ODBCConnection),
        tuple(_, Name, _, _, _, _, _) = WSTableCache:tryGet(WSID).

clauses
    getDir(ODBCConnection, WSID) = Dir :-
        tuple(Dir, _, _, _, _, _, _) = getWSTableEntry(ODBCConnection, WSID).

clauses
    getName(ODBCConnection, WSId) = Name :-
        tuple(_, Name, _, _, _, _, _) = getWSTableEntry(ODBCConnection, WSID).

clauses
    getInfo(ODBCConnection, WSId) = tuple(Name, Dir, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) :-
        tuple(Dir, Name, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) = getWSTableEntry(ODBCConnection, WSID).

clauses
    tryGetInfo(ODBCConnection, WSId) = tuple(Name, Dir, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) :-
        tuple(Dir, Name, Owner, DateCreated, DateUpdated, UpdatedBy, GUID) = tryGetWSTableEntry(ODBCConnection, WSID).

class predicates
    getOwner : (odbcConnection, integer WSID) -> integer Owner.
clauses
    getOwner(ODBCConnection, WSID) = Owner :-
        tuple(_, _, Owner, _, _, _, _) = getWSTableEntry(ODBCConnection, WSID).

clauses
    tryGetWSID(ODBCConnection, Name, Dir) = WSID :-
        WSTableCache = getWSTableCache(ODBCConnection),
        tuple(WSID, tuple(Dir, Name, _, _, _, _, _)) in WSTableCache,
        !.

clauses
    getDirAndWSID_nd(ODBCConnection, Name) = tuple(Dir, WSID) :-
        WSTableCache = getWSTableCache(ODBCConnection),
        tuple(WSID, tuple(Dir, Name, _, _, _, _, _)) in WSTableCache.

clauses
    tryGetWSIDByName(ODBCConnection, Name) = WSID :-
        WSTableCache = getWSTableCache(ODBCConnection),
        tuple(WSID, tuple(_, Name, _, _, _, _, _)) in WSTableCache,
        !.

clauses
    tryGetWSIDByGuid(ODBCConnection, Guid) = WSID :-
        WSTableCache = getWSTableCache(ODBCConnection),
        tuple(WSID, tuple(_, _, _, _, _, _, Guid)) in WSTableCache,
        !.

class predicates
    getWSID : (odbcConnection, string Name, integer Dir) -> integer WSID.
clauses
    getWSID(ODBCConnection, Name, Dir) = WSID :-
        WSID = tryGetWSID(ODBCConnection, Name, Dir)
        orelse
        serviceException::userErrorf("Workspace does not exist in folder").

class predicates
    beforeDirDelete : (odbcConnection, integer Dir).
clauses
    beforeDirDelete(ODBCConnection, Dir) :-
        WSTableCache = getWSTableCache(ODBCConnection),
        if tuple(_, tuple(Dir, _, _, _, _, _, _)) in WSTableCache then
            serviceException::userError("Folder is not empty")
        end if.

%=====================================================================================================
% dirContentDeleteAction
%=====================================================================================================
class predicates
    dirContentDeleteAction : (odbcConnection, integer* DirList, integer User).
clauses
    dirContentDeleteAction(ODBCConnection, DirList, User) :-
        foreach DirToDelete in DirList do
            WSList = getDirContent(ODBCConnection, DirToDelete, User),
            WSIDList = [ WSID || tuple(WSID, _, _, _, _, _, _) in WSList ],
            foreach WSID in WSIDList do
                delete(ODBCConnection, WSID, User)
            end foreach
        end foreach.

%=====================================================================================================
% checkExist
%=====================================================================================================
clauses
    checkExist(ODBCConnection, WSID) :-
        _ = getWSTableEntry(ODBCConnection, WSID).

%=====================================================================================================
% doesExist
%=====================================================================================================
clauses
    doesExist(ODBCConnection, WSID) :-
        _ = tryGetWSTableEntry(ODBCConnection, WSID).

%=====================================================================================================
% Get WSID workspace dependencies
%=====================================================================================================
clauses
    getDependenciesDown(ODBCConnection, WSID, User) = ChildWSNames :-
        tuple(WSAsString, _, _, _, _, _, _, _, _) = getData(ODBCConnection, User, WSID, false),
        WSObject = jsonObject::fromString(WSAsString),
        ChildWorkspacesIDs = jsonWithAQL::getChildWorkspaces(ODBCConnection, o(WSObject)),
        ChildWSNames = getWSDependencyTree(ODBCConnection, User, ChildWorkspacesIDs).

class predicates
    getWSDependencyTree : (odbcConnection, integer User, integer* ChildWorkspacesIDs) -> dependencyTree* WSDependencyTree.
clauses
    getWSDependencyTree(_ODBCConnection, _User, []) = [nil] :-
        !.
    getWSDependencyTree(ODBCConnection, User, ChildWorkspacesIDs) = WSDependencyTree :-
        WSDependencyTree =
            [ tree(tuple(X, DirPath), Subtree) ||
                ID in ChildWorkspacesIDs,
                X = tryGetNameByID(ODBCConnection, ID),
                tuple(WSAsString, _, _, _, _, DirPath, _, _, _) = getData(ODBCConnection, User, ID, false),
                WSObject = jsonObject::fromString(WSAsString),
                ChildIDs = jsonWithAQL::getChildWorkspaces(ODBCConnection, o(WSObject)),
                Subtree = getWSDependencyTree(ODBCConnection, User, ChildIDs)
            ].

%=====================================================================================================
% Get workspaces that depend on WSID
%=====================================================================================================
clauses
    getDependenciesUp(ODBCConnection, WSID, User) = WSList:value :-
        WSList = varM{string*}::new([]),
        foreach tuple(ID, tuple(_, WSName, _, _, _, _, _)) in getWSTableCache(ODBCConnection) do
            tuple(WSAsString, _, _, _, _, DirPath, _, _, _) = getData(ODBCConnection, User, ID, false),
            WSObject = jsonObject::fromString(WSAsString),
            ChildWorkspacesIDs = jsonWithAQL::getChildWorkspaces(ODBCConnection, o(WSObject)),
            if WSID in ChildWorkspacesIDs then
                WSInfo = string::format("% (%)", WSName, string::concatWithDelimiter(DirPath, @"\")),
                WSList:value := list::append([WSInfo], WSList:value)
            end if
        end foreach.

%=====================================================================================================
% Get dependency map
%=====================================================================================================
    getWSDependencies(ODBCConnection, User) = [tuple("workspaces", Content:value)] :-
        Content = varM{tuple{tuple{string Name, integer ID}, tuple{string ObjType, string ObjName}*}*}::new([]),
        foreach tuple(ID, tuple(_, WSName, _, _, _, _, _)) in getWSTableCache(ODBCConnection) do
            tuple(WSAsString, _, _, _, _, DirPath, _, _, _) = getData(ODBCConnection, User, ID, false),
            WSFullName = string::format("% (%)", WSName, string::concatWithDelimiter(DirPath, @"\")),
            WSObject = jsonObject::fromString(WSAsString),
            ChildWorkspacesIDs = jsonWithAQL::getChildWorkspaces(ODBCConnection, o(WSObject)),
            WSList =
                [ tuple("ws", WS) ||
                    WSChildId in ChildWorkspacesIDs,
                    try
                        tuple(_, _, _, Name, _, DirPath1, _, _, _) = getData(ODBCConnection, User, WSChildId, false),
                        WS = string::format("% (%)", Name, string::concatWithDelimiter(DirPath1, @"\"))
                    catch _ do
                        WS = string::format("WS % (not found)", WSChildId)
                    end try
                ],
            Themes = jsonWithAQL::getThemes(ODBCConnection, o(WSObject)),
            ThemeList = [ tuple("theme", Theme) || Theme in Themes ],
            Content:value := [tuple(tuple(WSFullName, ID), list::append(WSList, ThemeList)) | Content:value]
        end foreach.

%=====================================================================================================
% OnOpen
%=====================================================================================================
%constants
%    sql_InsertWSUsage : string = "INSERT INTO wwWSUsage (UserID,WSID,Time)VALUES (?,?,?)".
clauses
    onOpen(_ODBCConnection, _WSID, _UserID). /* :-
        if true = logStats then
            checkExist(ODBCConnection, WSID),
            Now = time::getCurrentGmtTimeValue(),
            try
                ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
                ODBCConnection:execCommand(sql_InsertWSUsage, [integer(UserID), integer(WSID), gmtTimeValue(Now)])
            catch _ do
                serviceException::userError("Workspace statistics could not be added")
            end try
        end if.*/

%=====================================================================================================
% OnUpdate Workspace
%=====================================================================================================
/* WHY??????????????
clauses
    onUpdate(DataSourceConnection, CurrentUser, EM, EntityName, Old, New) :-
        handleAppSpecificUpdate(DataSourceConnection, CurrentUser, EM, EntityName, Old, New).

class predicates
    handleAppSpecificUpdate : (odbcConnection DataSourceConnection, integer CurrentUser, wwPlatform\entityModel EM, string EntityName,
        tuple{string* OldAttrNames, json::jsonValue* OldAttrValues}, tuple{string* AttrNames, json::jsonValue* AttrValues}).
clauses
    handleAppSpecificUpdate(DataSourceConnection, _CurrentUser, _, EntityName, tuple(OldAttrNames, OldAttrValues), _) :-
        if string::toLowerCase(EntityName) = "wwworkspaces" then
            OldAttrNamesLowercase = list::map(OldAttrNames, string::toLowerCase),
            L = list::zip(OldAttrNamesLowercase, OldAttrValues),
            if tuple("wsid", r(WSID)) in L then
                notifyUpdate(DataSourceConnection, math::round(WSID))
            end if
        end if.
*/
%=====================================================================================================
% Validate database content
%=====================================================================================================
class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(_ODBCConnection, _UserStore) :-
        !.
        /*
Right now we have a problem since we just delete User records; they should instead have a Validity period!
Also; we might link to applications, that has different usermanagement strategies; the checking of valid users must be done in the usermanagement module
Also; Valid user must be checked in User module - not in this!!!
        KnownUsers = UserStore:getAllUsers(ODBCConnection),
        WSTableCache = getWSTableCache(ODBCConnection),
        if tuple(_, tuple(_, _, Owner, _, _, UpdatedBy)) in WSTableCache and
            (not(Owner in KnownUsers) or UpdatedBy = integer(UpdatedByID) and UpdatedByID >< -1 and not(UpdatedByID in KnownUsers))
        then
            log::writef(log::error, "wwWorkspaces refers unknown Users or Owners")
        end if.
*/

%=====================================================================================================
% Convert workspaces from one datasource to another
%=====================================================================================================
clauses
    convertWorkspaces(ODBCConnection, Src, Dest) :-
        SrcEM = dataSources::getEntityModel(ODBCConnection, Src),
        DestEM = dataSources::getEntityModel(ODBCConnection, Dest),
        UpdateWSSet = mapM_redBlack::new(),
        foreach tuple(WSID, _) in getWSTableCache(ODBCConnection) do
            Workspace = getWSJSON(ODBCConnection, WSID),
            Updated = varM_boolean::new(false),
            CallBack = Updated:setTrue,
            jsonWithAQL::renameToNewDataSource(ODBCConnection, Workspace, CallBack, tuple(SrcEM, DestEM), Src),
            UpdateWSSet:set(WSId, Workspace)
        end foreach,
        foreach tuple(WSID, WorkSpace) = UpdateWSSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            WSObject = jsonObject::fromString(WorkSpaceAsString),
            jsonWithAQL::replaceDataSourceID(ODBCConnection, o(WSObject), Src, Dest),
            WorkSpaceAsStringFinal = json::asString(o(WSObject)),
            wsmanager::updateInternal(ODBCConnection, WSID, WorkSpaceAsStringFinal, 0)
        end foreach.

%=====================================================================================================
% Get default workspaces
%=====================================================================================================
clauses
    getDefaultWorkspaces(ODBCConnection, UserID) = o(DefaultWorkspacesObj) :-
        Value = appSettings::getKeyValue("workspace/default"),
        try
            DefWSObj = jsonObject::fromString(Value),
            DefaultWorkspaces =
                if o(DefWorkspaceObj) = DefWSObj:tryGet("workspace") then
                    [ r(toTerm(WSID)) ||
                        WSID in DefWorkspaceObj:keyList,
                        wsManager::doesExist(ODBCConnection, toTerm(WSID)),
                        DirID = getDir(ODBCConnection, toTerm(WSID)),
                        dirManager::doesExist(ODBCConnection, DirID),
                        Permissions = dirPermissions::getForUser(ODBCConnection, DirID, UserID),
                        0 >< dirPermissions::permission_ViewFolder ** Permissions
                    ]
                else
                    []
                end if,
            DefaultWorkspacesObj = jsonObject::new(),
            DefaultWorkspacesObj:set_array("defaultWorkspaces", DefaultWorkspaces)
        catch _ do
            DefaultWorkspacesObj = jsonObject::new(),
            DefaultWorkspacesObj:set_array("defaultWorkspaces", [])
        end try.

end implement wSManager
