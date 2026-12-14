% Copyright PDC

namespace wwPlatform

implement appSettingsWebService
    open core, json, methodContext, appSettings, appPermissions, dbUtils

constants
    settingsdescription = "settingsdescription".

class facts
    appCallback : wwInitialization::appCallback := erroneous.
    clientPath : string := erroneous [used].
    clientBuild : string := "" [used].

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service, AppCallback, ClientPath) :-
        appCallback := AppCallback,
        clientPath := ClientPath,
        Service:setProc_Name("appSettings_GetValues", appSettings_GetValues),
        Service:setProc_Name("appSettings_GetValuesForGUI", appSettings_GetValuesForGUI),
        Service:setProc_Name("appSettings_SetValues", appSettings_SetValues),
        %Service:setProc_Name("appSettings_LiveReload", app_LiveReload),
        Service:setProc_Name("appSettings_GetSettingsDescription", app_GetSettingsDescription),
        Service:setProc_Name("appSettings_GetVesrionInfo", app_GetVersionInfo),
        Service:setProc_name("workspace_GetDefaultWorkspaces", workspace_GetDefaultWorkspaces).

%=====================================================================================================
%METHOD: appSettings_GetValues(keyList:string[]) -> appSettings:Object
%=====================================================================================================
class predicates
    getKeyValueMap : (tuple{string Key, string Value, string EnvVarName}*) -> jsonObject ResultObj.
clauses
    getKeyValueMap(AppSettings) = ResultObj :-
        KeyValueMapObj = jsonObject::new(),
        foreach tuple(Key, Value, _EnvVarName) in AppSettings do
            KeyValueMapObj:set_string(Key, Value)
        end foreach,
        ResultObj = jsonObject::new(),
        ResultObj:set_object("appSettings", KeyValueMapObj).

class predicates
    appSettings_GetValues : wwMethod.
clauses
    appSettings_GetValues(Context, ArgMap) = o(JSONObjResult) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userID,
        checkPermission(ODBCConnection, CurrentUser, permission_EditAppSettings),
        if o(JSONObjResult) = appCallback(Context, ArgMap) then
        else
            KeyJSONList = ArgMap:get_array("keyList"),
            KeyList = [ S || s(S) in KeyJSONList ],
            AppSettings = appSettings::getKeyValues(KeyList),
            JSONObjResult = getKeyValueMap(AppSettings)
        end if.

%=====================================================================================================
%METHOD: appSettings_GetValuesForGUI() -> appSettings:Object
%=====================================================================================================
constants
    guiAppSettings : string* =
        [
            "GUI/Title",
            "GUI/Application Logo",
            "GUI/Application Logo Position",
            "GUI/XShowNotifications",
            "workspace/default",
            "workspace/myprofile",
            "workspace/documentation",
            "workspace/mobile_single",
            "GUI/CreateHomedirs",
            "custommenu/orientation",
            "custommenu/usetabs",
            "theme/default"
        ].

class predicates
    appSettings_GetValuesForGUI : wwMethod.
clauses
    appSettings_GetValuesForGUI(Context, ArgMap) = o(JSONObjResult) :-
        % The whitelist is the contract for this method. Do not let the caller
        % choose the keys: overwrite keyList before the callback can read it.
        ArgMap:set_array("keyList", [ s(K) || K in guiAppSettings ]),
        if o(JSONObjResult) = appCallback(Context, ArgMap) then
        else
            AppSettings = appSettings::getKeyValues(guiAppSettings),
            JSONObjResult = getKeyValueMap(AppSettings)
        end if.

%=====================================================================================================
%METHOD: appSettings_SetValues(appSettings:Object, appSettingsEnvVarNames?:Object) -> {key:String, validationError:String}[]
%=====================================================================================================
% The array is in practice always empty, and the documented "empty array means no errors" reading is
% therefore misleading: an invalid value comes back as a JSON-RPC *error*, not as an entry in here.
%
% The machinery for the array is real - setKeyValue returns optional{string} and the loop below collects
% each some(Error) - but nothing reaches it, because every validator calls serviceException::frontendErrorf,
% which raises. The only entry that can still appear is "Setting '<key>' not supported in current version
% of backend", which setKeyValue returns rather than raises.
%
% So a client sees: success with [] for a valid write, and an exception for an invalid one. Left as it is
% because the frontend already handles the exception; making the validators return instead of raise would
% turn a rejected write into an HTTP 200 and needs a matching frontend change.
%=====================================================================================================
class predicates
    appSettings_SetValues : wwMethod.
clauses
    appSettings_SetValues(Context, ArgMap) = a(ErrorArray) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userID,
        checkPermission(ODBCConnection, CurrentUser, permission_EditAppSettings),
        JSONObjInput = ArgMap:get_object("appSettings"),
        KeyList = JSONObjInput:keyList,
        if O = ArgMap:tryGet_object("appSettingsEnvVarNames") then
            JSONObjInputEnv = O,
            IsVarNameProvided = true
        else
            JSONObjInputEnv = jsonObject::new(),
            IsVarNameProvided = false
        end if,
        Errors = setM_redBlack::new(),
        foreach Key in KeyList do
            EnvVarValue = if IsVarNameProvided = true then some(JSONObjInputEnv:get_string(Key)) else core::none end if,
            Result =
                transactionFunc(ODBCConnection,
                    {  = appSettings::setKeyValue(ODBCConnection, Key, JSONObjInput:get_string(Key), EnvVarValue, CurrentUser) }),
            if Result = some(Error) then
                JSONErrorObj = jsonObject::new(),
                JSONErrorObj:set_string("key", Key),
                JSONErrorObj:set_string("validationError", Error),
                Errors:insert(JSONErrorObj)
            end if
        end foreach,
        ErrorArray = [ o(Elem) || Elem in Errors ].

%=====================================================================================================
%METHOD: appSettings_GetSettingsDescription() -> settingsdescription:Object
%=====================================================================================================
class predicates
    app_GetSettingsDescription : wwMethod.
clauses
    app_GetSettingsDescription(_Context, _ArgMap) = o(JSONObjReturn) :-
        Value = appSettings::getGUIDescription(),
        JSONObjReturn = jsonObject::new(),
        JSONObjReturn:set_object(settingsdescription, jsonObject::fromString(Value)).

%=====================================================================================================
%METHOD: workspace_GetDefaultWorkspaces() -> {"defaultWorkspaces" : [WS1, WS2,...]}
%=====================================================================================================
class predicates
    workspace_GetDefaultWorkspaces : wwMethod.
clauses
    workspace_GetDefaultWorkspaces(Context, ArgMap) = DefaultWorkspaces :-
        if SettingsCallback = notErroneous(appCallback) and o(AppSettingsObj) = SettingsCallback(Context, ArgMap) then
            if AppSettings = AppSettingsObj:tryGet_object("appSettings") and DefaultWSStr = AppSettings:tryGet_string("workspace/default") then
                DefWSObj = jsonObject::fromString(DefaultWSStr),
                DefaultWorkspacesArray =
                    if o(DefWorkspaceObj) = DefWSObj:tryGet("workspace") then [ r(toTerm(WSID)) || WSID in DefWorkspaceObj:keyList ] else [] end if,
                DefaultWorkspacesObj = jsonObject::new(),
                DefaultWorkspacesObj:set_array("defaultWorkspaces", DefaultWorkspacesArray),
                DefaultWorkspaces = o(DefaultWorkspacesObj)
            else
                % default workspaces are defined by Custom AppSettings
                DefaultWorkspaces = n
            end if
        else
            ODBCConnection = Context:odbcConnection,
            CurrentUser = Context:userId,
            DefaultWorkspaces = wsManager::getDefaultWorkspaces(ODBCConnection, CurrentUser)
        end if.

%=====================================================================================================
%METHOD: appSettings_GetVesrionInfo() -> {version:string, timestamp:datetime}
%=====================================================================================================
class predicates
    app_GetVersionInfo : wwMethod.
clauses
    app_GetVersionInfo(_Context, _ArgMap) = o(JSONObjReturn) :-
        ExeFileName = mainExe::getFilename(),
        VersionStamp =
            if fileVersion::fileVersionInformation(Major, Minor, Build, Revison, _Debug) = fileVersion::tryGetFileVersionInfo(ExeFileName) then
                string::format("%.%.%.%", Major, Minor, Build, Revison)
            else
                "0.0.0.0"
            end if,
        VersionDescr =
            if fileVersion::versionInformation(_Company, _Copyright, FileDescription, _FileVersion) = fileVersion::tryGetVersionInfo(ExeFileName) then
                if not(FileDescription = "{{DESCR}}") and not(string::trim(FileDescription) = "") then
                    string::format("(%)", FileDescription)
                else
                    ""
                end if
            else
                ""
            end if,
        file::getFileProperties(ExeFileName, _Attr, _Size, _DateCreated, _LastAccess, LastChange),
        JSONObjReturn = jsonObject::new(),
        JSONObjReturn:set_string("version", string::concat(VersionStamp, " ", VersionDescr)),
        JSONObjReturn:set_string("dateCreated", iso8601::formatAsISO8601DateTime(LastChange)).

%=====================================================================================================
%METHOD: appSettings_LiveReload() -> {boolean}
%=====================================================================================================
/* NOT USED
class predicates
    app_LiveReload : wwMethod.
clauses
    app_LiveReload(_Context, ArgMap) = R :-
        ClientBuild = ArgMap:get_string("build"),
        HomePagePath = filename::createPath(clientPath, "index.html"),
        Content = file::readString(HomePagePath),
        Meta = getMeta(Content),
        if tuple("build", Build) = list::tryGetMemberEq({ (Test, Elem) :- Elem = tuple(Test, _) }, "build", Meta) then
            if Build <> "" and Build <> "0" and ClientBuild <> "" and ClientBuild <> "0" and ClientBuild <> Build then
                R = t,
                clientBuild := Build
            else
                R = f
            end if
        else
            R = f
        end if.

constants
    metaRegEx = "<meta name=\\\"(.*?)\\\" content=\\\"(.*?)\\\">".

class predicates
    getMeta : (string Data) -> tuple{string HttpEquiv, string Content}*.
    getMetaLoop : (string Data, string Pattern, tuple{string HttpEquiv, string Content}* Buff) -> tuple{string HttpEquiv, string Content}*.

clauses
    getMeta(Data) = getMetaLoop(Data, metaRegEx, []).

    getMetaLoop(Data, Pattern, Buff) = Result :-
        regEx::matchFirst(Pattern, Data, true, FoundPos, FoundLen, List),
        List = [_Whole, HttpEquiv, Content | _Rest],
        !,
        NextPos = FoundPos + FoundLen,
        string::front(Data, NextPos, _First, NextData),
        Result = getMetaLoop(NextData, Pattern, [tuple(HttpEquiv, Content) | Buff]).
    getMetaLoop(_Data, _Pattern, Buff) = Buff.
*/
end implement appSettingsWebService
