% Copyright PDC

namespace wwPlatform

implement importExport
    open core, dbutils, json, appPermissions, pfc\log, dbManagement, attrQueryService, zip_api, zip_native, http, httpServerApi

constants
    version = 1.

%=====================================================================================================
% On Import failure Listeners handling
%=====================================================================================================
class facts
    dataImportFailureListner_db : (dataImportListner).

clauses
    addDataImportListner(P) :-
        assert(dataImportFailureListner_db(P)).

class predicates
    notifyImportListners : (odbcConnection ODBCConnection).
clauses
    notifyImportListners(ODBCConnection) :-
        foreach dataImportFailureListner_db(P) do
            P(ODBCConnection)
        end foreach.

%=====================================================================================================
% Collect results
%=====================================================================================================
class predicates
    collectResults : (varM{string*} Results, varM{string*} Errors, string Title, set{tuple{boolean IsError, string Message}}).
clauses
    collectResults(Results, Errors, Title, MsgSet) :-
        if not(MsgSet:isEmpty()) then
            ResultList = [ string::concat("  ", Msg) || tuple(false, Msg) in MsgSet ],
            if [] >< ResultList then
                Results:value := list::append(ResultList, [Title], Results:value)
            end if,
            ErrorList = [ string::concat("  ", Msg) || tuple(true, Msg) in MsgSet ],
            if [] >< ErrorList then
                Errors:value := list::append(ErrorList, [Title], Errors:value)
            end if
        end if.

%=====================================================================================================
% Convert to json string
%=====================================================================================================
class predicates
    getNormalizedList : (jsonValue* Values) -> string* NormalizedSList.
clauses
    getNormalizedList(JSONValuesList) = SList :-
        JSONList =
            [ o(X) ||
                o(Obj) in JSONValuesList,
                X = jsonObject::new(),
                X:set_string("name", Obj:get_string("name")),
                X:set_string("data", Obj:get_object("data"):asString()),
                if GUID = Obj:tryGet_string("guid") then
                    X:set_string("guid", GUID)
                end if,
                if DirPath = Obj:tryGet_array("dirpath") then
                    X:set_array("dirpath", DirPath)
                end if
            ],
        SList = list::map(JSONList, asString).

%=====================================================================================================
% Collect objects to import
%=====================================================================================================
class predicates
    collectObjectsToImport : (jsonValue* ObjArray, jsonObject WhatToImport, string ObjType, string KeyName) -> jsonValue* ObjArrayToImport.
clauses
    collectObjectsToImport(ObjArray, WhatToImport, ObjType, KeyName) = ObjArrayToImport :-
        if O = WhatToImport:tryGet_object(ObjType) and NamesToExport = O:tryGet_array("keyList") then
            NameList = [ X || s(X) in NamesToExport ],
            ObjSet = setM_redBlack::new(),
            foreach o(Obj) in ObjArray do
                if ObjName = Obj:tryGet_string(KeyName) then
                    if ObjName in NameList then
                        ObjSet:insert(o(Obj))
                    end if
                end if
            end foreach,
            ObjArrayToImport = ObjSet:asList
        else
            ObjArrayToImport = []
        end if.

%=====================================================================================================
% Collect WS, WT or Res to import
%=====================================================================================================
class predicates
    collectObjectsToImport : (jsonValue* ObjArray, jsonObject WhatToImport, string ObjType) -> jsonValue* ObjArrayToImport.
clauses
    collectObjectsToImport(ObjArray, WhatToImport, ObjType) = ObjArrayToImport :-
        if O = WhatToImport:tryGet_object(ObjType) and KeyList = O:tryGet_array("keyList") then
            NameList =
                [ tuple(Name, SDir) ||
                    o(Elem) in KeyList,
                    Name = Elem:tryGet_string("name"),
                    DirPath = Elem:tryGet_array("dirpath"),
                    DirPathList = [ Dir || s(Dir) in DirPath ],
                    SDir = string::concatWithDelimiter(DirPathList, "\\")
                ],
            ObjSet = setM_redBlack::new(),
            foreach o(Obj) in ObjArray do
                if ObjName = Obj:tryGet_string("name") and DirPath = Obj:tryGet_array("dirpath") then
                    DirPathList = [ Dir || s(Dir) in DirPath ],
                    SDir = string::concatWithDelimiter(DirPathList, "\\"),
                    if tuple(ObjName, SDir) in NameList then
                        ObjSet:insert(o(Obj))
                    end if
                end if
            end foreach,
            ObjArrayToImport = ObjSet:asList
        else
            ObjArrayToImport = []
        end if.

%=====================================================================================================
% Collect Users and Groups to import
%=====================================================================================================
class predicates
    collectUserGroupsToImport : (jsonValue* ObjArray, jsonObject WhatToImport) -> jsonValue* ObjArrayToImport.
clauses
    collectUserGroupsToImport(ObjArray, WhatToImport) = ObjArrayToImport :-
        if Groups = WhatToImport:tryGet_object(section_groupSettings) then
            GroupNames = [ Key || Key = Groups:getKey_nd() ],
            ObjSet = setM_redBlack::new(),
            foreach o(Obj) in ObjArray do
                if GroupName = Obj:tryGet_string("name") then
                    if GroupName in GroupNames and UserKeys = Groups:tryGet_array(GroupName) then
                        UserList =
                            list::filter(Obj:get_array("users"),
                                { (o(Elem)) :-
                                    Login = Elem:tryGet_string("login"),
                                    s(Login) in UserKeys
                                }),
                        GroupObj = jsonObject::new(),
                        GroupObj:set_string("name", GroupName),
                        GroupObj:set_string("description", Obj:get_string("description")),
                        GroupObj:set_string("owner", Obj:get_string("owner")),
                        GroupObj:set_array("users", UserList),
                        ObjSet:insert(o(GroupObj))
                    end if
                end if
            end foreach,
            ObjArrayToImport = ObjSet:asList
        else
            ObjArrayToImport = []
        end if.

%=====================================================================================================
% Import from file
%=====================================================================================================
class predicates
    importFromFileInner : (odbcConnection ODBCConnection, integer User, jsonObject ImportContent,
        tuple{integer WSImportDir, integer WTImportDir, integer ResImportDir}, tuple{boolean WSDropPath, boolean WTDropPath, boolean ResDropPath},
        boolean Override, boolean ImportAll, string PathName, jsonObject WhatToImport, varM{string*} Results, varM{string*} Errors,
        setM{integer} DataSourceIDs, boolean UseImportWSGUID).
clauses
    % Backward compatible: import from JSON file
    importFromFileInner(ODBCConnection, User, ImportContent, tuple(WSImportDir, WTImportDir, ResImportDir),
            tuple(WSDropPath, WTDropPath, ResDropPath), Override, ImportAll, PathName, WhatToImport, Results, Errors, DataSourceIDs, UseImportWSGUID) :-
        not(_ = ImportContent:tryGet_boolean("zipFile")),
        !,
        % Order of importing matters!
        importEntityModels(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, DataSourceIDs, Results, Errors, false),
        importGroups(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, false),
        importDirPermissions(ODBCConnection, ImportContent, User, Override, Results, Errors),
        importThemes(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, false),
        importSQLTestCases(ODBCConnection, ImportContent, ImportAll, WhatToImport, Override, Results, Errors, false),
        importWidgetTemplates(ODBCConnection, ImportContent, WTImportDir, WTDropPath, ImportAll, WhatToImport, User, Override, Results, Errors, false),
        importWorkspaces(ODBCConnection, ImportContent, WSImportDir, WSDropPath, ImportAll, WhatToImport, User, Override, UseImportWSGUID, Results,
            Errors, false),
        importDataPermissions(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, false),
        importAppPermissions(ODBCConnection, ImportContent, User, Results, Errors),
        importAppSettings(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Results, Errors, false),
        if a(Resources) = ImportContent:tryGet(section_resources) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditResources),
            ResToImport = if true = ImportAll then Resources else collectObjectsToImport(Resources, WhatToImport, section_resources) end if,
            if ResToImport >< [] then
                ResNormalized = getNormalizedList(ResToImport),
                ResImportResults =
                    resourceManager::import(ODBCConnection, ResNormalized, User, ResImportDir, ResDropPath, tuple(ImportAll, PathName), Override),
                collectResults(Results, Errors, "Import Resources:", ResImportResults)
            end if
        end if,
        if [] >< Errors:value then
            ErrorMsg = string::concatWithDelimiter(list::reverse(Errors:value), "\n"),
            exception::raise_DefiniteUser(ErrorMsg)
        end if.

    % Import from .ZIP file
    importFromFileInner(ODBCConnection, User, _ImportContent, tuple(WSImportDir, WTImportDir, ResImportDir),
            tuple(WSDropPath, WTDropPath, ResDropPath), Override, ImportAll, PathName, WhatToImport, Results, Errors, DataSourceIDs, UseImportWSGUID) :-
        Z = zip_native::zip_open(string8::toUtf8(PathName), 0, _Error),
        if not(memory::isNull(Z)) then
            try
                Count = zip_get_num_entries(Z),
                if Count > maxEntries then
                    exception::raise_DefiniteUser("Archive has too many entries (>5000)")
                end if,
                Total = varM::new(0),
                FileMap = mapM_redBlack::new(),
                foreach Idx = std::fromTo(0, Count - 1) do
                    _ZStruct = zip_stat_init(),
                    ZipStat = zip_stat_index(Z, Idx),
                    ZipStat = zip_stat_struct(_Valid, Name, _Index, Size, _CompressedSize, _, _Crc, _, _EncryptionMethod, _Flags),
                    if Size > importExport::maxEntrySize then
                        E = string::format("File '%s' size exceeds 50MB", Name),
                        exception::raise_DefiniteUser(E)
                    end if,
                    Total:value := Total:value + Size,
                    if Total:value > maxTotalUncompressed then
                        exception::raise_DefiniteUser("Archive expands beyond the allowed size (100MB)")
                    end if,
                    if Size <> 0 then
                        S = string8::fromUtf8(Name),
                        NormalizedName = if string::hasPrefix(S, folder_resources, Rest) then Rest else S end if,
                        FileMap:set(NormalizedName, tuple(Idx, Size))
                    end if
                end foreach,
                % Order of importing matters!
                EMObj = getContentObject(Z, section_entityModels, FileMap),
                importEntityModels(ODBCConnection, EMObj, true, WhatToImport, User, Override, DataSourceIDs, Results, Errors),
                GroupsObj = getContentObject(Z, section_groupSettings, FileMap),
                importGroups(ODBCConnection, GroupsObj, true, WhatToImport, User, Override, Results, Errors),
                DirPermissionsObj = getContentObject(Z, section_folderPermissions, FileMap),
                importDirPermissions(ODBCConnection, DirPermissionsObj, User, Override, Results, Errors),
                ThemesObj = getContentObject(Z, section_themes, FileMap),
                importThemes(ODBCConnection, ThemesObj, true, WhatToImport, User, Override, Results, Errors),
                SQLTestCasesObj = getContentObject(Z, section_SQLTests, FileMap),
                importSQLTestCases(ODBCConnection, SQLTestCasesObj, ImportAll, WhatToImport, Override, Results, Errors),
                WidgetTemplatesObj = getContentObject(Z, section_widgetTemplates, FileMap),
                importWidgetTemplates(ODBCConnection, WidgetTemplatesObj, WTImportDir, WTDropPath, true, WhatToImport, User, Override, Results,
                    Errors),
                WorkspacesObj = getContentObject(Z, section_workspaces, FileMap),
                importWorkspaces(ODBCConnection, WorkspacesObj, WSImportDir, WSDropPath, true, WhatToImport, User, Override, UseImportWSGUID,
                    Results, Errors),
                DataPermissionsObj = getContentObject(Z, section_dataPermissions, FileMap),
                importDataPermissions(ODBCConnection, DataPermissionsObj, true, WhatToImport, User, Override, Results, Errors),
                AppPermissionsObj = getContentObject(Z, section_appPermissions, FileMap),
                importAppPermissions(ODBCConnection, AppPermissionsObj, User, Results, Errors),
                AppSettingsObj = getContentObject(Z, section_appSettings, FileMap),
                importAppSettings(ODBCConnection, AppSettingsObj, true, WhatToImport, User, Results, Errors),
                ResourcesObj = getContentObject(Z, section_resources, FileMap),
                if a(Resources) = ResourcesObj:tryGet(section_resources) then
                    appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditResources),
                    ResToImport = Resources,
                    if ResToImport >< [] then
                        ResNormalized = getNormalizedList(ResToImport),
                        ResImportResults =
                            resourceManager::importFromZip(Z, FileMap, ODBCConnection, ResNormalized, User, ResImportDir, ResDropPath,
                                tuple(ImportAll, PathName), Override),
                        collectResults(Results, Errors, "Import Resources:", ResImportResults)
                    end if
                end if
            finally
                _ = zip_native::zip_close(Z)
            end try,
            if [] >< Errors:value then
                ErrorMsg = string::concatWithDelimiter(list::reverse(Errors:value), "\n"),
                exception::raise_DefiniteUser(ErrorMsg)
            end if
        else
            exception::raise_DefiniteUser("Invalid import file")
        end if.

% Get JSON object of compressed file by object name (which is file name)
class predicates
    getContentObject : (zip_t Z, string ObjName, mapM{string ObjName, tuple{unsigned64 Idx, unsigned64 Size}}) -> jsonObject O.
clauses
    getContentObject(Z, ObjName, FileMap) = O :-
        FileName = string::concat(ObjName, ".json"),
        if tuple(Idx, Size) = FileMap:tryGet(FileName) then
            if Size > maxEntrySize then
                exception::raise_DefiniteUser("ZIP file is too big (max is 50 Mbytes)")
            else
                OutBuffer = memory::allocAtomicHeap(convert(byteCount, Size)),
                ZFile = zip_fopen_index(Z, Idx),
                _ = zip_api::zip_fread(ZFile, OutBuffer, Size),
                S = string8::fromUtf8(string8::copyFromBuffer(OutBuffer, convert(byteCount, Size))),
                O = jsonObject::fromString(S),
                zip_fclose(ZFile)
            end if
        else
            O = jsonObject::new()
        end if.

%=====================================================================================================
% Import components
%=====================================================================================================
class predicates
    importEntityModels : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, integer User,
        boolean Override, setM{integer} DataSourceIDs, varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importEntityModels(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, DataSourceIDs, Results, Errors, IsZipFile) :-
        if a(ImportedEntityModel) = ImportContent:tryGet(section_entityModels) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditEntityModel),
            EntityModelsToImport =
                if true = ImportAll or IsZipFile = true then
                    ImportedEntityModel
                else
                    collectObjectsToImport(ImportedEntityModel, WhatToImport, section_entityModels, "Name")
                end if,
            if EntityModelsToImport >< [] then
                EntityModelsImportResults = dataSources::importEntityModels(OdbcConnection, a(EntityModelsToImport), User, Override, DataSourceIDs),
                collectResults(Results, Errors, "Import Entity Models:", EntityModelsImportResults)
            end if
        end if.

class predicates
    importGroups : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, integer User,
        boolean Override, varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importGroups(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, IsZipFile) :-
        if a(Groups) = ImportContent:tryGet(section_groupSettings) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditUsersAndGroups),
            GroupsToImport = if true = ImportAll or IsZipFile = true then Groups else collectUserGroupsToImport(Groups, WhatToImport) end if,
            if GroupsToImport >< [] then
                log::write(log::debug, GroupsToImport),
                UserStore = userStoreSQL::new(ODBCConnection, ""),
                UserGroupsResult = UserStore:import(ODBCConnection, GroupsToImport, Override, User),
                collectResults(Results, Errors, "Import Users and Groups:", UserGroupsResult)
            end if
        end if.

class predicates
    importDirPermissions : (odbcConnection ODBCConnection, jsonObject ImportContent, integer User, boolean Override, varM{string*} Results,
        varM{string*} Errors).
clauses
    importDirPermissions(ODBCConnection, ImportContent, User, Override, Results, Errors) :-
        if a(DirPermissions) = ImportContent:tryGet(section_folderPermissions) then
            if DirPermissions >< [] then
                DirPermImpResults = dirManager::import(ODBCConnection, DirPermissions, User, Override),
                collectResults(Results, Errors, "Import directory permissions:", DirPermImpResults)
            end if
        end if.

class predicates
    importThemes : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, integer User,
        boolean Override, varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importThemes(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, IsZipFile) :-
        if a(Themes) = ImportContent:tryGet(section_themes) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditThemes),
            ThemesToImport =
                if true = ImportAll or IsZipFile = true then Themes else collectObjectsToImport(Themes, WhatToImport, section_themes, "name") end if,
            if ThemesToImport >< [] then
                ThemesNormalized = getNormalizedList(ThemesToImport),
                ThemeImpResults = themeManager::import(ODBCConnection, User, ThemesNormalized, Override),
                collectResults(Results, Errors, "Import themes:", ThemeImpResults)
            end if
        end if.

class predicates
    importSQLTestCases : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, boolean Override,
        varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importSQLTestCases(ODBCConnection, ImportContent, ImportAll, WhatToImport, Override, Results, Errors, IsZipFile) :-
        if a(TestCases) = ImportContent:tryGet(section_SQLTests) then
            TestCasesToImport =
                if true = ImportAll or IsZipFile = true then
                    TestCases
                else
                    collectObjectsToImport(TestCases, WhatToImport, section_SQLTests, "EntityModelName")
                end if,
            if TestCasesToImport >< [] then
                TestCasesImportResults = compareResults::sqlTestImportTestCases(OdbcConnection, a(TestCasesToImport), Override),
                collectResults(Results, Errors, "Import SQL Test Cases:", TestCasesImportResults)
            end if
        end if.

class predicates
    importWidgetTemplates : (odbcConnection ODBCConnection, jsonObject ImportContent, integer WTImportDir, boolean WTDropPath, boolean ImportAll,
        jsonObject WhatToImport, integer User, boolean Override, varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importWidgetTemplates(ODBCConnection, ImportContent, WTImportDir, WTDropPath, ImportAll, WhatToImport, User, Override, Results, Errors, IsZipFile) :-
        if a(Templates) = ImportContent:tryGet(section_widgetTemplates) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditWorkspaces),
            WTToImport =
                if true = ImportAll or IsZipFile = true then
                    Templates
                else
                    collectObjectsToImport(Templates, WhatToImport, section_widgetTemplates)
                end if,
            if WTToImport >< [] then
                WTNormalized = getNormalizedList(WTToImport),
                WTImportResults = wtManager::import(ODBCConnection, WTNormalized, User, WTImportDir, WTDropPath, Override),
                collectResults(Results, Errors, "Import Widget Templates:", WTImportResults)
            end if
        end if.

class predicates
    importWorkspaces : (odbcConnection ODBCConnection, jsonObject ImportContent, integer WSImportDir, boolean WSDropPath, boolean ImportAll,
        jsonObject WhatToImport, integer User, boolean Override, boolean UseImportWSGUID, varM{string*} Results, varM{string*} Errors,
        boolean IsZipFile = true).
clauses
    importWorkspaces(ODBCConnection, ImportContent, WSImportDir, WSDropPath, ImportAll, WhatToImport, User, Override, UseImportWSGUID, Results,
            Errors, IsZipFile) :-
        if a(Workspaces) = ImportContent:tryGet(section_workspaces) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditWorkspaces),
            WSToImport =
                if true = ImportAll or IsZipFile = true then
                    Workspaces
                else
                    collectObjectsToImport(Workspaces, WhatToImport, section_workspaces)
                end if,
            if WSToImport >< [] then
                WSNormalized = getNormalizedList(WSToImport),
                WSImportResults = wSManager::import(ODBCConnection, WSNormalized, User, WSImportDir, WSDropPath, Override, UseImportWSGUID),
                collectResults(Results, Errors, "Import Workspaces:", WSImportResults)
            end if
        end if.

class predicates
    importDataPermissions : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, integer User,
        boolean Override, varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importDataPermissions(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Override, Results, Errors, IsZipFile) :-
        if a(ImportedDataPermissions) = ImportContent:tryGet(section_dataPermissions) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditDataPermissions),
            DataPermissionsToImport =
                if true = ImportAll or IsZipFile = true then
                    ImportedDataPermissions
                else
                    collectObjectsToImport(ImportedDataPermissions, WhatToImport, section_dataPermissions, "Name")
                end if,
            if DataPermissionsToImport >< [] then
                DataPermissionsImportResults = dataPermissions::importDataPermissions(OdbcConnection, a(DataPermissionsToImport), User, Override),
                collectResults(Results, Errors, "Import Data Permissions:", DataPermissionsImportResults)
            end if
        end if.

class predicates
    importAppPermissions : (odbcConnection ODBCConnection, jsonObject ImportContent, integer User, varM{string*} Results, varM{string*} Errors).
clauses
    importAppPermissions(ODBCConnection, ImportContent, User, Results, Errors) :-
        if a(ImportedAppPermissions) = ImportContent:tryGet(section_appPermissions) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditGlobalPermission),
            AppPermissionsImportResults = appPermissions::import(OdbcConnection, a(ImportedAppPermissions)),
            collectResults(Results, Errors, "Import App Permissions:", AppPermissionsImportResults)
        end if.

class predicates
    importAppSettings : (odbcConnection ODBCConnection, jsonObject ImportContent, boolean ImportAll, jsonObject WhatToImport, integer User,
        varM{string*} Results, varM{string*} Errors, boolean IsZipFile = true).
clauses
    importAppSettings(ODBCConnection, ImportContent, ImportAll, WhatToImport, User, Results, Errors, IsZipFile) :-
        if o(AppSettingsObject) = ImportContent:tryGet(section_appSettings) then
            appPermissions::checkPermission(ODBCConnection, User, appPermissions::permission_EditAppSettings),
            AppSettingsMap = AppSettingsObject:get_object("keyValueMap"),
            AppEnvVarNameMap = if M = AppSettingsObject:tryGet_object("keyEnvVarNameMap") then M else jsonObject::new() end if,
            Ver = AppSettingsObject:get_integer_default("version", 1),
            KeyNameList =
                if true = ImportAll or IsZipFile = true then
                    AppSettingsMap:keyList
                elseif O = WhatToImport:tryGet_object(section_appSettings) and KList = O:tryGet_array("keyList") then
                    [ K || s(K) in KList ]
                else
                    []
                end if,
            AppSettingsPairs =
                [ tuple(Key, Value, EnvVarValue) ||
                    Key in AppSettingsMap:keyList,
                    Key in KeyNameList,
                    JSONValue = AppSettingsMap:get(Key),
                    Value = if s(ValueStr) = JSONValue then ValueStr else json::asString(JSONValue) end if,
                    EnvVarValue =
                        if EVN = AppEnvVarNameMap:tryGet(Key) then
                            if s(EnvName) = EVN then
                                EnvName
                            else
                                json::asString(EVN)
                            end if
                        else
                            ""
                        end if
                ],
            if AppSettingsPairs >< [] then
                AppSettingsResults = appSettings::import(ODBCConnection, AppSettingsPairs, Ver, User),
                collectResults(Results, Errors, "Import Application settings:", AppSettingsResults)
            end if
        end if.

%=====================================================================================================
% Helpers
%=====================================================================================================
clauses
    getDataVersion(FileName) = DataVersion :-
        Z = zip_native::zip_open(string8::toUtf8(FileName), 0, _Error),
        if not(memory::isNull(Z)) then
            Count = zip_get_num_entries(Z),
            FileMap = mapM_redBlack::new(),
            foreach Idx = std::fromTo(0, Count - 1) do
                _ZStruct = zip_stat_init(),
                ZipStat = zip_stat_index(Z, Idx),
                ZipStat = zip_stat_struct(_Valid, Name, _Index, Size, _CompressedSize, _, _Crc, _, _EncryptionMethod, _Flags),
                if Size <> 0 then
                    FName = string8::fromUtf8(Name),
                    FileMap:set(FName, tuple(Idx, Size))
                end if
            end foreach,
            VersionObj = getContentObject(Z, section_versionInfo, FileMap),
            DataVersion = VersionObj:get_integer_default("versionAQL", jsonWithAQL::currentDataVersion),
            _ = zip_native::zip_close(Z)
        else
            DataVersion = jsonWithAQL::currentDataVersion
        end if.

%=====================================================================================================
% Import from file
%=====================================================================================================
clauses
    importFromFile(ODBCConnection, User, ImportContent, tuple(WSImportDir, WTImportDir, ResImportDir), tuple(WSDropPath, WTDropPath, ResDropPath),
            Override, DataVersion, ImportAll, PathName, WhatToImport, UseImportWSGUID) = tuple(Success:value, ResultsList) :-
        ServerType = dbmanagement::getServerType(ODBCConnection),
        Success = varM::new(true),
        Results = varM::new([]),
        Errors = varM::new([]),
        DataSourceIDs = setM_redBlack{integer}::new(),
        try
            if ServerType = dbmanagement::ms_sql then
                transaction_Serializable(ODBCConnection,
                    { () :-
                        importFromFileInner(ODBCConnection, User, ImportContent, tuple(WSImportDir, WTImportDir, ResImportDir),
                            tuple(WSDropPath, WTDropPath, ResDropPath), Override, ImportAll, PathName, WhatToImport, Results, Errors, DataSourceIDs,
                            UseImportWSGUID)
                    })
            else
                transaction(ODBCConnection,
                    { () :-
                        importFromFileInner(ODBCConnection, User, ImportContent, tuple(WSImportDir, WTImportDir, ResImportDir),
                            tuple(WSDropPath, WTDropPath, ResDropPath), Override, ImportAll, PathName, WhatToImport, Results, Errors, DataSourceIDs,
                            UseImportWSGUID)
                    })
            end if,
            jsonWithAQL::checkDataMigrationAfterImport(ODBCConnection, DataVersion),
            try
                datasources::analyzeDataSources(ODBCConnection, DataSourceIDs:asList, User)
            catch _ do
                log::write(log::error, "Error: Analyze DB has failed.")
            end try
        catch TraceId do
            Success:value := false,
            notifyImportListners(ODBCConnection),
            if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) and false = ImportAll then
                log::writef(log::debug, ErrorMessage)
            end if
        finally
            ResultsList = list::append(list::reverse(Results:value), list::reverse(Errors:value))
        end try.

clauses
    getExportedContent(ODBCConnection, CurrentUser, ArgMap, ExportConfigName, CreateZip) = ResultStr :-
        ShortZipFileName =
            filename::setExtension(
                if ExportConfigName <> "" then
                    ExportConfigName
                else
                    guid::fromNativeGuid(guid::create())
                end if,
                "zip"),
        TempFolderPath =
            fileName::normalize(
                string::concatWithDelimiter(
                    [directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", "Temporary Compressed Files"], @"\")),
        if not(directory::existExactDirectory(TempFolderPath)) then
            directory::makeDirectoryPath(TempFolderPath)
        end if,
        ZipFileName = filename::setPath(ShortZipFileName, TempFolderPath),
        ZIP = zip::new(ZipFileName, zip_create + zip_truncate),
        SectionList = ArgMap:get_array("sectionList"),
        checkPermission(ODBCConnection, CurrentUser, permission_Export),
        foreach o(Section) in SectionList do
            if Themes = Section:tryGet_object(section_themes) then
                ThemeObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditThemes),
                ThemeArray = Themes:get_array("ids"),
                ThemesIDList =
                    [ N ||
                        X in ThemeArray,
                        N = jsonIdToInt(X)
                    ],
                ThemeList = themeManager::export(ODBCConnection, ThemesIDList),
                ThemeObjList =
                    [ o(O) ||
                        tuple(Name, Data) in ThemeList,
                        O = jsonObject::new(),
                        O:set_string("name", Name),
                        O:set_object("data", jsonObject::fromString(Data))
                    ],
                ThemeObject:set_array(section_themes, ThemeObjList),
                zipToFile(ZIP:native, section_themes, ThemeObject:asUtf8())
            elseif EntityModels = Section:tryGet_object(section_entityModels) then
                EMObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
                DSArray = EntityModels:get_array("dataSources"),
                DataSourceIDList =
                    [ N ||
                        X in DSArray,
                        N = jsonIdToInt(X)
                    ],
                JSONEntityModels = dataSources::exportEntityModels(ODBCConnection, DataSourceIDList),
                if a(Models) = JSONEntityModels then
                    EMObject:set_array(section_entityModels, Models),
                    zipToFile(ZIP:native, section_entityModels, EMObject:asUtf8())
                end if
            elseif EntityModels = Section:tryGet_object(section_SQLTests) then
                checkPermission(ODBCConnection, CurrentUser, permission_EditEntityModel),
                SQLTestObject = jsonObject::new(),
                DSArray = EntityModels:get_array("dataSources"),
                DataSourceIDList =
                    [ N ||
                        X in DSArray,
                        N = jsonIdToInt(X)
                    ],
                JSONSQLTestCases = compareResults::sqlTestExportTestCases(ODBCConnection, DataSourceIDList),
                if a(SQLTestCases) = JSONSQLTestCases then
                    SQLTestObject:set_array(section_SQLTests, SQLTestCases),
                    zipToFile(ZIP:native, section_SQLTests, SQLTestObject:asUtf8())
                end if
            elseif Workspaces = Section:tryGet_object(section_workspaces) then
                WSObjects = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
                collectObjects(ODBCConnection, CurrentUser, Workspaces, dirManager::dir_rootwsid, wSManager::export, section_workspaces, WSObjects),
                zipToFile(ZIP:native, section_workspaces, WSObjects:asUtf8())
            elseif Widgets = Section:tryGet_object(section_widgetTemplates) then
                WTObjects = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditWorkspaces),
                collectObjects(ODBCConnection, CurrentUser, Widgets, dirManager::dir_rootwtid, wtManager::export, section_widgetTemplates, WTObjects),
                zipToFile(ZIP:native, section_widgetTemplates, WTObjects:asUtf8())
            elseif Resources = Section:tryGet_object(section_resources) then
                ResourcesObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditResources),
                collectResources(ODBCConnection, CurrentUser, Resources, resourceManager::export, section_resources, ResourcesObject),
                _Index1 = zip_api::zip_dir_add(ZIP:native, folder_resources, zip_fl_enc_utf_8),
                zipToFile(ZIP:native, string::concat(folder_resources, section_resources), ResourcesObject:asUtf8()),
                ResourcesArray = ResourcesObject:get_array(section_resources),
                foreach o(O) in ResourcesArray do
                    if DataObj = O:tryGet_object("data") and ResId = DataObj:tryGet_string("resid") and GUID = DataObj:tryGet_string("GUID") then
                        tuple(_, Data) = resourceManager::getData(ODBCConnection, ResId, CurrentUser),
                        zipBinaryToFile(ZIP:native, string::concat(folder_resources, GUID), Data)
                    end if
                end foreach
            elseif DataPermissions = Section:tryGet_object(section_dataPermissions) then
                DataPermissionsObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditDataPermissions),
                DSArray = DataPermissions:get_array("dataSources"),
                DataSourceIDList =
                    [ N ||
                        X in DSArray,
                        N = jsonIdToInt(X)
                    ],
                JSONDataPermissions = dataPermissions::exportDataPermissions(ODBCConnection, DataSourceIDList),
                if a(Permissions) = JSONDataPermissions then
                    DataPermissionsObject:set_array(section_dataPermissions, Permissions),
                    zipToFile(ZIP:native, section_dataPermissions, DataPermissionsObject:asUtf8())
                end if
            elseif AppSettings = Section:tryGet_object(section_appSettings) then
                AppSettingsObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditAppSettings),
                KeyJSONList = AppSettings:get_array("keyList"),
                KeyList = [ S || s(S) in KeyJSONList ],
                Settings = appSettings::getKeyValues(KeyList),
                KeyValueMapObject = jsonObject::new(),
                KeyEnvVarNameMapObject = jsonObject::new(),
                foreach tuple(Key, Data, EnvVarName) in Settings do
                    if Key = "theme/default" then
                        appSettings::convertThemesForExport(ODBCConnection, Key, Data, KeyValueMapObject)
                    elseif Key in ["workspace/default", "workspace/documentation", "workspace/myprofile"] then
                        appSettings::convertWSForExport(ODBCConnection, Key, Data, KeyValueMapObject)
                    elseif Key = "workspace/mobile_single" then
                        appSettings::convertWSMobileForExport(ODBCConnection, Key, Data, KeyValueMapObject)
                    elseif Key = "custommenu/default" then
                        appSettings::convertCustomMenuForExport(ODBCConnection, Key, Data, KeyValueMapObject)
                    else
                        try
                            O = jsonObject::fromString(Data),
                            if _WS = O:tryGet_object("workspace") or _WS = O:tryGet_object("workspaceOrder") or _WS = O:tryGet_object("main") then
                                appSettings::convertWSForExport(ODBCConnection, Key, Data, KeyValueMapObject)
                            else
                                Value = json::fromString(Data),
                                KeyValueMapObject:set(Key, Value)
                            end if
                        catch _ do
                            KeyValueMapObject:set_string(Key, Data)
                        end try
                    end if,
                    KeyEnvVarNameMapObject:set_string(Key, EnvVarName)
                end foreach,
                O = jsonObject::new(),
                O:set_object("keyValueMap", KeyValueMapObject),
                O:set_object("keyEnvVarNameMap", KeyEnvVarNameMapObject),
                O:set_integer("version", appSettings::jsonVersion),
                AppSettingsObject:set_object(section_appSettings, O),
                zipToFile(ZIP:native, section_appSettings, AppSettingsObject:asUtf8())
            elseif Groups = Section:tryGet_object(section_groupSettings) then
                GroupsObject = jsonObject::new(),
                checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
                UserStore = userStoreSQL::new(ODBCConnection, ""),
                ExportedData = UserStore:export(ODBCConnection, Groups),
                GroupsObject:set_array(section_groupSettings, ExportedData),
                zipToFile(ZIP:native, section_groupSettings, GroupsObject:asUtf8())
            elseif DirPermissions = Section:tryGet_object(section_folderPermissions) then
                checkPermission(ODBCConnection, CurrentUser, permission_EditGlobalPermission),
                DirPermissionsObject = jsonObject::new(),
                DirArray = DirPermissions:get_array("ids"),
                DirIDList =
                    [ N ||
                        X in DirArray,
                        N = jsonIdToInt(X)
                    ],
                DirObjList = dirManager::export(ODBCConnection, DirIDList),
                DirPermissionsObject:set_array(section_folderPermissions, DirObjList),
                zipToFile(ZIP:native, section_folderPermissions, DirPermissionsObject:asUtf8())
            elseif _ = Section:tryGet_object(section_appPermissions) then
                checkPermission(ODBCConnection, CurrentUser, permission_EditGlobalPermission),
                AppPermissionsObject = jsonObject::new(),
                JSONAppPermissions = appPermissions::export(ODBCConnection),
                if a(AppPermissions) = JSONAppPermissions then
                    AppPermissionsObject:set_array(section_appPermissions, AppPermissions),
                    zipToFile(ZIP:native, section_appPermissions, AppPermissionsObject:asUtf8())
                end if
            end if
        end foreach,
        SettingsObject = jsonObject::new(),
        SettingsObject:set_integer("versionAQL", jsonWithAQL::currentDataVersion),
        SettingsObject:set_integer("version", version),
        zipToFile(ZIP:native, section_versionInfo, SettingsObject:asUtf8()),
        if CreateZip = true then
            ZIP:close(),
            Binary = file::readBinary(ZipFileName),
            ResultStr = cryptography::base64_encode(Binary),
            file::delete(ZipFileName)
        else
            ZIP:close(),
            log::writef(log::debug, "Successfully exported as %s file.", ZipFileName),
            ResultStr = if ExportConfigName = "" then ZipFileName else "" end if
        end if.

class predicates
    zipToFile : (zip_t ZIP, string SectionName, string8 StringToZip).
clauses
    zipToFile(ZIP, SectionName, StringToZip) :-
        FileName = string::concat(SectionName, ".json"),
        UncompressedLen = string8::length(StringToZip),
        Src = zip_api::zip_source_buffer(ZIP, uncheckedConvert(pointer, StringToZip), convert(unsigned64, UncompressedLen)),
        _ = zip_api::zip_file_add(ZIP, FileName, Src, zip_fl_enc_utf_8).

class predicates
    zipBinaryToFile : (zip_t ZIP, string FileName, binary Binary).
clauses
    zipBinaryToFile(ZIP, FileName, Binary) :-
        UncompressedLen = binary::getSize(Binary),
        Src = zip_api::zip_source_buffer(ZIP, convert(pointer, Binary), convert(unsigned64, UncompressedLen)),
        _ = zip_api::zip_file_add(ZIP, FileName, Src, zip_fl_enc_utf_8).

%=====================================================================================================
% Export from command line
%=====================================================================================================
constants
    sqlExportContent = "SELECT ExportContent FROM wwExport WHERE Name=?".

clauses
    exportToFile(DBConnectionString, ExportConfigName) :-
        log::writef(log::debug, "ExportToFile"),
        ODBCConnection = dbManagement::openNoCheck(DBConnectionString),
        try
            UserStore = userStoreSQL::new(ODBCConnection, ""),
            appPermissions::init(ODBCConnection, UserStore),
            dirPermissions::init(ODBCConnection, UserStore),
            appSettings::init(ODBCConnection, false),
            ExportConfig = getExportConfig(ODBCConnection, ExportConfigName),
            _ = getExportedContent(ODBCConnection, 0, ExportConfig, ExportConfigName, false)
        catch TraceId do
            log::write(log::error, "Export from command line failed"),
            exception::continue_unknown(TraceId)
        finally
            ODBCConnection:disconnect()
        end try.

class predicates
    getExportConfig : (odbcConnection ODBCConnection, string ExportConfigName) -> jsonObject ExportConfigObj.
clauses
    getExportConfig(ODBCConnection, ExportConfigName) = ExportConfigObj :-
        Stmt = ODBCConnection:execDirect(sqlExportContent, [string(ExportConfigName)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            if Stmt:fetch() then
                S = Stmt:getColumnValue_string(1),
                ExportConfigObj = jsonObject::fromString(S)
            else
                ExportConfigObj = jsonObject::new(),
                log::writef(log::debug, "Export config '%s' not found.", ExportConfigName)
            end if
        finally
            Stmt:free()
        end try.

constants
    sqlGetExportListNames = "SELECT Name FROM wwExport".

clauses
    exportNames(DBConnectionString) :-
        log::writef(log::debug, "ExportToFile"),
        ODBCConnection = dbManagement::openNoCheck(DBConnectionString),
        try
            Stmt = ODBCConnection:execDirect(sqlGetExportListNames),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 1024)
                end if,
                foreach Stmt:fetch_nd() do
                    Name = Stmt:getColumnValue_string(1),
                    log::writef(log::debug, Name)
                end foreach
            finally
                Stmt:free()
            end try
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Helpers
%=====================================================================================================
clauses
    collectObjects(ODBCConnection, UserID, Object, HomeDir, ExportFunc, KeyName, ResultObj) :-
        ObjArray = Object:get_array("ids"),
        ObjIDList =
            [ N ||
                X in ObjArray,
                N = jsonIdToInt(X)
            ],
        SubFoldersArray = Object:get_array("subfolders"),
        SubFoldersIDList =
            [ N ||
                X in SubFoldersArray,
                N = jsonIdToInt(X)
            ],
        Accum = setM_redBlack::new(),
        ExportFunc(ODBCConnection, UserID, HomeDir, SubFoldersIDList, ObjIDList, Accum),
        ObjList =
            [ o(O) ||
                tuple(_ObjId, Name, DirPath, Data, GUID) in Accum,
                O = jsonObject::new(),
                O:set_string("name", Name),
                JSONDirPath = [ s(X) || X in DirPath ],
                O:set_array("dirpath", JSONDirPath),
                O:set_object("data", jsonObject::fromString(Data)),
                if GUID <> "" then
                    O:set_string("guid", GUID)
                end if
            ],
        ResultObj:set_array(KeyName, ObjList).

class predicates
    collectResources : (odbcConnection ODBCConnection, integer UserID, jsonObject Object,
        predicate{odbcConnection ODBCConnection, integer User, integer HomeDir, integer* DirIDList, string* ObjectIDs,
                setM{tuple{string OdjID, string Name, string* DirPath, string Data, string GUID}}}
            ExportFunc,
        string KeyName, jsonObject ResultObj).
clauses
    collectResources(ODBCConnection, UserID, Object, ExportFunc, KeyName, ResultObj) :-
        ObjArray = Object:get_array("ids"),
        ObjIDList1 = [ ID1 || s(ID1) in ObjArray ],
        ObjIDList2 = [ toString(math::floor(ID2)) || r(ID2) in ObjArray ],
        ObjIDList = list::append(ObjIDList1, ObjIDList2),
        SubFoldersArray = Object:get_array("subfolders"),
        SubFoldersIDList =
            [ N ||
                X in SubFoldersArray,
                N = jsonIdToInt(X)
            ],
        Accum = setM_redBlack::new(),
        HomeDir = dirManager::dir_rootresid,
        ExportFunc(ODBCConnection, UserID, HomeDir, SubFoldersIDList, ObjIDList, Accum),
        ObjList =
            [ o(O) ||
                tuple(_ObjId, Name, DirPath, Data, _) in Accum,
                O = jsonObject::new(),
                O:set_string("name", Name),
                JSONDirPath = [ s(X) || X in DirPath ],
                O:set_array("dirpath", JSONDirPath),
                O:set_object("data", jsonObject::fromString(Data))
            ],
        ResultObj:set_array(KeyName, ObjList).

clauses
    collectNames(ObjArray, KeyName, Name, ResultObject) :-
        NameList =
            [ s(ObjName) ||
                o(Obj) in ObjArray,
                ObjName = Obj:tryGet_string(Name)
            ],
        Obj = jsonObject::new(),
        Obj:set_array("keyList", NameList),
        ResultObject:set_object(KeyName, Obj).

clauses
    collectUserGroups(ObjArray, ResultObject) :-
        GroupList =
            [ o(Group) ||
                o(Obj) in ObjArray,
                ObjName = Obj:tryGet_string("name"),
                Group = jsonObject::new(),
                Group:set_string("name", ObjName),
                UsersArray = Obj:tryGet_array("users"),
                UserList =
                    [ o(User) ||
                        o(UserObj) in UsersArray,
                        User = jsonObject::new(),
                        User:set_string("key", UserObj:tryGet_string("login")),
                        User:set_string("displayName", UserObj:tryGet_string("displayName"))
                    ],
                Group:set_array("users", UserList)
            ],
        Objects = jsonObject::new(),
        Objects:set_array("keyList", GroupList),
        ResultObject:set_object(section_groupSettings, Objects).

clauses
    collectNamesAndDirPath(ObjArray, KeyName, ResultObject) :-
        NamesAndDirPathList =
            [ tuple(Name, DirPath) ||
                o(Obj) in ObjArray,
                Name = Obj:tryGet_string("name"),
                DirPath = Obj:tryGet_array("dirpath")
            ],
        ObjectList =
            [ o(Obj) ||
                tuple(Name, DirPath) in NamesAndDirPathList,
                Obj = jsonObject::new(),
                Obj:set_string("name", Name),
                Obj:set_array("dirpath", DirPath)
            ],
        Objects = jsonObject::new(),
        Objects:set_array("keyList", ObjectList),
        ResultObject:set_object(KeyName, Objects).

clauses
    validateExportName(DefaultCode, ColName, NewFieldList) = R :-
        if NewName = tryGetStringFromFieldList(ColName, NewFieldList) then
            if string::toUpperCase(NewName) in
                    [
                        "CON",
                        "PRN",
                        "AUX",
                        "NUL",
                        "COM1",
                        "COM2",
                        "COM3",
                        "COM4",
                        "COM5",
                        "COM6",
                        "COM7",
                        "COM8",
                        "COM9",
                        "LPT1",
                        "LPT2",
                        "LPT3",
                        "LPT4",
                        "LPT5",
                        "LPT6",
                        "LPT7",
                        "LPT8",
                        "LPT9"
                    ]
                or nameContains(NewName, ['<', '>', ':', '\"', '/', '\\', '!', '?', '*'])
            then
                serviceException::userError("Export name must be valid file name")
            end if
        end if,
        try
            R = DefaultCode()
        catch _ do
            R = n
        end try.

class predicates
    nameContains : (string Name, char* InvalidSymbols) determ.
clauses
    nameContains(Name, InvalidSymbols) :-
        NameAsList = string::toCharList(Name),
        L =
            [ Symbol ||
                Symbol in InvalidSymbols,
                Symbol in NameAsList
            ],
        L <> [].

%=====================================================================================================
% Return exported file for the spec received from the frontend: /export?spec=<exportSpec>
%=====================================================================================================
class facts
    url_path : string := "".

clauses
    setBaseUrl(Path) :-
        url_path := Path.

clauses
    exportMapper(HttpRequest) = exportMapper_Inner(HttpRequest, Path, WebQueryString) :-
        WebQueryString = HttpRequest:queryString,
        Path = string::toLowerCase(HttpRequest:path).

class predicates
    exportMapper_Inner : (httpServerApi\request Request, string Path, webQueryString QueryString) -> requestHandler_stream::mapTo MapTo determ.
clauses
    exportMapper_inner(Request, Path, QueryString) = tuple(Export, MIME, "", true) :-
        RootURL = string::toLowerCase(url_path),
        string::tryFront(Path, string::length(RootURL), First, RemainUrl),
        RootURL = string::toLowerCase(First), % reject anything not under the configured root
        if "export" = string::toLowerCase(RemainUrl) then
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                if checkIfAuthorized(Request, ODBCConnection) and CurrentUser = tryGetUserId(Request, ODBCConnection) then
                    if ExportSpecStrEncoded = QueryString:tryGet("spec") then
                        ExportSpecStr = binary::fromBinary_utf8(cryptography::base64_decode(ExportSpecStrEncoded)),
                        ExportSpec = jsonObject::fromString(ExportSpecStr),
                        ZipFileName = getExportedContent(ODBCConnection, CurrentUser, ExportSpec, "", false),
                        try
                            Data = file::readBinary(ZipFileName),
                            MIME = "application/octet-stream",
                            Export = requestHandler_stream::binaryData(Data)
                        catch _ do
                            tuple(Export, MIME) = setError(Request)
                        finally
                            file::delete(ZipFileName)
                        end try
                    else
                        tuple(Export, MIME) = setError(Request)
                    end if
                else
                    Export = requestHandler_stream::stringData(nullString),
                    MIME = "",
                    Request:responseHeaders:set(http::header_wwwAuthenticate,
                        @[Bearer realm="pdc.com", error="invalid_token", error_description="The access token is invalid or expired"]),
                    Request:status := http::status_401_unauthorized
                end if
            catch _ do
                tuple(Export, MIME) = setError(Request)
            finally
                ODBCConnection:disconnect()
            end try
        else
            tuple(Export, MIME) = setError(Request)
        end if.

class predicates
    checkIfAuthorized : (httpServerApi\request Request, odbcConnection ODBCConnection) determ.
clauses
    checkIfAuthorized(Request, ODBCConnection) :-
        Headers = Request:headers,
        AuthHeader = Headers:tryGet(http::header_authorization),
        string::hasPrefix(AuthHeader, "Bearer", Bearer),
        AccessToken = string::trim(Bearer),
        try
            tuple(UserID, _ExpiresIn, NotExpired) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken),
            !,
            true = NotExpired,
            Headers:set(requestQueue::header_authorized_usertoken, AccessToken),
            Headers:set(requestQueue::header_authorized_userid, toString(UserID))
        catch _ do
            fail
        end try.

class predicates
    setError : (httpServerApi\request Request) -> tuple{requestHandler_stream::result Export, string MIME}.
clauses
    setError(Request) = tuple(requestHandler_stream::stringData(nullString), "") :-
        log::write(log::error, string::format("Export failed for %", Request:path)),
        Request:status := status_500_internalServerError.

class predicates
    tryGetUserId : (httpServerApi\request Request, odbcConnection ODBCConnection) -> integer UserId determ.
clauses
    tryGetUserId(Request, ODBCConnection) = UserId :-
        Headers = Request:headers,
        if AuthHeader = Headers:tryGet(http::header_authorization) and string::hasPrefix(AuthHeader, "Bearer", Bearer) and
            AccessToken = string::trim(Bearer) and tuple(UserId, _ExpiresIn, true) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken)
        then
            succeed
        else
            RefreshToken = cookie::tryGetAuthToken(Request),
            UserID = sessionStore::tryGetUserIdForRefreshToken(ODBCConnection, RefreshToken)
        end if.

%=====================================================================================================
% Import: /import?spec=<TODO:>
%=====================================================================================================
clauses
    importMapper(HttpRequest) = importMapper_Inner(HttpRequest, Path, WebQueryString) :-
        WebQueryString = HttpRequest:queryString,
        Path = string::toLowerCase(HttpRequest:path).

class predicates
    importMapper_Inner : (httpServerApi\request Request, string Path, webQueryString QueryString) -> requestHandler_stream::mapTo MapTo determ.
clauses
    importMapper_Inner(Request, Path, _QueryString) = tuple(Resource, MIME, "", true) :-
        RootURL = string::toLowerCase(url_path),
        string::tryFront(Path, string::length(RootURL), First, RemainUrl),
        RootURL = string::toLowerCase(First), % reject anything not under the configured root
        if "import" = string::toLowerCase(RemainUrl) then
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                if checkIfAuthorized(Request, ODBCConnection) and _ = tryGetUserId(Request, ODBCConnection) then
                    Resource = requestHandler_stream::stringData("upload"),
                    MIME = "multipart/form-data"
                else
                    Resource = requestHandler_stream::stringData(nullString),
                    MIME = "",
                    Request:responseHeaders:set(http::header_wwwAuthenticate,
                        @[Bearer realm="pdc.com", error="invalid_token", error_description="The access token is invalid or expired"]),
                    Request:status := http::status_401_unauthorized
                end if
            catch _ do
                tuple(Resource, MIME) = setError(Request)
            finally
                ODBCConnection:disconnect()
            end try
        else
            tuple(Resource, MIME) = setError(Request)
        end if.

clauses
    uploadPostProcessor(Request, requestHandler_stream::stringData("upload"), core::binary(PostData)) = Resource :-
        ODBCConnection = dbManagement::getODBCConnection(),
        MutexName = "dash_attach_mutex_%",
        Mutex = mutex::createNamed(MutexName),
        try
            _ = Mutex:wait(),
            Result = processFormData(ODBCConnection, Request, PostData),
            !,
            Request:status := status_200_ok,
            Resource = requestHandler_stream::stringData(Result)
        catch _TraceId do
            %Dump = exceptionDump::dumpToString(TraceId),
            %log::write(log::error, Dump),
            !,
            Request:status := status_200_ok, %status_403_forbidden,
            Resource =
                requestHandler_stream::stringData(
                    "Import failed" /*nullString*/
                    )
        finally
            ODBCConnection:disconnect(),
            Mutex:release(),
            Mutex:close()
        end try.

    uploadPostProcessor(Request, _Input, _PostData) = Resource :-
        Request:status := status_404_notFound,
        log::write(log::warn, "Wrong parameters for Resource upload"),
        Resource = requestHandler_stream::stringData(nullString).

class predicates
    processFormData : (odbcConnection ODBCConnection, httpServerApi\request Rquest, binary PostData) -> string Result determ.
clauses
    processFormData(ODBCConnection, Request, PostData) = Result :-
        QueryString = Request:queryString,
        tuple(WSImportDir, WSDropPath, WTImportDir, WTDropPath, ResImportDir, ResDropPath, Override, UseImportWSGUID) =
            getQueryParameters(QueryString),
        FormBoundary = tryGetFormBoundary(PostData),
        ParmList = postString2ParmList(FormBoundary, PostData),
        FileName = tryGetStringFromParmList("data", ParmList),
        FileContent = tryGetBinaryFromParmList(FileName, ParmList),
        TempFolderPath =
            fileName::normalize(
                string::concatWithDelimiter(
                    [directory::getLogicalDirectory(directory::commonAppData_directoryID), "PDC", "Temporary Compressed Files"], @"\")),
        if not(directory::existExactDirectory(TempFolderPath)) then
            directory::makeDirectoryPath(TempFolderPath)
        end if,
        ShortZipFileName = string::format("%s.zip", guid::fromNativeGuid(guid::create())),
        ZipFileName = filename::setPath(ShortZipFileName, TempFolderPath),
        ResultObj = jsonObject::new(),
        try
            file::writeBinary(ZipFileName, FileContent),
            JSONObj = jsonObject::new(),
            JSONObj:set_boolean("zipFile", true),
            DataVersion = importExport::getDataVersion(ZIPFileName),
            if CurrentUser = tryGetUserId(Request, ODBCConnection) then
                tuple(Success, MsgList) =
                    importExport::importFromFile(ODBCConnection, CurrentUser, JSONObj, tuple(WSImportDir, WTImportDir, ResImportDir),
                        tuple(WSDropPath, WTDropPath, ResDropPath), Override, DataVersion, false, ZipFileName, jsonObject::new(), UseImportWSGUID)
            else
                MsgList = ["Error: User is unknown"],
                Success = false
            end if
        catch _ do
            MsgList = ["Error: Writing import content to .ZIP file"],
            Success = false
        finally
            file::delete(ZIPFileName),
            memory::releaseHeap(FormBoundary)
        end try,
        Messages = string::concatWithDelimiter(MsgList, "\n"),
        ResultObj:set_string("results", Messages),
        ResultObj:set_boolean("success", Success),
        Stream = outputStream_string::new(),
        ResultObj:writeTo(Stream),
        Stream:flush(),
        Result = Stream:getString().

class predicates
    getQueryParameters : (webQueryString QueryString)
        -> tuple{integer WSImportDir, boolean WSDropPath, integer WTImportDir, boolean WTDropPath, integer ResImportDir, boolean ResDropPath,
                boolean Override, boolean UseImportWSGUID}.
clauses
    getQueryParameters(QueryString) = tuple(WSImportDir, WSDropPath, WTImportDir, WTDropPath, ResImportDir, ResDropPath, Override, UseImportWSGUID) :-
        Params64 = QueryString:tryGet("spec"),
        !,
        Params = binary::fromBinary_utf8(cryptography::base64_decode(Params64)),
        JSONParams = jsonObject::fromString(Params),
        if WS = JSONParams:tryGet_object(section_workspaces) then
            WSImportDir = WS:get_integer_default("dirid", dirManager::dir_rootwsid),
            WSDropPath = WS:get_boolean_default("dropPath", false),
            UseImportWSGUID = WS:get_boolean_default("useImportWSGUID", false)
        else
            WSImportDir = dirManager::dir_rootwsid,
            WSDropPath = false,
            UseImportWSGUID = false
        end if,
        if WT = JSONParams:tryGet_object("templates") then
            WTImportDir = WT:get_integer_default("dirid", dirManager::dir_rootwtid),
            WTDropPath = WT:get_boolean_default("dropPath", false)
        else
            WTImportDir = dirManager::dir_rootwtid,
            WTDropPath = false
        end if,
        if Res = JSONParams:tryGet_object(section_resources) then
            ResImportDir = Res:get_integer_default("dirid", dirManager::dir_rootresid),
            ResDropPath = Res:get_boolean_default("dropPath", false)
        else
            ResImportDir = dirManager::dir_rootresid,
            ResDropPath = false
        end if,
        Override = JSONParams:get_boolean_default("override", false).
    getQueryParameters(_) = tuple(dirManager::dir_rootwsid, false, dirManager::dir_rootwtid, false, dirManager::dir_rootresid, false, false, false).

class predicates
    tryGetFormBoundary : (binary PostData) -> string8 Boundary determ.
clauses
    tryGetFormBoundary(PostData) = Boundary :-
        Pos = binary::search(PostData, $[0xD, 0xA]),
        Boundary = string8::copyFromBuffer(convert(pointer, PostData), Pos).

class predicates
    tryGetStringFromParmList : (string ParameterName, namedValue* Parameters) -> string Val determ.
    tryGetBinaryFromParmList : (string ParameterName, namedValue* Parameters) -> binary Val determ.

clauses
    tryGetStringFromParmList(ParmName, ParmList) = Val :-
        string(Val) = namedValue::tryMapLookUp(ParmList, ParmName),
        !.

    tryGetBinaryFromParmList(ParmName, ParmList) = Val :-
        binary(Val) = namedValue::tryMapLookUp(ParmList, ParmName),
        !.

class predicates
    postString2ParmList : (string8 Boundary, binary BinaryData) -> namedValue* ParmList.
clauses
    postString2ParmList(Boundary, Binary) = ParmList :-
        Len = string8::length(Boundary),
        BinSize = binary::getSize(Binary),
        BinList = binary2MP_list(convert(pointer, Binary), BinSize, uncheckedConvert(pointer, Boundary), Len, []),
        ParmList = binList2ParmList(BinList, []).

domains
    memoryPiece = mp(pointer Address, byteCount Size).

class predicates
    binary2MP_list : (pointer Binary, byteCount Size, pointer Boundary, byteCount BoundaryLen, memoryPiece* Temp) -> memoryPiece* List.
clauses
    binary2MP_list(Binary, BinSize, Boundary, Len, Temp) = List :-
        Pos = memory::search(Binary, BinSize, Boundary, Len),
        NextOffset = Pos + Len + crlf_size,
        NextOffset <= BinSize,
        !,
        List = binary2MP_list(memory::pointerAdd(Binary, NextOffset), BinSize - NextOffset, Boundary, Len, [mp(Binary, Pos) | Temp]).
    binary2MP_list(_Binary, _BinSize, _, _, List) = List.

class predicates
    binList2ParmList : (memoryPiece* PostString, namedValue* Temp) -> namedValue* ParmList.
clauses
    binList2ParmList([MemPart | Tail], Temp) = ParmList :-
        NewTemp = extractParameters(MemPart, Temp),
        ParmList = binList2ParmList(Tail, NewTemp).
    binList2ParmList([], ParmList) = ParmList.

domains
    pCRLF = align 1 pCRLF(char8 CR, char8 LF).

constants
    crlf : pCRLF = pCRLF(0xD, 0xA).
    crlf_size = 2.

class predicates
    getLine : (memoryPiece MP1, string Line [out], charCount Length [out], memoryPiece MP0 [out]).
clauses
    getLine(mp(Pointer, Size), Line, Pos, mp(NextLine, RestSize)) :-
        Pos = convert(charCount, memory::search(Pointer, Size, uncheckedConvert(pointer, crlf), crlf_size)),
        !,
        Line = mapToUnicodeString(Pointer, Pos),
        NextLinePos = Pos + crlf_size,
        NextLine = memory::pointerAdd(Pointer, NextLinePos),
        RestSize = Size - NextLinePos.
    getLine(MP, "", 0, MP).

constants
    contentDisposition = "Content-Disposition: form-data; name=\"".
    contentDisposition_len = 38.
    %string::length(contentDisposition)

class predicates
    extractParameters : (memoryPiece MP, namedValue* Temp) -> namedValue* Temp.
clauses
    extractParameters(MemPart, Temp) = NewTemp :-
        getLine(MemPart, Line, Length, NextMP),
        Length > contentDisposition_len,
        string::front(Line, contentDisposition_len, ContDesp, NameRest),
        ContDesp = contentDisposition,
        Pos = string::searchChar(NameRest, '\"', string::caseSensitive()),
        !,
        string::front(NameRest, Pos, Name, Rest),
        NewTemp = getValue(Rest, Name, Temp, NextMP).
    extractParameters(_, Temp) = Temp.

constants
    filenameEqualQuote = @[filename="].
    filenameEqualQuote_len = 10.

class predicates
    getValue : (string Rest, string Name, namedValue* Temp, memoryPiece MP) -> namedValue* ParmList.
clauses
    getValue(RestLine, Name, Temp, MemPart) = ParmList :-
        Pos = string::search(RestLine, filenameEqualQuote, string::caseSensitive()),
        !,
        string::front(RestLine, Pos + filenameEqualQuote_len, _FN, FilenameRest),
        Filename = getFilename(FilenameRest),
        getLine(MemPart, ContentTypeLine, Length, NextMP),
        Type = getContentType(ContentTypeLine, Length),
        mp(Pointer, Size) = fastForwardCRLF(NextMP),
        Contents = binary::createAtomicFromPointer(Pointer, Size - 2),
        %CRLF--
        ParmList = [namedValue("Content-Type", string(Type)), namedValue(Name, string(Filename)), namedValue(Filename, binary(Contents)) | Temp].
    getValue(_, Name, Temp, MP) = [namedValue(Name, string(Value)) | Temp] :-
        mp(Pointer, Size) = fastForwardCRLF(MP),
        Value = mapToUnicodeString(Pointer, Size - 2),
        %'CRLF--'
        fileSystem_api::crlf_lf(Value).
        %if needed

class predicates
    fastForwardCRLF : (memoryPiece MP) -> memoryPiece Next.
clauses
    fastForwardCRLF(mp(Pointer, Size)) = mp(NextPos, Size - crlf_size) :-
        crlf = uncheckedConvert(pCRLF, Pointer),
        !,
        NextPos = memory::pointerAdd(Pointer, crlf_size).
    fastForwardCRLF(_) = _ :-
        exception::raise_error("wrong header format or not supported").

class predicates
    getFilename : (string LineRest) -> string Name.
clauses
    getFilename(LineRest) = Name :-
        Length = string::length(LineRest),
        string::front(LineRest, Length - 1, Name, LastChar),
        LastChar = @["],
        !.
    getFilename(Name) = Name.

constants
    contentType = "Content-Type: ".
    contentType_len = 14.

class predicates
    getContentType : (string Line, charCount Length) -> string Type.
clauses
    getContentType(Line, Length) = Type :-
        Length > contentType_len,
        string::front(Line, contentType_len, ContentType, Type),
        ContentType = contentType,
        !.
    getContentType(Line, _) = _ :-
        exception::raise_errorf("no type for file: '%s'", Line).

class predicates
    mapToUnicodeString : (pointer AnsiString, charCount Length) -> string Unicode.
clauses
    mapToUnicodeString(Ansi, Length) = Unicode :-
        Unicode = memory::allocString(Length, memory::contextType_cgi),
        string8_api::toWideChar(core::utf8, uncheckedConvert(string8, Ansi), convert(byteCount, Length), Unicode, Length).

class predicates
    jsonIdToInt : (json::jsonValue) -> integer determ.
clauses
    jsonIdToInt(r(ID)) = math::floor(ID) :-
        !.
    jsonIdToInt(s(S)) = toTerm(S).

end implement importExport
