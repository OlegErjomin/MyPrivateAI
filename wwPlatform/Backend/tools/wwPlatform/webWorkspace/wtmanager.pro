% Copyright PDC

namespace wwPlatform

implement wtmanager
    open core, common, json, dbUtils, pfc\log\, dbManagement

clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init wtmanager"),
        dataSources::addAQLRenameListener(onAQLRename),
        dataSources::addAQLValidationResponder(onAQLValidate),
        jsonWithAQL::addDataMigrateListner(onJSONMigration),
        dirManager::addBeforeDeleteListener(beforeDirDeleteAction),
        dirManager::addDeleteContentListener(dirContentDeleteAction),
        importExport::addDataImportListner(onImportFailure),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWidgetTemplates, clearCache),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        dirManager::clearDirCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWidgetTemplates),
        clearCache(ODBCConnection).

%=====================================================================================================
% Cache handling
% There are usually few Widget templates, which are seldomly updated - just cache the table!
%=====================================================================================================
domains
    wtTableEntry = tuple{integer Dir, string Name, integer Owner, string Data}.

class facts
    wtTableCache : mapM{integer WTID, wtTableEntry} := erroneous.
    %Used only under Validation and Renaming
    wtJSONCache : mapM{integer WTID, jsonValue} := mapM_redBlack_cas::new().
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearTableCache : (odbcConnection).
    clearCache : (odbcConnection).

clauses
    clearCache(ODBCConnection) :-
        cs:enter(),
        wtJSONCache:clear(),
        clearTableCache(ODBCConnection),
        cs:leave().

    clearTableCache(_) :-
        wtTableCache := erroneous.

constants
    sql_GetAll : string = "SELECT wTId,dirID,name,owner,data FROM wwWidgetTemplates".

class predicates
    getWTTableCache : (odbcConnection) -> mapM{integer WTID, wtTableEntry}.
clauses
    getWTTableCache(ODBCConnection) = WTTableCache :-
        cs:enter(),
        if isErroneous(wtTableCache) then
            WTTableCache = mapM_redBlack::new(),
            Stmt = ODBCConnection:execDirect(sql_GetAll),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(3, 1024),
                    Stmt:bindCol_string(5, 102400)
                end if,
                foreach Stmt:fetch_nd() do
                    WTID = Stmt:getColumnValue_integer(1),
                    Dir = Stmt:getColumnValue_integer(2),
                    Name = Stmt:getColumnValue_string(3),
                    Owner = Stmt:getColumnValue_integer(4),
                    Data = Stmt:getColumnValue_string(5),
                    WTTableCache:set(WTID, tuple(Dir, Name, Owner, Data))
                end foreach
            finally
                Stmt:free()
            end try,
            wtTableCache := WTTableCache
        else
            WTTableCache = wtTableCache
        end if,
        cs:leave().

class predicates
    tryGetWTTableEntry : (odbcConnection, integer WT) -> wtTableEntry determ.
clauses
    tryGetWTTableEntry(ODBCConnection, WT) = Result :-
        WTTableCache = getWTTableCache(ODBCConnection),
        Result = WTTableCache:tryGet(WT).

class predicates
    getWTTableEntry : (odbcConnection, integer WT) -> wtTableEntry.
clauses
    getWTTableEntry(ODBCConnection, WT) = Result :-
        Result = tryGetWTTableEntry(ODBCConnection, WT)
        orelse
        serviceException::userError("Widget not found").

class predicates
    getWTJSON : (odbcConnection, integer WT) -> jsonValue.
clauses
    getWTJSON(ODBCConnection, WT) = WTAsJSON :-
        if WTAsJSON = wtJSONCache:tryGet(WT) then
        else
            tuple(_, _, _, Data) = getWTTableEntry(ODBCConnection, WT),
            WTAsJSON = json::fromString(Data),
            wtJSONCache:set(WT, WTAsJSON)
        end if.

%=====================================================================================================
% Actions on update
%=====================================================================================================
class predicates
    notifyUpdate : (odbcConnection ODBCConnection, integer WTID).
clauses
    notifyUpdate(ODBCConnection, WTId) :-
        clearTableCache(ODBCConnection),
        wtJSONCache:removeKey(WTID),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWidgetTemplates).

%=====================================================================================================
% beforeDirDeleteAction
%=====================================================================================================
constants
    sql_beforeDirDeleteAction : string = "SELECT wTId FROM wwWidgetTemplates WHERE dirID=?".

class predicates
    beforeDirDeleteAction : (odbcConnection, integer Dir).
clauses
    beforeDirDeleteAction(ODBCConnection, Dir) :-
        Stmt = ODBCConnection:execDirect(sql_beforeDirDeleteAction, [integer(Dir)]),
        try
            if Stmt:fetch() then
                serviceException::userError("Dir folder is not empty - it contains widget templates")
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% dirContentDeleteAction
%=====================================================================================================
class predicates
    dirContentDeleteAction : (odbcConnection, integer* DirList, integer User).
clauses
    dirContentDeleteAction(ODBCConnection, DirList, User) :-
        foreach DirToDelete in DirList do
            WTList = getDirContent(ODBCConnection, DirToDelete, User),
            WTIDList = [ WTID || tuple(WTID, _) in WTList ],
            foreach WTID in WTIDList do
                delete(ODBCConnection, WTID, User)
            end foreach
        end foreach.

%=====================================================================================================
%=====================================================================================================
% Validate And Rename AQL references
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
    onAQLValidate(ODBCConnection) = ValidateResult :-
        log::write(log::debug, "Validate Widget Templates"),
        S = outputStream_string::new(),
        foreach tuple(WTID, tuple(DirId, WTName, _, _)) in getWTTableCache(ODBCConnection) do
            Widget = getWTJSON(ODBCConnection, WTID),
            ErrorReports = setM_redBlack::new(),
            ErrorCallBack = { (tuple(Error, ErrorContent)) :- ErrorReports:insert(tuple(WTName, DirId, tuple(Error, ErrorContent))) },
            jsonWithAQL::validate(ODBCConnection, Widget, ErrorCallBack, "widgettemplate", [], WTName),
            foreach tuple(WTName, DirId, tuple(Error, ErrorContent)) in ErrorReports do
                DirPathAsString = dirManager::getPathAsString(ODBCConnection, DirID),
                if Error = jsonWithAQL::error_InvalidAttrRef then
                    S:writef("\nINVALID Attribute reference in WidgetTemplate '%\\%': %", DirPathAsString, WTName, ErrorContent)
                elseif Error = jsonWithAQL::error_UnknownDataSource then
                    S:writef("\nUnknown DataSource '%' in WidgetTemplate '%\\%'", ErrorContent, DirPathAsString, WTName)
                end if
            end foreach
        end foreach,
        ValidateResult = S:getString().

%=====================================================================================================
% Rename Entity references
%=====================================================================================================
class predicates
    onAQLRename : dataSources::entityRenameListener.
clauses
    onAQLRename(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList) :-
        UpdateWTSet = mapM_redBlack::new(),
        foreach tuple(WTID, _) in getWTTableCache(ODBCConnection) do
            Widget = getWTJSON(ODBCConnection, WTID),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::rename(ODBCConnection, Widget, CallBack, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
                "widgettemplate"),
            if true = Updated:value then
                UpdateWTSet:set(WTId, Widget)
            end if
        end foreach,
        foreach tuple(WTID, WorkSpace) = UpdateWTSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            wtmanager::updateInternal(ODBCConnection, WTID, WorkSpaceAsString, UserID)
        end foreach.

%=====================================================================================================
% Migrate JSON Structures
%=====================================================================================================
class predicates
    onJSONMigration : jsonWithAQL::dataMigrateListner.
clauses
    onJSONMigration(ODBCConnection, UserID, NewVersionID) :-
        UpdateWTSet = mapM_redBlack::new(),
        foreach tuple(WTID, tuple(_, WTName, _, _)) in getWTTableCache(ODBCConnection) do
            Widget = getWTJSON(ODBCConnection, WTID),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::dataMigrate(ODBCConnection, NewVersionID, Widget, CallBack, "widgettemplate", WTName),
            if true = Updated:value then
                UpdateWTSet:set(WTId, Widget)
            end if
        end foreach,
        foreach tuple(WTID, WorkSpace) = UpdateWTSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            wtmanager::updateInternal(ODBCConnection, WTID, WorkSpaceAsString, UserID)
        end foreach.

%=====================================================================================================
% getDirRoot
%=====================================================================================================
class facts
    rootid : integer := erroneous.

clauses
    getDirRoot(ODBCConnection) = rootid :-
        if isErroneous(rootid) then
            rootid := dirManager::getSubDir(ODBCConnection, dirManager::dir_rootid, "WidgetTemplates")
        end if.

%=====================================================================================================
%=====================================================================================================
% Method support
%=====================================================================================================
%=====================================================================================================
%
%
%=====================================================================================================
% getData
%=====================================================================================================
clauses
    getData(ODBCConnection, WTId, User) = Data :-
        tuple(Dir, _, _, Data) = getWTTableEntry(ODBCConnection, WTID),
        dirPermissions::checkFolderViewPermission(ODBCConnection, Dir, User).

%=====================================================================================================
% getDirContent
% Return the list of Widget's in a given folder
%=====================================================================================================
clauses
    getDirContent(ODBCConnection, Dir, User) = List :-
        dirManager::checkExist(ODBCConnection, Dir),
        dirPermissions::checkFolderViewPermission(ODBCConnection, Dir, User),
        List = [ tuple(WTID, Name) || tuple(WTID, tuple(Dir, Name, _, _)) in getWTTableCache(ODBCConnection) ].

%=====================================================================================================
% get all visible widgets for a given user
%=====================================================================================================
clauses
    getAllVisible(ODBCConnection, User) =
        [ tuple(WTID, Name, Dir, DirPath) ||
            tuple(WTID, tuple(Dir, Name, _, _)) in getWTTableCache(ODBCConnection),
            if 0 >< dirPermissions::permission_ViewFolder ** dirPermissions::getForUser(ODBCConnection, Dir, User) then
                DirPath = dirManager::getPath(ODBCConnection, Dir)
            else
                fail
            end if
        ].

%=====================================================================================================
% create Widget
%=====================================================================================================
constants
    sql_Create : string = "INSERT INTO wwWidgetTemplates (name,dirID,data,owner) VALUES (?,?,?,?)".
    sql_CreateSystemVersioned : string = "INSERT INTO wwWidgetTemplates (name,dirID,data,owner,SysUser) VALUES (?,?,?,?,?)".

clauses
    create(ODBCConnection, Name, Dir, Data, User, Overwrite) = WTID :-
        checkNameLength(Name),
        dirPermissions::checkFolderSaveNewPermission(ODBCConnection, Dir, User),
        dirManager::checkExist(ODBCConnection, Dir),
        if true = Overwrite and WTID = tryGetWTID(ODBCConnection, Name, Dir) then
            update(ODBCConnection, WTID, User, Data)
        else
            ExistingUserID = if User = userStore::systemUser then userStore::user_administrator else User end if,
            try
                if dataSources::isSysUserExists(ODBCConnection, "wwWidgetTemplates") then
                    ODBCConnection:execCommand(sql_CreateSystemVersioned,
                        [string(Name), integer(Dir), string(Data), integer(ExistingUserID), integer(ExistingUserID)])
                else
                    ODBCConnection:execCommand(sql_Create, [string(Name), integer(Dir), string(Data), integer(ExistingUserID)])
                end if,
                WTID = getIdentityValue(ODBCConnection, "wwWidgetTemplates"),
                notifyUpdate(ODBCConnection, WTID)
            catch _ do
                serviceException::userError("Could not create widget")
            end try
        end if.

%=====================================================================================================
% update Widget
%=====================================================================================================
constants
    sql_Update : string = "UPDATE wwWidgetTemplates SET data=? WHERE wTId=?".
    sql_UpdateSystemVersioned : string = "UPDATE wwWidgetTemplates SET data=?, SysUser=? WHERE wTId=?".

clauses
    update(ODBCConnection, WTID, User, Data) :-
        OldOwner = getOwner(ODBCConnection, WTID),
        Dir = getDir(ODBCConnection, WTID),
        dirPermissions::checkWSUpdatePermission(ODBCConnection, Dir, User, OldOwner),
        checkWTExist(ODBCConnection, WTID),
        try
            ExistingUserID = if User = userStore::systemUser then userStore::user_administrator else User end if,
            if dataSources::isSysUserExists(ODBCConnection, "wwWidgetTemplates") then
                Stmt = ODBCConnection:execDirect(sql_UpdateSystemVersioned, [string(Data), integer(ExistingUserID), integer(WTID)])
            else
                Stmt = ODBCConnection:execDirect(sql_Update, [string(Data), integer(WTID)])
            end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not update widget")
        end try,
        notifyUpdate(ODBCConnection, WTID).

%=====================================================================================================
% get Widget ID by name, dir
%=====================================================================================================
class predicates
    tryGetIDByNameDir : (odbcConnection, string Name, integer DirID) -> integer ID determ.
clauses
    tryGetIDByNameDir(ODBCConnection, Name, DirID) = WTID :-
        WTTableCache = getWTTableCache(ODBCConnection),
        tuple(WTID, tuple(DirID, Name, _, _)) in WTTableCache,
        !.

%=====================================================================================================
% update the content  based on Attribute renamings in Entity Model Editor
%=====================================================================================================
constants
    sql_UpdateInternal : string = "UPDATE wwWidgetTemplates SET data=? WHERE wTId=?".
    sql_UpdateInternalSystemVersioned : string = "UPDATE wwWidgetTemplates SET data=?, SysUser=? WHERE wTId=?".

class predicates
    updateInternal : (odbcConnection, integer WTID, string Data, integer UserID).
clauses
    updateInternal(ODBCConnection, WTID, Data, UserID) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwWidgetTemplates") then
            ODBCConnection:execCommand(sql_UpdateInternalSystemVersioned, [string(Data), integer(UserID), integer(WTID)])
        else
            ODBCConnection:execCommand(sql_UpdateInternal, [string(Data), integer(WTID)])
        end if,
        notifyUpdate(ODBCConnection, WTID).

%=====================================================================================================
% rename
%=====================================================================================================
constants
    sql_ReName : string = "UPDATE wwWidgetTemplates SET name=? WHERE wTId=?".
    sql_ReNameSystemVersioned : string = "UPDATE wwWidgetTemplates SET name=?, SysUser=? WHERE wTId=?".

clauses
    rename(ODBCConnection, WTID, User, Name) :-
        checkWTExist(ODBCConnection, WTID),
        checkNameLength(Name),
        Dir = getDir(ODBCConnection, WTID),
        dirPermissions::checkFolderManagePermission(ODBCConnection, Dir, User),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwWidgetTemplates") then
                Stmt = ODBCConnection:execDirect(sql_ReNameSystemVersioned, [string(Name), integer(User), integer(WTID)])
            else
                Stmt = ODBCConnection:execDirect(sql_ReName, [string(Name), integer(WTID)])
            end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not rename widget")
        end try,
        notifyUpdate(ODBCConnection, WTID).

%=====================================================================================================
% delete
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwWidgetTemplates WHERE wTId=?".

clauses
    delete(ODBCConnection, WTID, User) :-
        checkWTExist(ODBCConnection, WTID),
        Dir = getDir(ODBCConnection, WTID),
        dirPermissions::checkFolderManagePermission(ODBCConnection, Dir, User),
        try
            Stmt = ODBCConnection:execDirect(sql_Delete, [integer(WTID)]),
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not delete Widget")
        end try,
        notifyUpdate(ODBCConnection, WTID).

%=====================================================================================================
% move
%=====================================================================================================
constants
    sql_Move : string = "UPDATE wwWidgetTemplates SET dirID=? WHERE wTId=?".
    sql_MoveSystemVersioned : string = "UPDATE wwWidgetTemplates SET dirID=?, SysUser=? WHERE wTId=?".

clauses
    move(ODBCConnection, WTID, NewDir, User, Overwrite) :-
        dirManager::checkExist(ODBCConnection, NewDir),
        dirPermissions::checkFolderManagePermission(ODBCConnection, NewDir, User),
        if true = Overwrite then
            Name = getName(ODBCConnection, WTID),
            if tuple(NewDir, Name, _Owner, _Data) in wtTableCache:valueList and ExistingWTID = tryGetWTID(ODBCConnection, Name, NewDir) then
                delete(ODBCConnection, ExistingWTID, User)
            end if
        end if,
        if dataSources::isSysUserExists(ODBCConnection, "wwWidgetTemplates") then
            Stmt = ODBCConnection:execDirect(sql_MoveSystemVersioned, [integer(NewDir), integer(User), integer(WTID)])
        else
            Stmt = ODBCConnection:execDirect(sql_Move, [integer(NewDir), integer(WTID)])
        end if,
        try
            checkOneRowModified(Stmt)
        catch _ do
            serviceException::userError("Could not move Widget to new folder")
        finally
            Stmt:free()
        end try,
        notifyUpdate(ODBCConnection, WTID).

%=====================================================================================================
% export
%=====================================================================================================
clauses
    export(ODBCConnection, User, HomeDir, DirExportList, WidgetExportList, Accum) :-
        AllDirsToExport =
            [ X ||
                ExportDir in DirExportList,
                X = dirManager::getVisibleSubDir_nd(ODBCConnection, ExportDir, User)
            ],
        foreach tuple(WTID, tuple(Dir, Name, _, WSAsString)) in getWTTableCache(ODBCConnection) do
            if (WTID in WidgetExportList or Dir in AllDirsToExport) and
                0 >< dirPermissions::permission_ViewFolder ** dirPermissions::getForUser(ODBCConnection, Dir, User)
            then
                DirPath = dirManager::getPathFromTo(ODBCConnection, HomeDir, Dir),
                WSObject = jsonObject::fromString(WSAsString),
                try
                    jsonWithAQL::convertForExport(ODBCConnection, o(WSObject), "widgettemplate", Dir)
                catch _ do
                    % If widget refers to not existing Dir
                    succeed
                end try,
                ExportAsSting = json::asString(o(WSObject)),
                Accum:insert(tuple(WTID, Name, DirPath, ExportAsSting, ""))
            end if
        end foreach.

%=====================================================================================================
% import
%=====================================================================================================
clauses
    import(ODBCConnection, Templates, UserID, ImportDir, DropPath, Override) = Messages :-
        Messages = setM_redBlack::new(),
        foreach WT in Templates do
            JSONObject = jsonObject::fromString(WT),
            Name = JSONObject:get_string("name"),
            WTAsString = JSONObject:get_string("data"),
            WTObject = jsonObject::fromString(WTAsString),
            jsonWithAQL::convertForImport(ODBCConnection, o(WTObject), "widgettemplate", 1, Name, Messages),
            ImportAsString = json::asString(o(WTObject)),
            checkNameLength(Name),
            dirManager::checkExist(ODBCConnection, ImportDir),
            dirPermissions::checkFolderSaveNewPermission(ODBCConnection, ImportDir, UserID),
            DirPath = if JSONDirPath = JSONObject:tryGet_array("dirpath") then [ Dir || s(Dir) in JSONDirPath ] else [] end if,
            Dir = if DropPath = true then ImportDir else dirManager::createPath(ODBCConnection, UserID, ImportDir, DirPath) end if,
            SPath = if DropPath = true then "" else string::concatWithDelimiter(DirPath, "\\") end if,
            if WTID = tryGetIDByNameDir(ODBCConnection, Name, Dir) then
                if true = Override then
                    update(ODBCConnection, WTID, UserID, ImportAsString),
                    Messages:insert(tuple(false, string::format("Widget Template '%s'(%s) updated", Name, SPath)))
                else
                    Messages:insert(tuple(true, string::format("Widget Template '%s'(%s) already exists", Name, SPath)))
                end if
            else
                _ = create(ODBCConnection, Name, Dir, ImportAsString, UserID, false),
                Messages:insert(tuple(false, string::format("New Widget Template '%s'(%s) created", Name, SPath)))
            end if
        end foreach.

%=====================================================================================================
% Get dir path for wt
%=====================================================================================================
clauses
    getDirPath(ODBCConnection, WTID) = DirPath :-
        WTDirID = getDir(ODBCConnection, WTID),
        DirPath = dirManager::getPath(ODBCConnection, WTDirID).

%=====================================================================================================
% Utility Predicates
%=====================================================================================================
class predicates
    tryGetWTID : (odbcConnection, string Name, integer Dir) -> integer WSID determ.
clauses
    tryGetWTID(ODBCConnection, Name, Dir) = WTID :-
        WTTableCache = getWTTableCache(ODBCConnection),
        tuple(WTID, tuple(Dir, Name, _, _)) in WTTableCache,
        !.

class predicates
    getDir : (odbcConnection, integer WTID) -> integer Dir.
clauses
    getDir(ODBCConnection, WTID) = Dir :-
        tuple(Dir, _, _, _) = getWTTableEntry(ODBCConnection, WTID).

class predicates
    getOwner : (odbcConnection, integer WTID) -> integer Owner.
clauses
    getOwner(ODBCConnection, WTID) = Owner :-
        tuple(_, _, Owner, _) = getWTTableEntry(ODBCConnection, WTID).

class predicates
    checkWTExist : (odbcConnection, integer WTID).
clauses
    checkWTExist(ODBCConnection, WTID) :-
        _ = getWTTableEntry(ODBCConnection, WTID).

clauses
    getName(ODBCConnection, WTId) = Name :-
        tuple(_, Name, _, _) = getWTTableEntry(ODBCConnection, WTID).

%=====================================================================================================
% Validate database content
%=====================================================================================================
class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(_ODBCConnection, _UserStore) :-
        % test(ODBCConnection),
        !.
        /*
Right now we have a problem since we just delete User records; they should instead have a Validity period!
Also; we might link to applications, that has different usermanagement strategies; the checking of valid users must be done in the usermanagement module
Also; Valid user must be checked in User module - not in this!!!
        KnownUsers = UserStore:getAllUsers(ODBCConnection),
        WTTableCache = getWTTableCache(ODBCConnection),
        if tuple(_, tuple(_, _, Owner, _)) in WTTableCache and not(Owner in KnownUsers) then
            log::writef(log::error, "wwWidgetTemplates refers unknown Users")
        end if.
*/

end implement wtmanager
