% Copyright PDC
%
% @desc
% TODO
% 1. Think of the table listener?
% 2. Cache handling ? Resource data can be very big. Should we cache at all?
%
% I assumed we should to implement a table like:
% ·       Resource(ID, DirID, Name, Type, Ressource)
% ( Where DirID is a reference to the Dirmanager. )
% (We can let ID be a GUID – or we can have an extra column with GUID. )
%
% We can store information in two tables:  (And Type could belong to either of these…)
% ·       Resource_description(ID, DirID, Name, Type, Ressource)
% ·       Resource_data(ID, Ressource)
%
% If we want, we can store the resources in the filesystem as:
% ·       <ID>
% ·       <GUID.Type>
% ·       <ID.Type>
% ·       <DirID.Name.Type>
% ·       <Path/Name.Type>
%
% We can refer the ressources in frontend as either:
% ·       ID
% ·       Path\Name.Type
% Depending on a choice for the application.
%
% Do you assume that the MIME type is part of the name?
% Decisions for first implementation
% ·       Just one table.
% ·       No GUID.
% ·       Frontend references in HTML as Path\Name.Type
% ·       ID’s are passed to the RessourceManager widget as numbers.
% ·       No fileStorage in first versionJ

namespace wwPlatform

implement resourceManager
    open core, json, pfc\log, dbManagement

class facts
    file_path : string := erroneous.

%=====================================================================================================
% Init module with reference to DirTree for permission checking
%=====================================================================================================
constants
    tempUploadedFilesDir = "Temporary Uploaded Files".

clauses
    init(FilePath, ODBCConnection) :-
        file_path := getTempFilePath(FilePath),
        clearFiles(),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirTree, clearCache),
        dirManager::addDeleteContentListener(dirContentDeleteAction),
        importExport::addDataImportListner(onImportFailure).

%=====================================================================================================
% Get temporary file path to store imported file resources
%=====================================================================================================
clauses
    getTempFilePath(FilePath) = TempFilePath :-
        TempFilePath =
            fileName::normalize(
                string::concatWithDelimiter(
                    [directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", tempUploadedFilesDir, FilePath], @"\")),
        if not(directory::existExactDirectory(TempFilePath)) then
            directory::makeDirectoryPath(TempFilePath)
        end if.

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces),
        clearFiles(),
        clearCache(ODBCConnection).

%=====================================================================================================
% cache handling
%=====================================================================================================
%dirCache : mapM{integer Dir, tuple{string Name, integer Parent, integer Owner}} := erroneous.
%subDirCache : mapM{integer Dir, setM{integer SubDir}} := erroneous.
% Caching of the DB table
class facts
    resTableCache : mapM{string ResID, tuple{integer DirId, string Name}} := erroneous.
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        cs:enter(),
        %subDirCache := erroneous,
        %dirCache := erroneous,
        resTableCache := erroneous,
        cs:leave().

class predicates
    clearFiles : ().
clauses
    clearFiles() :-
        directory::forAllFiles(file_path, file::delete).

constants
    sql_GetAll = "SELECT guid,dirId,Name FROM wwResource".

class predicates
    getResTableCache : (odbcConnection) -> map{string ResID, tuple{integer DirId, string Name}}.
clauses
    getResTableCache(ODBCConnection) = ResTableCache :-
        cs:enter(),
        try
            if isErroneous(resTableCache) then
                ResTableCache = mapM_redBlack::new(),
                Stmt = ODBCConnection:execDirect(sql_GetAll),
                try
                    if dbManagement::getServerType(ODBCConnection) = dbmanagement::oracle then
                        Stmt:bindCol_string(1, 1024),
                        Stmt:bindCol_string(3, 1024)
                    end if,
                    foreach Stmt:fetch_nd() do
                        ResIDValue = Stmt:getColumnValue(1),
                        if ResIDValue = core::string(ResID) then
                        elseif ResIDValue = core::string8(V) then
                            ResID = string8::fromUtf8(V)
                        else
                            ResID = ""
                        end if,
                        Dir = Stmt:getColumnValue_integer(2),
                        Name = Stmt:getColumnValue_string(3),
                        ResTableCache:set(ResID, tuple(Dir, Name))
                    end foreach
                finally
                    Stmt:free()
                end try,
                resTableCache := ResTableCache
            else
                ResTableCache = resTableCache
            end if
        finally
            cs:leave()
        end try.

class predicates
    handleCreateAndUpdate : (odbcConnection ODBCConnection).
clauses
    handleCreateAndUpdate(ODBCConnection) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree).

%=====================================================================================================
% resource_GetRootDir
%=====================================================================================================
clauses
    getRootDir(ODBCConnection) = dirManager::getSubDir(ODBCConnection, dirManager::dir_rootid, "Resources").

%=====================================================================================================
% resource_GetDirContent
%=====================================================================================================
constants
    mssql_GetResourceDirContent = "SELECT guid, Name, isnull(MimeType,''), dateUpdated, isnull(DATALENGTH(Data),0) FROM wwResource WHERE dirId=?".
    orasql_GetResourceDirContent = "SELECT guid, Name, NVL(MimeType,''), dateUpdated, NVL(LENGTH(Data),0) FROM wwResource WHERE dirId=?".

clauses
    getDirContent(ODBCConnection, DirId, UserID) = List :-
        dirManager::checkExist(ODBCConnection, DirId),
        dirPermissions::checkFolderViewPermission(ODBCConnection, DirId, UserID),
        try
            RootDir = getRootDir(ODBCConnection),
            Path = ["resources" | dirManager::getPathDownFrom(ODBCConnection, RootDir, DirId)],
            Query = if getServerType(ODBCConnection) = oracle then orasql_GetResourceDirContent else mssql_GetResourceDirContent end if,
            Stmt = ODBCConnection:execDirect(Query, [integer(DirId)]),
            try
                if dbManagement::getServerType(ODBCConnection) = dbmanagement::oracle then
                    Stmt:bindCol_string(1, 2048),
                    Stmt:bindCol_string(2, 2048),
                    Stmt:bindCol_string(3, 2048)
                end if,
                Stmt:bindCol_real(5),
                List =
                    [ tuple(ResId, ResName, MimeType, TimeStamp, Length, ThumnailUrl) ||
                        Stmt:fetch_nd(),
                        ResIDValue = Stmt:getColumnValue(1),
                        if ResIDValue = core::string(ResID) then
                        elseif ResIDValue = core::string8(V) then
                            ResID = string8::fromUtf8(V)
                        else
                            ResID = ""
                        end if,
                        ResName = Stmt:getColumnValue_string(2),
                        MiMeTypeValue = Stmt:getColumnValue(3),
                        if MiMeTypeValue = core::string(MiMeType) then
                        elseif MiMeTypeValue = core::string8(V1) then
                            MiMeType = string8::fromUtf8(V1)
                        else
                            MiMeType = ""
                        end if,
                        TimeStamp = Stmt:getColumnValue_gmtTimeValue(4),
                        Length = Stmt:getColumnValue_real(5),
                        FullPath = list::append(Path, [toString(ResId)]),
                        ThumnailUrl = string::format("%?thumbnail=true", string::concatWithDelimiter(FullPath, "/"))
                    ]
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not get resource dir content'")
        end try.

%=====================================================================================================
% resource_GetBy...
% All getters use common routine to retrieve data from the ODBC statement
%=====================================================================================================
constants
    mssql_ResourceGetByID = "SELECT dirId, Name, isnull(MimeType,''), dateUpdated, isnull(DATALENGTH(Data),0) FROM wwResource WHERE guid=?".
    orasql_ResourceGetByID = "SELECT dirId, Name, NVL(MimeType,''), dateUpdated, NVL(LENGTH(Data),0) FROM wwResource WHERE guid=?".

class predicates
    tryGetByID : (odbcConnection, string ID) -> resource determ.
clauses
    tryGetByID(ODBCConnection, ID) = resource(ID, DirID, Name, MimeType, TimeStamp, Length) :-
        try
            Query = if getServerType(ODBCConnection) = oracle then orasql_ResourceGetByID else mssql_ResourceGetByID end if,
            Stmt = ODBCConnection:prepare(Query),
            try
                Stmt:bindParameter_string(1, 50),
                Stmt:setParameterValue(1, string(ID)),
                Stmt:bindCol_integer(1),
                Stmt:bindCol_string(2, 255),
                Stmt:bindCol_string(3, 100),
                Stmt:bindCol_time(4),
                Stmt:bindCol_real(5),
                Stmt:execute(),
                Stmt:fetch(),
                DirID = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2),
                MimeTypeValue = Stmt:getColumnValue(3),
                if MimeTypeValue = core::string(MimeType) then
                elseif MimeTypeValue = core::string8(V) then
                    MimeType = string8::fromUtf8(V)
                else
                    MimeType = ""
                end if,
                TimeStamp = Stmt:getColumnValue_gmtTimeValue(4),
                Length = Stmt:getColumnValue_real(5)
            finally
                Stmt:free()
            end try
        catch _ do
            fail
        end try.

%=====================================================================================================
% resource_GetByUrl
% Return resource for given URL. The last URL element is treated as ID, or Name
%=====================================================================================================
constants
    mssql_ResourceGetByNameDir = "SELECT guid, isnull(MimeType,''), dateUpdated, isnull(DATALENGTH(Data),0) FROM wwResource WHERE dirId=? AND Name=?".
    orasql_ResourceGetByNameDir = "SELECT guid, NVL(MimeType,''), dateUpdated, NVL(LENGTH(Data),0) FROM wwResource WHERE dirId=? AND Name=?".
    getByUrlErrorMessage = "Could not find resource with URL %".

clauses
    tryGetByUrl(ODBCConnection, Url) = Resource :-
        PathList = string::split(Url, "/"),
        LastElement = list::tryGetLast(PathList),
        if Resource = tryGetByID(ODBCConnection, string::toUpperCase(string::replaceAll(LastElement, "\"", ""))) then
        else
            Name = LastElement,
            ResourcePath = list::difference(PathList, [Name]),
            DirId = dirManager::tryGetDirByPath(ODBCConnection, dirManager::dir_rootid, ResourcePath),
            Query = if getServerType(ODBCConnection) = oracle then orasql_ResourceGetByNameDir else mssql_ResourceGetByNameDir end if,
            Stmt = ODBCConnection:execDirect(Query, [integer(DirId), string(Name)]),
            try
                Stmt:bindCol_real(4),
                Stmt:fetch(),
                ID = Stmt:getColumnValue_string(1),
                MimeTypeValue = Stmt:getColumnValue(2),
                if MimeTypeValue = core::string(MimeType) then
                elseif MimeTypeValue = core::string8(V) then
                    MimeType = string8::fromUtf8(V)
                else
                    MimeType = ""
                end if,
                TimeStamp = Stmt:getColumnValue_gmtTimeValue(3),
                Length = Stmt:getColumnValue_real(4),
                Resource = resource(ID, DirId, Name, MimeType, TimeStamp, Length)
            catch _ do
                serviceException::userErrorf(getByUrlErrorMessage, Url)
            finally
                Stmt:free()
            end try
        end if.

%=====================================================================================================
% resource_Get
%=====================================================================================================
clauses
    get(ODBCConnection, ResID, CurrentUser) = ResourceDescriptor :-
        DirId = checkResourceExists(ODBCConnection, ResID),
        dirPermissions::checkFolderViewPermission(ODBCConnection, DirId, CurrentUser),
        ResourceDescriptor = tryGetByID(ODBCConnection, ResID)
        orelse
        serviceException::userError("Could not find resource'").

%=====================================================================================================
% resource_GetData
%=====================================================================================================
constants
    sql_GetResourceData = "SELECT MimeType, Data FROM wwResource WHERE guid=?".
    getDataErrorMessage = "Could not get resource data".

clauses
    getData(ODBCConnection, ResId, CurrentUser) = tuple(MimeType, Data) :-
        DirId = checkResourceExists(ODBCConnection, ResId),
        dirPermissions::checkFolderViewPermission(ODBCConnection, DirId, CurrentUser),
        try
            Stmt = ODBCConnection:execDirect(sql_GetResourceData, [string(ResId)]),
            try
                if Stmt:fetch() then
                    MimeTypeValue = Stmt:getColumnValue(1),
                    if MimeTypeValue = core::string(MimeType) then
                    elseif MimeTypeValue = core::string8(V) then
                        MimeType = string8::fromUtf8(V)
                    else
                        MimeType = ""
                    end if,
                    Data = Stmt:getColumnValue_binary(2)
                else
                    serviceException::userError(getDataErrorMessage)
                end if
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError(getDataErrorMessage)
        end try.

%=====================================================================================================
% resource_GetThumbnail
%=====================================================================================================
constants
    sql_GetResourceThumbnail = "SELECT Thumbnail FROM wwResource WHERE guid=?".

clauses
    getThumbnail(ODBCConnection, ResId) = Data :-
        Stmt = ODBCConnection:execDirect(sql_GetResourceThumbnail, [string(ResId)]),
        try
            if Stmt:fetch() then
                Data = Stmt:getColumnValue_binary(1)
            else
                serviceException::userErrorf("Could not get thumbnail for resource with ID %", ResId)
            end if
        catch _ do
            serviceException::userErrorf("Could not get thumbnail for resource with ID %", ResId)
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Check if resource exists
%=====================================================================================================
constants
    sql_CheckResourceExists = "SELECT dirId FROM wwResource WHERE guid=?".
    resourceErrorMsg = "Resource does not exist".

class predicates
    checkResourceExists : (odbcConnection, string ResId) -> integer DirId.
clauses
    checkResourceExists(ODBCConnection, ResId) = DirId :-
        try
            Stmt = ODBCConnection:execDirect(sql_CheckResourceExists, [string(ResId)]),
            try
                if Stmt:fetch() then
                    DirId = Stmt:getColumnValue_integer(1)
                else
                    serviceException::userError(resourceErrorMsg)
                end if
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError(resourceErrorMsg)
        end try.

%=====================================================================================================
% Check if resource exists
%=====================================================================================================
class predicates
    checkIfResourceExists : (odbcConnection, string ResGuid) determ.
clauses
    checkIfResourceExists(ODBCConnection, ResGuid) :-
        try
            Stmt = ODBCConnection:execDirect(sql_CheckResourceExists, [string(ResGuid)]),
            try
                Stmt:fetch()
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError(resourceErrorMsg)
        end try.

%=====================================================================================================
% resource_UpdateData
%=====================================================================================================
constants
    sql_UpdateResourceDataThumbnail = "UPDATE wwResource SET Name=?, MimeType=?, dateUpdated=?, Data=?, Thumbnail=? WHERE guid=?".
    sql_UpdateResourceDataThumbnailSystemVersioned =
        "UPDATE wwResource SET Name=?, MimeType=?, dateUpdated=?, Data=?, Thumbnail=?, SysUser=? WHERE guid=?".
    sql_UpdateResourceData = "UPDATE wwResource SET Name=?, MimeType=?, dateUpdated=?, Data=? WHERE guid=?".
    sql_UpdateResourceDataSystemVersioned = "UPDATE wwResource SET Name=?, MimeType=?, dateUpdated=?, Data=?,SysUser=? WHERE guid=?".

clauses
    % Use GUID as ResID always
    updateData(ODBCConnection, Name, ResId, CurrentUser, MimeType, Data) :-
        DirId = checkResourceExists(ODBCConnection, ResId),
        dirPermissions::checkFolderSaveNewPermission(ODBCConnection, DirId, CurrentUser),
        try
            TimeStamp = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            if resourceStreamSupport::isImage(MimeType) then
                Thumbnail = resourceStreamSupport::makeThumbnail(Data, MimeType),
                if dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                    ODBCConnection:execCommand(sql_UpdateResourceDataThumbnailSystemVersioned,
                        [string(Name), string(MimeType), gmtTimeValue(TimeStamp), binary(Data), binary(Thumbnail), integer(CurrentUser), string(ResId)
                        ])
                else
                    ODBCConnection:execCommand(sql_UpdateResourceDataThumbnail,
                        [string(Name), string(MimeType), gmtTimeValue(TimeStamp), binary(Data), binary(Thumbnail), string(ResId)])
                end if
            elseif dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                ODBCConnection:execCommand(sql_UpdateResourceDataSystemVersioned,
                    [string(Name), string(MimeType), gmtTimeValue(TimeStamp), binary(Data), integer(CurrentUser), string(ResId)])
            else
                ODBCConnection:execCommand(sql_UpdateResourceData,
                    [string(Name), string(MimeType), gmtTimeValue(TimeStamp), binary(Data), string(ResId)])
            end if,
            handleCreateAndUpdate(ODBCConnection)
        catch _TraceId do
            serviceException::userError("Could not put resource data")
        end try.

%=====================================================================================================
% resource_Create
%=====================================================================================================
constants
    sql_CreateResource = "INSERT INTO wwResource(guid, dirId, Name, dateUpdated) VALUES (?,?,?,?)".
    sql_CreateResourceSystemVersioned = "INSERT INTO wwResource(guid, dirId, Name, dateUpdated, SysUser) VALUES (?,?,?,?,?)".

clauses
    create(ODBCConnection, DirId, Name, CurrentUser) = Resource :-
        dirManager::checkExist(ODBCConnection, DirId),
        dirPermissions::checkFolderSaveNewPermission(ODBCConnection, DirId, CurrentUser),
        try
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            GUID = guid::fromNativeGuid(guid::create()),
            if dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                ODBCConnection:execCommand(sql_CreateResourceSystemVersioned,
                    [string(GUID), integer(DirId), string(Name), gmtTimeValue(Now), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_CreateResource, [string(GUID), integer(DirId), string(Name), gmtTimeValue(Now)])
            end if,
            handleCreateAndUpdate(ODBCConnection),
            Resource = resource(GUID, DirId, Name, "", Now, 0)
        catch _ do
            serviceException::userError("Could not create resource")
        end try.

clauses
    createFromImported(ODBCConnection, ResId, DirId, Name, CurrentUser) :-
        dirManager::checkExist(ODBCConnection, DirId),
        dirPermissions::checkFolderSaveNewPermission(ODBCConnection, DirId, CurrentUser),
        try
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            if dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                ODBCConnection:execCommand(sql_CreateResourceSystemVersioned,
                    [string(ResId), integer(DirId), string(Name), gmtTimeValue(Now), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_CreateResource, [string(ResId), integer(DirId), string(Name), gmtTimeValue(Now)])
            end if,
            handleCreateAndUpdate(ODBCConnection)
        catch _ do
            serviceException::userError("Could not create resource")
        end try.

%=====================================================================================================
% resource_Delete
%=====================================================================================================
constants
    sql_DeleteResource = "DELETE FROM wwResource WHERE guid=?".

clauses
    delete(ODBCConnection, ResId, UserId) :-
        DirId = checkResourceExists(ODBCConnection, ResId),
        dirPermissions::checkFolderManagePermission(ODBCConnection, DirId, UserId),
        try
            ODBCConnection:execCommand(sql_DeleteResource, [string(ResId)]),
            handleCreateAndUpdate(ODBCConnection)
        catch _ do
            serviceException::userError("Could not delete resource")
        end try.

%=====================================================================================================
% dirContentDeleteAction
%=====================================================================================================
class predicates
    dirContentDeleteAction : (odbcConnection, integer* DirList, integer User).
clauses
    dirContentDeleteAction(ODBCConnection, DirList, User) :-
        appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditResources),
        foreach DirToDelete in DirList do
            ResList = getDirContent(ODBCConnection, DirToDelete, User),
            ResIDList = [ ResID || tuple(ResID, _, _, _, _, _) in ResList ],
            foreach ResID in ResIDList do
                delete(ODBCConnection, ResId, User)
            end foreach
        end foreach.

%=====================================================================================================
% resource_Move
%=====================================================================================================
constants
    sql_MoveResource = "UPDATE wwResource SET dirId=? WHERE guid=?".
    sql_MoveResourceSystemVersioned = "UPDATE wwResource SET dirId=?, SysUser=? WHERE guid=?".

clauses
    move(ODBCConnection, ResId, NewDir, UserId) :-
        dirManager::checkExist(ODBCConnection, NewDir),
        OldDir = checkResourceExists(ODBCConnection, ResId),
        dirPermissions::checkFolderManagePermission(ODBCConnection, OldDir, UserId),
        dirPermissions::checkFolderManagePermission(ODBCConnection, NewDir, UserId),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                ODBCConnection:execCommand(sql_MoveResourceSystemVersioned, [integer(NewDir), integer(UserId), string(ResId)])
            else
                ODBCConnection:execCommand(sql_MoveResource, [integer(NewDir), string(ResId)])
            end if,
            handleCreateAndUpdate(ODBCConnection)
        catch _ do
            serviceException::userError("Could not move resource")
        end try.

%=====================================================================================================
% resource_Copy
%=====================================================================================================
clauses
    copy(ODBCConnection, ResId, NewDir, UserId) :-
        resource(_, _OldDirID, Name, _, _, _) = get(ODBCConnection, ResID, UserId),
        resource(NewResID, _, _, _, _, _) = create(ODBCConnection, NewDir, Name, UserId),
        tuple(MimeType, Data) = getData(ODBCConnection, ResId, UserId),
        updateData(ODBCConnection, Name, NewResID, UserId, MimeType, Data).

%=====================================================================================================
% resource_Rename
%=====================================================================================================
constants
    sql_RenameResource = "UPDATE wwResource SET Name=? WHERE guid=?".
    sql_RenameResourceSystemVersioned = "UPDATE wwResource SET Name=?, SysUser=? WHERE guid=?".

clauses
    rename(ODBCConnection, ResId, UserId, Name) :-
        DirId = checkResourceExists(ODBCConnection, ResId),
        dirPermissions::checkFolderManagePermission(ODBCConnection, DirId, UserId),
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwResource") then
                ODBCConnection:execCommand(sql_RenameResourceSystemVersioned, [string(Name), integer(UserId), string(ResId)])
            else
                ODBCConnection:execCommand(sql_RenameResource, [string(Name), string(ResId)])
            end if,
            handleCreateAndUpdate(ODBCConnection)
        catch _ do
            serviceException::userError("Could not rename resource")
        end try.

%=====================================================================================================
% export
%=====================================================================================================
clauses
    export(ODBCConnection, User, HomeDir, DirExportList, ExportResIDList, Accum) :-
        AllDirsToExport =
            [ X ||
                ExportDir in DirExportList,
                X = dirManager::getVisibleSubDir_nd(ODBCConnection, ExportDir, User)
            ],
        foreach tuple(ResID, tuple(Dir, Name)) in getResTableCache(ODBCConnection) do
            if ResID in ExportResIDList or Dir in AllDirsToExport then
                DirPath = dirManager::getPathDownFrom(ODBCConnection, HomeDir, Dir),
                ResObject = jsonObject::new(),
                tuple(MimeType, _Data) = getData(ODBCConnection, ResId, User),
                ResObject:set_string("MimeType", MimeType),
                ResObject:set_string("resid", ResID),
                ResObject:set_string("GUID", guid::fromNativeGuid(guid::create())),
                ExportAsSting = json::asString(o(ResObject)),
                if not(Accum:contains(tuple(ResID, Name, DirPath, ExportAsSting, ""))) then
                    Accum:insert(tuple(ResID, Name, DirPath, ExportAsSting, ""))
                end if
            end if
        end foreach.

%=====================================================================================================
% import Resources
%=====================================================================================================
clauses
    import(ODBCConnection, Resources, UserID, ImportDir, DropPath, tuple(ImportFromCommandLine, PathName), Override) = Messages :-
        Messages = setM_redBlack::new(),
        foreach Res in Resources do
            JSONObject = jsonObject::fromString(Res),
            Name = JSONObject:get_string("name"),
            ResAsString = JSONObject:get_string("data"),
            ResObject = jsonObject::fromString(ResAsString),
            log::writef(log::debug, "Import Resource %", Name),
            common::checkNameLength(Name),
            dirManager::checkExist(ODBCConnection, ImportDir),
            dirPermissions::checkFolderSaveNewPermission(ODBCConnection, ImportDir, UserID),
            DirPath = if JSONDirPath = JSONObject:tryGet_array("dirpath") then [ Dir || s(Dir) in JSONDirPath ] else [] end if,
            Dir = if DropPath = true then ImportDir else dirManager::createPath(ODBCConnection, UserID, ImportDir, DirPath) end if,
            SPath = if DropPath = true then "" else string::concatWithDelimiter(DirPath, "\\") end if,
            MimeType = ResObject:get_string("MimeType"),
            GUID = ResObject:get_string("GUID"),
            DataFromResObject = ResObject:get_string_default("Resource", ""),
            try
                % TODO: import from .ZIP
                if FullFileName = getFullFileName(GUID, ImportFromCommandLine, PathName) then
                    Data = file::readBinary(FullFileName),
                    if false = ImportFromCommandLine then
                        file::delete(FullFileName)
                    end if
                elseif DataFromResObject <> "" then
                    Data = cryptography::base64_decode(DataFromResObject)
                else
                    Messages:insert(tuple(true, string::format("File '%s' not found or Resource content is not defined", GUID))),
                    Data = binary::mkBinary("")
                end if,
                % If data retrieved
                if binary::fromBinary(Data) <> "" then
                    try
                        % Backward compatibility with old Resource with numeric Ids
                        ResIdToImport = toString(ResObject:get_integer("resid"))
                    catch _ do
                        ResIdToImport = ResObject:get_string("resid")
                    end try,
                    if checkIfResourceExists(ODBCConnection, ResIdToImport) then
                        if true = Override then
                            updateData(ODBCConnection, Name, ResIdToImport, UserID, MimeType, Data),
                            Messages:insert(tuple(false, string::format("Resource '%s'(%s) ID:%s updated", Name, SPath, ResIdToImport)))
                        else
                            Messages:insert(tuple(true, string::format("Resource '%s'(%s) ID:%s already exists", Name, SPath, ResIdToImport)))
                        end if
                    else
                        createFromImported(ODBCConnection, ResIdToImport, Dir, Name, UserID),
                        updateData(ODBCConnection, Name, ResIdToImport, UserID, MimeType, Data),
                        Messages:insert(tuple(false, string::format("New Resource '%s'(%s) ID:% is created", Name, SPath, GUID)))
                    end if
                end if
            catch TraceId do
                if not(_D = exception::tryGetDescriptor(TraceId, fileSystem_api::cannotCreate)) then
                    ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) otherwise "",
                    Messages:insert(tuple(true, string::format("Error in Resource import '%s'(%s) %s", Name, SPath, ErrorMessage)))
                end if
            end try
        end foreach,
        clearFiles().

clauses
    importFromZIP(Z, FileMap, ODBCConnection, Resources, UserID, ImportDir, DropPath, tuple(_ImportFromCommandLine, _PathName), Override) = Messages :-
        Messages = setM_redBlack::new(),
        foreach Res in Resources do
            JSONObject = jsonObject::fromString(Res),
            Name = JSONObject:get_string("name"),
            ResAsString = JSONObject:get_string("data"),
            ResObject = jsonObject::fromString(ResAsString),
            log::writef(log::debug, "Import Resource %", Name),
            common::checkNameLength(Name),
            dirManager::checkExist(ODBCConnection, ImportDir),
            dirPermissions::checkFolderSaveNewPermission(ODBCConnection, ImportDir, UserID),
            DirPath = if JSONDirPath = JSONObject:tryGet_array("dirpath") then [ Dir || s(Dir) in JSONDirPath ] else [] end if,
            Dir = if DropPath = true then ImportDir else dirManager::createPath(ODBCConnection, UserID, ImportDir, DirPath) end if,
            SPath = if DropPath = true then "" else string::concatWithDelimiter(DirPath, "\\") end if,
            MimeType = ResObject:get_string("MimeType"),
            GUID = ResObject:get_string("GUID"),
            try
                if tuple(Idx, Size) = FileMap:tryGet(GUID) then
                    if Size > importExport::maxEntrySize then
                        Messages:insert(tuple(true, string::format("File '%s' size exceeds 50MB", GUID))),
                        Data = binary::mkBinary(""),
                        DataRetrieved = false
                    else
                        OutBuffer = memory::allocAtomicHeap(convert(byteCount, Size)),
                        ZFile = zip_api::zip_fopen_index(Z, Idx),
                        _ = zip_api::zip_fread(ZFile, OutBuffer, Size),
                        zip_api::zip_fclose(ZFile),
                        Data = binary::mkBinary(OutBuffer, convert(byteCount, Size)),
                        DataRetrieved = true
                    end if
                else
                    Messages:insert(tuple(true, string::format("File '%s' not found or Resource content is not defined", GUID))),
                    Data = binary::mkBinary(""),
                    DataRetrieved = false
                end if,
                % If data retrieved
                if DataRetrieved = true then
                    try
                        % Backward compatibility with old Resource with numeric Ids
                        ResIdToImport = toString(ResObject:get_integer("resid"))
                    catch _ do
                        ResIdToImport = ResObject:get_string("resid")
                    end try,
                    if checkIfResourceExists(ODBCConnection, ResIdToImport) then
                        if true = Override then
                            updateData(ODBCConnection, Name, ResIdToImport, UserID, MimeType, Data),
                            Messages:insert(tuple(false, string::format("Resource '%s'(%s) ID:%s updated", Name, SPath, ResIdToImport)))
                        else
                            Messages:insert(tuple(true, string::format("Resource '%s'(%s) ID:%s already exists", Name, SPath, ResIdToImport)))
                        end if
                    else
                        createFromImported(ODBCConnection, ResIdToImport, Dir, Name, UserID),
                        updateData(ODBCConnection, Name, ResIdToImport, UserID, MimeType, Data),
                        Messages:insert(tuple(false, string::format("New Resource '%s'(%s) ID:% is created", Name, SPath, GUID)))
                    end if
                end if
            catch TraceId do
                if not(_D = exception::tryGetDescriptor(TraceId, fileSystem_api::cannotCreate)) then
                    ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) otherwise "",
                    Messages:insert(tuple(true, string::format("Error in Resource import '%s'(%s) %s", Name, SPath, ErrorMessage)))
                end if
            end try
        end foreach,
        clearFiles().

class predicates
    getFullFileName : (string FileName, boolean ImportFromCommandLine, string PathName) -> string FullFileName determ.
clauses
    getFullFileName(FileName, false, _PathName) = string::concat(file_path, FileName) :-
        !.
    getFullFileName(FileName, _, PathName) = FullFileName :-
        if filename::isAbsolutePath(PathName) then
            Path = PathName
        else
            mainExe::getFileName(ExePath, _Name),
            P = string::concat(ExePath, PathName),
            Path = filename::normalize(P)
        end if,
        FL =
            [ F ||
                F = directory::getFilesInDirectory_nd(Path),
                _ = string::search(F, FileName, string::caseInsensitive)
            ],
        FL = [FullFileName],
        !.

clauses
    tryGetResID(ODBCConnection, Name, Dir) = ResID :-
        ResTableCache = getResTableCache(ODBCConnection),
        tuple(ResID, tuple(Dir, Name)) in ResTableCache,
        !.

end implement resourceManager
