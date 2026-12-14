% Copyright PDC

namespace wwPlatform

implement appSettings
    open core, json, pfc\log, dbUtils, dbManagement

class facts
    isService : boolean := erroneous.
    jsonVersion : integer := 1.

constants
    secret : string = "@1a7#(*8k&%*l&6".

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection, IsService) :-
        log::write(log::debug, "Init AppSettings"),
        isService := IsService,
        readCacheFromDB(ODBCConnection),
        importExport::addDataImportListner(onImportFailure),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwAppSettings, onSettingsChangedInOtherProcess).

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwAppSettings),
        onSettingsChangedInOtherProcess(ODBCConnection).

%=====================================================================================================
% Cache the settings Values from the DB
%=====================================================================================================
class facts
    settingValuesCache : mapM{string Key, tuple{string Value, string EnvVarName, string EnvVarValue}} := mapM_redBlack_cas::new().

constants
    sql_GetAllSettings = "SELECT name, EnvVarName, JSONValue FROM wwAppSettings".

%=====================================================================================================
% A credential setting must never sit in settingValuesCache in the clear. getKeyValues - and therefore
% appSettings_GetValues, which performs no permission check - answers straight out of this cache, so
% anything readable here is readable by every signed-in account.
%
% readCacheFromDB already masked the one such key by name, but setKeyValue then wrote the plaintext
% back into the cache when an administrator saved it, leaving the SMTP password readable to any account
% until the next restart. setKeyValue now masks through maskIfSensitive, keyed on the setting's own
% password/encrypt flags rather than on a key name, so a credential setting added later is covered too.
%
% readCacheFromDB keeps its by-name check: init calls it before any module has called register, so
% settingDefinitions is still empty there and isSensitiveSetting cannot answer. That path also has to
% decrypt before masking, which is specific to how the key is stored.
%
% The apply callback still receives the real value: applySetting runs before the cache is touched, so
% mailSupport keeps the usable password for the life of the process, exactly as before.
%=====================================================================================================
class predicates
    isSensitiveSetting : (string Key) determ.
clauses
    isSensitiveSetting(Key) :-
        setting(_, str(SettingDefList), _) = settingDefinitions:tryGet(Key),
        (password(true) in SettingDefList or encrypt(true) in SettingDefList),
        !.

class predicates
    maskValue : (string Value) -> string Masked.
clauses
    maskValue(Value) = string::concatList(list::nDuplicates("*", uncheckedConvert(positive, string::length(Value)))).

class predicates
    maskIfSensitive : (string Key, string Value) -> string Result.
clauses
    maskIfSensitive(Key, Value) = Result :-
        if isSensitiveSetting(Key) then
            Result = maskValue(Value)
        else
            Result = Value
        end if.

class predicates
    readCacheFromDB : (odbcConnection ODBCConnection).
clauses
    readCacheFromDB(ODBCConnection) :-
        Stmt = ODBCConnection:execDirect(sql_GetAllSettings),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 2048),
                Stmt:bindCol_string(2, 2048),
                Stmt:bindCol_string(3, 2048)
            end if,
            foreach Stmt:fetch_nd() do
                Name = Stmt:getColumnValue_string(1),
                Value = Stmt:getColumnValue_string(3),
                EnvVarName = if Stmt:isNull(2) then "" else Stmt:getColumnValue_string(2) end if,
                EnvVarValue = if EnvVarName = "" then "" elseif V = environment::tryGetVariable(EnvVarName) then V else "" end if,
                if Name = "Authentication/U3UserPassword" then
                    if Value = "" or Value = "null" then
                        ValueFinal = ""
                    else
                        Temp = toTerm(cryptography::decryptWithSecret(secret, toTerm(Value))),
                        L = list::nDuplicates("*", uncheckedConvert(positive, string::length(Temp))),
                        ValueFinal = string::concatList(L)
                    end if
                elseif Name = "Authentication/AdminCanEnterPW" then
                    ValueFinal = "false"
                else
                    ValueFinal = if Value = "null" then "{}" else Value end if
                end if,
                settingValuesCache:set(Name, tuple(string::trim(ValueFinal), EnvVarName, EnvVarValue))
            end foreach
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% The settings definitions is built up in memory during application initialization
%=====================================================================================================
class facts
    settingDefinitions : mapM{string Key, setting Setting} := mapM_redBlack_CAS::new().

%=====================================================================================================
% Register settings: Check that Keys are defined in DB, and apply the values from DB to the modules
%=====================================================================================================
clauses
    register(ODBCConnection, SettingsDefinition) :-
        foreach setting(Key, Def, Layout) in SettingsDefinition do
            settingDefinitions:insert(tuple(Key, setting(Key, Def, Layout))),
            checkDBForKeyValue(ODBCConnection, Key, getSettingDefault(Def)),
            applyStoredValue(ODBCConnection, Key, getKeyValue(Key), Def)
        end foreach.

%=====================================================================================================
% Apply a stored value during startup.
%
% register runs from wwInitialization, so an exception out of applySetting terminates the process
% before the server ever listens. A persisted value can fall out of range with nobody editing it -
% lowering a max in code is enough - so the stored value is clamped into range and retried, then
% falls back to the setting's own default. The GUI path (setKeyValue) still raises: there a rejected
% value has a caller to report to.
%
% The old code expected applySetting to return some(Error) here, but every clause returns none and
% the validators throw instead, so the log branch was unreachable.
%=====================================================================================================
class predicates
    applyStoredValue : (odbcConnection ODBCConnection, string Key, string Value, settingDef Def).
clauses
    applyStoredValue(ODBCConnection, Key, Value, Def) :-
        if tryApplyValue(ODBCConnection, Value, Def) then
            succeed
        elseif Clamped = clampToRange(Def, Value) and Clamped <> Value and tryApplyValue(ODBCConnection, Clamped, Def) then
            log::writef(log::warn, "Setting '%s' value '%s' is out of range - clamped to '%s'", Key, maskIfSensitive(Key, Value), Clamped)
        elseif Default = getSettingDefault(Def) and Default <> Value and tryApplyValue(ODBCConnection, Default, Def) then
            log::writef(log::warn, "Setting '%s' value '%s' is invalid - using default '%s'", Key, maskIfSensitive(Key, Value), Default)
        else
            log::writef(log::error, "Setting '%s' value '%s' could not be applied - module keeps its built-in value", Key,
                maskIfSensitive(Key, Value))
        end if.

class predicates
    tryApplyValue : (odbcConnection ODBCConnection, string Value, settingDef Def) determ.
clauses
    tryApplyValue(ODBCConnection, Value, Def) :-
        try
            none = applySetting(ODBCConnection, Value, Def)
        catch _TraceId do
            fail
        end try.

%=====================================================================================================
% Pull a numeric value inside the min/max the setting declares. Anything else is returned unchanged:
% a custom validate() rule cannot be clamped, only rejected.
%=====================================================================================================
class predicates
    clampToRange : (settingDef Def, string Value) -> string Clamped.
clauses
    clampToRange(int(Defs), Value) = toString(clampInteger(Defs, V)) :-
        V = tryToTerm(integer, Value),
        !.

    clampToRange(unsignedInt(Defs), Value) = toString(clampUnsigned(Defs, V)) :-
        V = tryToTerm(unsigned, Value),
        !.

    clampToRange(real(Defs), Value) = toString(clampReal(Defs, V)) :-
        V = tryToTerm(real, Value),
        !.

    clampToRange(_, Value) = Value.

class predicates
    clampInteger : (integerDef* Defs, integer Value) -> integer.
clauses
    clampInteger([], V) = V.
    clampInteger([min(Min) | T], V) =
            clampInteger(T,
                if V < Min then
                    Min
                else
                    V
                end if) :-
        !.
    clampInteger([max(Max) | T], V) =
            clampInteger(T,
                if V > Max then
                    Max
                else
                    V
                end if) :-
        !.
    clampInteger([_ | T], V) = clampInteger(T, V).

class predicates
    clampUnsigned : (unsignedDef* Defs, unsigned Value) -> unsigned.
clauses
    clampUnsigned([], V) = V.
    clampUnsigned([min(Min) | T], V) =
            clampUnsigned(T,
                if V < Min then
                    Min
                else
                    V
                end if) :-
        !.
    clampUnsigned([max(Max) | T], V) =
            clampUnsigned(T,
                if V > Max then
                    Max
                else
                    V
                end if) :-
        !.
    clampUnsigned([_ | T], V) = clampUnsigned(T, V).

class predicates
    clampReal : (realDef* Defs, real Value) -> real.
clauses
    clampReal([], V) = V.
    clampReal([min(Min) | T], V) =
            clampReal(T,
                if V < Min then
                    Min
                else
                    V
                end if) :-
        !.
    clampReal([max(Max) | T], V) =
            clampReal(T,
                if V > Max then
                    Max
                else
                    V
                end if) :-
        !.
    clampReal([_ | T], V) = clampReal(T, V).

constants
    sql_MSSQLStatement = "if not exists (select * from wwAppSettings where name=?) insert into wwAppSettings(name, JSONValue) values(?,?)".
    sql_MSSQLStatementSystemVersioned =
        "if not exists (select * from wwAppSettings where name=?) insert into wwAppSettings(name, JSONValue, SysUser) values(?,?,?)".
    sql_OracleSQLStatement =
        "insert into wwAppSettings (name, JSONValue) select ?,? from dual where not exists(select * from wwAppSettings where (name=?))".
    sql_PostgreSQLStatement =
        "INSERT INTO wwAppSettings (name, JSONValue) SELECT ?, ? WHERE NOT EXISTS (SELECT 1 FROM wwAppSettings WHERE name = ?);".

class predicates
    checkDBForKeyValue : (odbcConnection ODBCConnection, string Key, string Value).
clauses
    checkDBForKeyValue(ODBCConnection, Key, Value) :-
        if not(_Value = settingValuesCache:tryGet(Key)) then
            transaction(ODBCConnection,
                {  :-
                    SQLServerType = getServerType(ODBCConnection),
                    if SQLServerType = ms_sql then
                        if dataSources::isSysUserExists(ODBCConnection, "wwAppSettings") then
                            ODBCConnection:execCommand(sql_MSSQLStatementSystemVersioned,
                                [string(Key), string(Key), string(Value), integer(userStore::systemUser)])
                        else
                            ODBCConnection:execCommand(sql_MSSQLStatement, [string(Key), string(Key), string(Value)])
                        end if
                    elseif SQLServerType = oracle then
                        Value1 = if "" = Value then " " else Value end if,
                        ODBCConnection:execCommand(sql_OracleSQLStatement, [string(Key), string(Value1), string(Key)])
                    else
                        ODBCConnection:execCommand(sql_PostgreSQLStatement, [string(Key), string(Value), string(Key)])
                    end if
                }),
            settingValuesCache:set(Key, tuple(Value, "", ""))
        end if.

%=====================================================================================================
% Get value
%=====================================================================================================
clauses
    getKeyValue(Key) = Result :-
        tuple(Value, _, EnvVarValue) = settingValuesCache:tryGet(Key),
        Result = if EnvVarValue = "" then Value else EnvVarValue end if
        orelse
        serviceException::internalError("AppSettings; unknown Key: ", Key).

%========================================F=============================================================
% getKeyValues
%=====================================================================================================
clauses
    getKeyValues(InputKeyList) = KeyValues :-
        KeyList = if InputKeyList = [] then settingValuesCache:keyList else InputKeyList end if,
        KeyValues =
            [ tuple(Key, FinalValue, EnvVarName) ||
                Key in KeyList,
                if tuple(Value, EnvVarName, EnvVarValue) = settingValuesCache:tryGet(Key) then
                    FinalValue = if EnvVarValue = "" then Value else EnvVarValue end if
                else
                    serviceException::internalError("getKeyValues: unknown key: ", Key)
                end if
            ].

%=====================================================================================================
% Import application settings
%=====================================================================================================
clauses
    import(ODBCConnection, AppSettingsList, 1, UserID) = Messages :-
        !,
        Messages = setM_redBlack::new(),
        foreach tuple(Key, Value, EnvVarValue) in AppSettingsList do
            if _Value = settingValuesCache:tryGet(Key) then
                if Key = "theme/default" then
                    tuple(NewValue, IsSuccess) = convertThemesForImport(ODBCConnection, Value, Messages)
                elseif Key in ["workspace/default", "workspace/documentation", "workspace/myprofile"] then
                    tuple(NewValue, IsSuccess) = convertWSForImport(ODBCConnection, Key, Value, Messages)
                elseif Key = "workspace/mobile_single" then
                    tuple(NewValue, IsSuccess) = convertWSMobileForImport(ODBCConnection, Value, Messages)
                elseif Key = "custommenu/default" then
                    tuple(NewValue, IsSuccess) = convertCustomMenuForImport(ODBCConnection, Value, Messages)
                else
                    try
                        O = jsonObject::fromString(Value),
                        if _WS = O:tryGet_object("workspace") or _WS = O:tryGet_object("workspaceOrder") or _WS = O:tryGet_object("main") then
                            tuple(NewValue, IsSuccess) = convertWSForImport(ODBCConnection, Key, Value, Messages)
                        else
                            tuple(NewValue, IsSuccess) = tuple(Value, true)
                        end if
                    catch _ do
                        tuple(NewValue, IsSuccess) = tuple(Value, true)
                    end try
                end if,
                if IsSuccess = true then
                    Result = setKeyValue(ODBCConnection, Key, NewValue, some(EnvVarValue), UserID),
                    Messages:insert(tuple(false, Result:isSome() otherwise string::format("Application setting '%s' imported", Key)))
                end if
            end if
        end foreach.

    import(_ODBCConnection, _AppSettingsList, _, _) = setM_redBlack::new().

%=====================================================================================================
% setKeyValue
%=====================================================================================================
constants
    sql_UpdateSetting = "UPDATE wwAppSettings SET JSONValue=? WHERE name = ?".
    sql_UpdateSettingSystemVersioned = "UPDATE wwAppSettings SET JSONValue=?, SysUser=? WHERE name = ?".
    sql_UpdateSettingEx = "UPDATE wwAppSettings SET JSONValue=?, EnvVarName=? WHERE name = ?".
    sql_UpdateSettingSystemVersionedEx = "UPDATE wwAppSettings SET JSONValue=?, EnvVarName=?, SysUser=? WHERE name = ?".

clauses
    setKeyValue(ODBCConnection, Key, Value, EnvVarValue, CurrentUser) = Error :-
        if setting(_, SettingsDefinition, _) = settingDefinitions:tryGet(Key) then
            checkValueParses(Key, Value, SettingsDefinition),
            Error = applySetting(ODBCConnection, Value, SettingsDefinition),
            if none = Error then
                Value1 = if "" = Value then " " else Value end if,
                Value2 =
                    if SettingsDefinition = str(SettingDefList) and encrypt(true) in SettingDefList then
                        toString(cryptography::encryptWithSecret(secret, toBinary(Value1)))
                    else
                        Value1
                    end if,
                if dataSources::isSysUserExists(ODBCConnection, "wwAppSettings") then
                    ExistingUser = if CurrentUser = userStore::systemUser then userStore::user_administrator else CurrentUser end if,
                    if EnvVarValue = some(V) then
                        ODBCConnection:execCommand(sql_UpdateSettingSystemVersionedEx,
                            [string(Value2), string(V), integer(ExistingUser), string(Key)])
                    else
                        ODBCConnection:execCommand(sql_UpdateSettingSystemVersioned, [string(Value2), integer(ExistingUser), string(Key)])
                    end if
                elseif EnvVarValue = some(V) then
                    ODBCConnection:execCommand(sql_UpdateSettingEx, [string(Value2), string(V), string(Key)])
                else
                    ODBCConnection:execCommand(sql_UpdateSetting, [string(Value2), string(Key)])
                end if,
                tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwAppSettings),
                % The value that goes into the cache, never the plaintext for a credential setting. The
                % DB still gets Value2, which is the encrypted form for an encrypt(true) setting.
                CacheValue = maskIfSensitive(Key, Value),
                % Resolve EnvVarValue
                if EnvVarValue = core::none then
                    if tuple(_, EnvVarName, EnvVarOldValue) = settingValuesCache:tryGet(Key) then
                        settingValuesCache:set(Key, tuple(CacheValue, EnvVarName, EnvVarOldValue)),
                        % Masked again because getKeyValue prefers the environment variable's value when
                        % one is bound, which would otherwise put that value in the cache in the clear.
                        ValueFinal = maskIfSensitive(Key, getKeyValue(Key)),
                        settingValuesCache:set(Key, tuple(ValueFinal, EnvVarName, EnvVarOldValue))
                    end if
                elseif tuple(_, EnvVarName, _) = settingValuesCache:tryGet(Key) and EnvVarValue = some(NewEnvVarValue) then
                    settingValuesCache:set(Key, tuple(CacheValue, EnvVarName, NewEnvVarValue)),
                    ValueFinal = maskIfSensitive(Key, getKeyValue(Key)),
                    settingValuesCache:set(Key, tuple(ValueFinal, EnvVarName, NewEnvVarValue))
                end if
            end if
        else
            Error = some(string::format("Setting '%s' not supported in current version of backend", Key))
        end if.

%=====================================================================================================
% convertWSForExport
% Convert WS IDs to WS Names
% {"main":"8","workspace":{"8":true,"10":true,"9":true}} ->
% {"main":"Administration","workspace":{"Administration":true,"Aircraft Utilization":true,"Aircraft Utilization as bubles":true}}
%=====================================================================================================
clauses
    convertWSForExport(ODBCConnection, Key, Value, Object) :-
        try
            WS = jsonObject::fromString(Value),
            if WSMainID = WS:tryGet_string("main") and WSMainName = wsManager::tryGetNameByID(ODBCConnection, toTerm(WSMainID)) then
                WS:set_string("main", WSMainName)
            end if,
            if o(WorkspaceObj) = WS:tryGet("workspace") then
                foreach WSID in WorkspaceObj:keyList do
                    if WSName = wsManager::tryGetNameByID(ODBCConnection, toTerm(WSID)) then
                        WorkspaceObj:set_boolean(WSName, WorkspaceObj:get_boolean(WSID)),
                        WorkspaceObj:removeKey(WSID)
                    end if
                end foreach,
                WS:set_object("workspace", WorkspaceObj)
            end if,
            if o(WorkspaceOrderObj) = WS:tryGet("workspaceOrder") then
                foreach WSID in WorkspaceOrderObj:keyList do
                    if WSName = wsManager::tryGetNameByID(ODBCConnection, toTerm(WSID)) then
                        WorkspaceOrderObj:set_integer(WSName, WorkspaceOrderObj:get_integer(WSID)),
                        WorkspaceOrderObj:removeKey(WSID)
                    end if
                end foreach,
                WS:set_object("workspaceOrder", WorkspaceOrderObj)
            end if,
            Object:set_object(Key, WS)
        catch _ do
            Object:set_string(Key, Value)
        end try.

clauses
    convertWSMobileForExport(ODBCConnection, Key, Value, Object) :-
        try
            if WSName = wsManager::tryGetNameByID(ODBCConnection, toTerm(Value)) then
                Object:set_string(Key, WSName)
            else
                Object:set_string(Key, Value)
            end if
        catch _ do
            Object:set_string(Key, Value)
        end try.

%=====================================================================================================
% convertThemesForExport
% Convert Theme IDs to Theme Names
% {"_custom":{},"_keys":[2,1]} -> {"_custom":{},"_keys":["White", "Black"]}
%=====================================================================================================
clauses
    convertThemesForExport(ODBCConnection, Key, Value, Object) :-
        try
            Themes = jsonObject::fromString(Value),
            IDList = Themes:tryGet("_keys") otherwise a([]),
            if a(ThemeIDList) = IDList then
                ThemeNameList =
                    [ s(ThemeName) ||
                        r(ThemeID) in ThemeIDList,
                        ThemeName = themeManager::tryGetNameByID(ODBCConnection, math::round(ThemeID))
                    ],
                Themes:removeKey("_keys"),
                Themes:set_array("_keys", ThemeNameList)
            end if,
            Object:set_object(Key, Themes)
        catch _ do
            Object:set_string(Key, Value)
        end try.

%=====================================================================================================
% convertThemesForExport
% Convert Dir IDs to Dir Names, WS IDs to WS Names
%=====================================================================================================
clauses
    convertCustomMenuForExport(ODBCConnection, Key, Value, Object) :-
        try
            Menu = jsonObject::fromString(Value),
            MenuItems = Menu:get_array("menu"),
            NewMenuItems =
                [ o(MenuItem) ||
                    o(MenuItem) in MenuItems,
                    Type = MenuItem:get_string("type"),
                    if Type in ["dirBrowser", "folderws", "ws"] then
                        RefID = MenuItem:get_integer("refId"),
                        if "ws" = Type then
                            WSName = wsManager::tryGetNameByID(ODBCConnection, RefID),
                            MenuItem:set_string("refId", WSName)
                        else
                            DirID = math::floor(RefID),
                            dirManager::doesExist(ODBCConnection, DirID),
                            DirPath = dirManager::getPathAsString(ODBCConnection, DirID),
                            MenuItem:set_string("refId", DirPath)
                        end if
                    end if
                ],
            Menu:set_array("menu", NewMenuItems),
            Object:set_object(Key, Menu)
        catch _ do
            Object:set_string(Key, Value)
        end try.

%=====================================================================================================
% convertWSForImport
% Convert WS names to WS IDs
% {"main":"Administration","workspace":{"Administration":true,"Aircraft Utilization":true,"Aircraft Utilization as bubles":true}} ->
% {"main":"8","workspace":{"8":true,"10":true,"9":true}}
%=====================================================================================================
class predicates
    convertWSForImport : (odbcConnection ODBCConnection, string Key, string OldValue, setM{tuple{boolean IsError, string Error}} ErrorList)
        -> tuple{string NewValue, boolean IsSuccess}.
clauses
    convertWSForImport(ODBCConnection, Key, OldValue, ErrorList) = tuple(NewValue, IsSuccess:value) :-
        IsSuccess = varM::new(true),
        try
            WS = jsonObject::fromString(OldValue),
            if WSName = WS:tryGet_string("main") then
                if WSName >< "" and WSName >< "null" then
                    if WSMainID = wsManager::tryGetWSIDByName(ODBCConnection, WSName) then
                        WS:set_string("main", toString(WSMainID))
                    else
                        WS:set_string("main", "null"),
                        ErrorList:insert(tuple(true, string::format("Could not import '%s' workspace", WSName)))
                    end if
                end if
            end if,
            if o(WorkspaceObj) = WS:tryGet("workspace") then
                foreach WSName1 in WorkspaceObj:keyList do
                    if WSName1 >< "" and WSName1 >< "null" then
                        if WSID = wsManager::tryGetWSIDByName(ODBCConnection, WSName1) then
                            WorkspaceObj:set_boolean(toString(WSID), WorkspaceObj:get_boolean(WSName1))
                        else
                            ErrorList:insert(
                                tuple(false,
                                    string::format("Warning: Could not import '%s' application settings. Workspace %s does not exist.", Key, WSName1))),
                            IsSuccess:value := false
                        end if,
                        WorkspaceObj:removeKey(WSName1)
                    end if
                end foreach,
                WS:set_object("workspace", WorkspaceObj)
            end if,
            if IsSuccess:value = true then
                if o(WorkspaceOrderObj) = WS:tryGet("workspaceOrder") then
                    foreach WSName1 in WorkspaceOrderObj:keyList do
                        if WSName1 >< "" and WSName1 >< "null" then
                            if WSID = wsManager::tryGetWSIDByName(ODBCConnection, WSName1) then
                                WorkspaceOrderObj:set_integer(toString(WSID), WorkspaceOrderObj:get_integer(WSName1))
                            end if,
                            WorkspaceOrderObj:removeKey(WSName1)
                        end if
                    end foreach,
                    WS:set_object("workspaceOrder", WorkspaceOrderObj)
                end if
            end if,
            NewValue = WS:asString()
        catch _ do
            NewValue = OldValue
        end try.

class predicates
    convertWSMobileForImport : (odbcConnection ODBCConnection, string OldValue, setM{tuple{boolean IsError, string Error}} ErrorList)
        -> tuple{string NewValue, boolean IsSuccess}.
clauses
    convertWSMobileForImport(ODBCConnection, OldValue, ErrorList) = tuple(NewValue, IsSuccess:value) :-
        IsSuccess = varM::new(true),
        if WSID = wsManager::tryGetWSIDByName(ODBCConnection, OldValue) then
            NewValue = toString(WSID)
        else
            ErrorList:insert(
                tuple(false,
                    string::format("Warning: Could not import 'workspace/mobile_single' application settings. Workspace %s does not exist.", OldValue))),
            NewValue = OldValue,
            IsSuccess:value := false
        end if.

%=====================================================================================================
% convertThemesForImport
% Convert Theme names to Theme IDs
% {"_custom":{},"_keys":["White", "Black"]} -> {"_custom":{},"_keys":[2,1]}
%=====================================================================================================
class predicates
    convertThemesForImport : (odbcConnection ODBCConnection, string OldValue, setM{tuple{boolean IsError, string Error}} ErrorList)
        -> tuple{string NewValue, boolean IsSuccess}.
clauses
    convertThemesForImport(ODBCConnection, OldValue, Messages) = tuple(NewValue, IsSuccess:value) :-
        IsSuccess = varM::new(true),
        try
            Themes = jsonObject::fromString(OldValue),
            NameList = Themes:tryGet("_keys") otherwise a([]),
            if a(ThemeNameList) = NameList then
                ThemeIDList =
                    [ r(ThemeID) ||
                        s(ThemeName) in ThemeNameList,
                        if ThemeID = themeManager::tryGetIDByName(ODBCConnection, ThemeName) then
                        else
                            IsSuccess:value := false,
                            Messages:insert(
                                tuple(false,
                                    string::format("Warning: Could not import 'theme/default' application settings. Theme %s does not exist.",
                                        ThemeName))),
                            fail
                        end if
                    ],
                Themes:removeKey("_keys"),
                Themes:set_array("_keys", ThemeIDList),
                NewValue = Themes:asString()
            else
                NewValue = OldValue
            end if
        catch _ do
            NewValue = OldValue
        end try.

%=====================================================================================================
% convertCustomMenuForImport
% Convert Dir names to Dir IDs, WS names to WS IDs
%=====================================================================================================
class predicates
    convertCustomMenuForImport : (odbcConnection ODBCConnection, string OldValue, setM{tuple{boolean IsError, string Error}} ErrorList)
        -> tuple{string NewValue, boolean IsSuccess}.
clauses
    convertCustomMenuForImport(ODBCConnection, OldValue, Messages) = tuple(NewValue, true) :-
        try
            Menu = jsonObject::fromString(OldValue),
            MenuItems = Menu:get_array("menu"),
            NewMenuItems =
                [ o(MenuItem) ||
                    o(MenuItem) in MenuItems,
                    Type = MenuItem:get_string("type"),
                    if Type in ["dirBrowser", "folderws", "ws"] then
                        s(RefID) = MenuItem:tryGet("refId"),
                        if "ws" = Type then
                            if WSID = wsManager::tryGetWSIDByName(ODBCConnection, RefID) then
                                MenuItem:set_integer("refId", WSID)
                            else
                                Messages:insert(
                                    tuple(true,
                                        string::format("Could not import 'custommenu/default' application settings. Workspace %s does not exist",
                                            RefID))),
                                fail
                            end if
                        else
                            DirListTemp = string::split_delimiter(RefID, "\\"),
                            DirList = list::remove(DirListTemp, ""),
                            if DirID = dirManager::tryGetDirByPath(ODBCConnection, 1, DirList) then
                                MenuItem:set_integer("refId", DirID)
                            else
                                Messages:insert(
                                    tuple(true,
                                        string::format("Could not import 'custommenu/default' application settings. Dir path %s does not exist",
                                            RefID))),
                                fail
                            end if
                        end if
                    end if
                ],
            Menu:set_array("menu", NewMenuItems),
            NewValue = Menu:asString()
        catch _ do
            NewValue = OldValue
        end try.

%=====================================================================================================
% Reject a value that cannot even be converted to the setting's type, naming the key and the expected
% type.
%
% This has to happen before applySetting, because for int/unsignedInt/real that predicate evaluates
% toTerm(Value) as an argument to its validator - so a non-numeric value threw out of the conversion
% before any validator ran, and reached the client as an exception with an EMPTY message, naming neither
% the key nor the reason. Checking here rather than catching around applySetting leaves the validators'
% own messages intact: an out-of-range value still reports its actual range.
%
% bool needs nothing: validateBool runs before its toTerm and already says "Boolean values must be
% 'true' or 'false'". The remaining setting types take the string as-is.
%
% The value is masked in the message so that a rejected credential is not echoed back to the caller.
%=====================================================================================================
class predicates
    typeError : (string Key, string Value, string Expected) erroneous.
clauses
    typeError(Key, Value, Expected) :-
        serviceException::frontendErrorf("Setting '%s' expects %s, but got '%s'", Key, Expected, maskIfSensitive(Key, Value)).

class predicates
    checkValueParses : (string Key, string Value, settingDef SettingDef).
clauses
    checkValueParses(Key, Value, int(_)) :-
        !,
        if not(_ = tryToTerm(integer, Value)) then
            typeError(Key, Value, "a whole number")
        end if.

    checkValueParses(Key, Value, unsignedInt(_)) :-
        !,
        if not(_ = tryToTerm(unsigned, Value)) then
            typeError(Key, Value, "a non-negative whole number")
        end if.

    checkValueParses(Key, Value, real(_)) :-
        !,
        if not(_ = tryToTerm(real, Value)) then
            typeError(Key, Value, "a number")
        end if.

    checkValueParses(_, _, _).

%=====================================================================================================
% Called when app settings are changed from GUI
%=====================================================================================================
class predicates
    applySetting : (odbcConnection ODBCConection, string Value, settingDef SettingDef) -> optional{string Error}.
clauses
    applySetting(ODBCConection, Value, int(Args)) = none :-
        validateInt(ODBCConection, Args, toTerm(Value)),
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, toterm(Value))
        end if.

    applySetting(ODBCConection, Value, unsignedInt(Args)) = none :-
        validateUnsigned(ODBCConection, Args, toTerm(Value)),
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, toterm(Value))
        end if.

    applySetting(ODBCConection, Value, real(Args)) = none :-
        validateReal(ODBCConection, Args, toTerm(Value)),
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, toTerm(Value))
        end if.

    applySetting(ODBCConection, Value, str(Args)) = none :-
        validateStr(ODBCConection, Args, Value),
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, bool(Args)) = none :-
        validateBool(ODBCConection, Args, Value),
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, toterm(Value))
        end if.

    applySetting(ODBCConection, Value, select(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, theme(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, workspace(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, edit(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, timeZone(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(ODBCConection, Value, customMenu(Args)) = none :-
        if apply(ApplyPred) in Args then
            ApplyPred(ODBCConection, Value)
        end if.

    applySetting(_ODBCConection, Value, multiField(_, _, _, ValidateAndApplyFunc)) = Error :-
        Error = ValidateAndApplyFunc(Value, isService).

    applySetting(_ODBCConection, _Value, button(_)) = none.

%=====================================================================================================
% Called when app settings are changed in another Proces
%
% Reached from checkCounters on an ordinary JSON-RPC call, and from onImportFailure - neither has a
% caller that wants a settings exception, so this reapplies through applyStoredValue for the same
% clamp-and-log treatment startup gets.
%=====================================================================================================
class predicates
    onSettingsChangedInOtherProcess : (odbcConnection).
clauses
    onSettingsChangedInOtherProcess(ODBCConnection) :-
        settingValuesCache:clear(),
        readCacheFromDB(ODBCConnection),
        foreach tuple(Key, setting(_, Definition, _)) in settingDefinitions do
            applyStoredValue(ODBCConnection, Key, getKeyValue(Key), Definition)
        end foreach.

%=====================================================================================================
% Validate a Value passed from Frontend; it is supposed that frontend also validate the values, so it is a FrontEnd error if invalid values are detected
%=====================================================================================================
constants
    maxLengthFormat = "(the value length must be less than or equal to %)".
    minValueFormat = "(the value must be greater than or equal to %)".
    maxValueFormat = "(the value must be less than or equal to %)".

class predicates
    validateInt : (odbcConnection, integerDef* Defs, integer Value).
    validateUnsigned : (odbcConnection, unsignedDef* Defs, unsigned Value).
    validateReal : (odbcConnection, realDef* Defs, real Value).
    validateStr : (odbcConnection, stringDef* Defs, string Value).
    validateBool : (odbcConnection, booleanDef* Defs, string Value).

clauses
    validateInt(ODBCConnection, Defs, Value) :-
        foreach Def in Defs do
            if Def = min(Min) and Value < Min then
                serviceException::frontendErrorF(minValueFormat, Min)
            elseif Def = max(Max) and Value > Max then
                serviceException::frontendErrorF(maxValueFormat, Max)
            elseif Def = validate(ValidationFunc) then
                ValidationFunc(ODBCConnection, Value)
            end if
        end foreach.

clauses
    validateUnsigned(ODBCConnection, Defs, Value) :-
        foreach Def in Defs do
            if Def = min(Min) and Value < Min then
                serviceException::frontendErrorF(minValueFormat, Min)
            elseif Def = max(Max) and Value > Max then
                serviceException::frontendErrorF(maxValueFormat, Max)
            elseif Def = validate(ValidationFunc) then
                ValidationFunc(ODBCConnection, Value)
            end if
        end foreach.

clauses
    validateReal(ODBCConnection, Defs, Value) :-
        foreach Def in Defs do
            if Def = min(Min) and Value < Min then
                serviceException::frontendErrorF(minValueFormat, Min)
            elseif Def = max(Max) and Value > Max then
                serviceException::frontendErrorF(maxValueFormat, Max)
            elseif Def = validate(ValidationFunc) then
                ValidationFunc(ODBCConnection, Value)
            end if
        end foreach.

clauses
    validateStr(ODBCConnection, Defs, Value) :-
        foreach Def in Defs do
            if Def = maxlength(MaxLen) and string::length(Value) > MaxLen then
                serviceException::frontendErrorF(maxLengthFormat, MaxLen)
            elseif Def = memberof(List) and not(Value in List) then
                serviceException::frontendErrorF("Value not member of required list ")
            elseif Def = validate(ValidationFunc) then
                ValidationFunc(ODBCConnection, Value)
            end if
        end foreach.

clauses
    validateBool(_ODBCConnection, _Defs, Value) :-
        string::toLowerCase(Value) in ["true", "false"]
        orelse
        serviceException::frontendErrorF("Boolean values must be 'true' or 'false'").

%=====================================================================================================
% get Default Value from a settings definition
%=====================================================================================================
class predicates
    getSettingDefault : (settingDef Def) -> string Value.
clauses
    getSettingDefault(int(Defs)) = toString(Def) :-
        default(Def) in Defs,
        !.

    getSettingDefault(unsignedInt(Defs)) = toString(Def) :-
        default(Def) in Defs,
        !.

    getSettingDefault(real(Defs)) = toString(Def) :-
        default(Def) in Defs,
        !.

    getSettingDefault(bool(Defs)) = toString(Def) :-
        default(Def) in Defs,
        !.

    getSettingDefault(bool(_Defs)) = "true" :-
        !.

    getSettingDefault(str(Defs)) = Def :-
        default(Def) in Defs,
        !.

    getSettingDefault(workspace(_Args)) = "" :-
        !.

    getSettingDefault(timeZone(Defs)) = Def :-
        default(Def) in Defs,
        !.

    getSettingDefault(multiField(_, _, Def, _)) = Def :-
        !.

    getSettingDefault(customMenu(Defs)) = Def :-
        default(Def) in Defs,
        !.

    getSettingDefault(button(Defs)) = Def :-
        default(Def) in Defs,
        !.

    getSettingDefault(_) = "null".

%=====================================================================================================
%=====================================================================================================
% Get GUI decription
%=====================================================================================================
%=====================================================================================================
domains
    validator =
        null;
        validator(string Module, string Path, string* Arguments).
    fieldType = oneline; null.
    settingType = null; int; unsignedInt; real; str; bool; select; theme; workspace; edit; timeZone; customMenu; button.
    options = optlist(string Key, string* Parameters).

clauses
    getGUIDescription() = Obj:asString() :-
        Obj = jsonObject::fromString(@!{"fields":{},"sections":[]}!),
        FieldsObj = Obj:get_object("fields"),
        foreach tuple(_, setting(Key, Def, Layout)) in settingDefinitions do
            FieldType = getFieldType(Layout),
            addField(Key, Obj, FieldsObj, Def, FieldType),
            addSection(Key, Obj, Layout)
        end foreach.

class predicates
    getFieldType : (layout Layout) -> fieldType.
clauses
    % help is transparent here: the wrapped element decides the field type.
    getFieldType(layout(Key, Title, help(Element, _))) = getFieldType(layout(Key, Title, Element)) :-
        !.
    getFieldType(layout(_, _, onelineelem(_))) = oneline :-
        !.
    getFieldType(layout(_, _, inlineelem(_, _, _))) = oneline :-
        !.
    getFieldType(_) = null.

class predicates
    addField : (string Key, jsonObject JSONObj, jsonObject FieldsObj, settingDef Def, fieldType FieldType).
clauses
    addField(Key, Obj, FieldsObj, multifield(SettingDefs, SettingLayouts, _, _), _FieldType) :-
        if list::length(SettingDefs) <> list::length(SettingLayouts) then
            serviceException::userErrorf("Multifield definition Key='%' invalid. Number of setting definitions and layouts are different", Key)
        end if,
        FieldObj = jsonObject::new(),
        FieldObj:set_string("id", Key),
        FieldObj:set_string("module", "_common/platform/ts/MultiField"),
        % REVISIT: what options are these?
        %_OptionsObject = setOptionsObject(null, "", []),
        %FieldObj:set_object("options", OptionsObject),
        %_DefaultOptionsObj = setOptionsObject(null, "", []),
        %FieldObj:set_object("_default", DefaultOptionsObj),
        DirectOptionsObject = setElementsObject(SettingLayouts),
        FieldsDict = setFieldsDictObject(SettingDefs, SettingLayouts),
        DirectOptionsObject:set_object("fieldsDict", FieldsDict),
        FieldObj:set_object("directOptions", DirectOptionsObject),
        FieldsObj:set_object(Key, FieldObj),
        Obj:set_object("fields", FieldsObj),
        !.

    addField(Key, Obj, FieldsObj, SettingDef, FieldType) :-
        getSettingParams(SettingDef, Type, Default, Module, Options, Validators),
        FieldObj = setSimpleField(Key, Type, Default, Module, Options, Validators, FieldType),
        FieldsObj:set_object(Key, FieldObj),
        Obj:set_object("fields", FieldsObj).

class predicates
    getSettingParams : (settingDef SettingDef, settingType Type [out], string Default [out], string Module [out], options* Options [out],
        validator* Validators [out]).
clauses
    getSettingParams(SettingDef, getSettingType(SettingDef), getSettingDefault(SettingDef), getSettingModule(SettingDef),
            getSettingOptions(SettingDef), getSettingValidator(SettingDef)).

%=====================================================================================================
% Utility: Get module
%=====================================================================================================
class predicates
    getSettingModule : (settingDef Def) -> string Value.
clauses
    getSettingModule(int(_)) = "_common/platform/ts/NumberField".
    getSettingModule(unsignedInt(_)) = "_common/platform/ts/NumberField".
    getSettingModule(real(_)) = "_common/platform/ts/NumberField".
    getSettingModule(bool(_)) = "_common/platform/ts/BooleanField".
    getSettingModule(str(_)) = "_common/platform/ts/StringField".
    getSettingModule(select(_)) = "_common/platform/ts/SelectField".
    getSettingModule(theme(_)) = "_common/platform/ts/ThemesListField".
    getSettingModule(workspace(_)) = "_common/platform/ts/FolderSelectField".
    getSettingModule(edit(_)) = "_common/platform/ts/HtmlEditField".
    getSettingModule(timeZone(_)) = "_common/platform/ts/TimeZonesListField".
    getSettingModule(customMenu(_)) = "_common/platform/ts/CustomMenu".
    getSettingModule(multiField(_, _, _, _)) = "_common/platform/ts/MultiField".
    getSettingModule(button(_)) = "_common/platform/ts/ButtonField".

%=====================================================================================================
% Get Field type
%=====================================================================================================
class predicates
    getSettingType : (settingDef Def) -> settingType Key.
clauses
    getSettingType(int(_)) = int.
    getSettingType(unsignedInt(_)) = unsignedInt.
    getSettingType(real(_)) = real.
    getSettingType(str(_)) = str.
    getSettingType(bool(_)) = bool.
    getSettingType(select(_)) = select.
    getSettingType(theme(_)) = theme.
    getSettingType(workspace(_)) = workspace.
    getSettingType(edit(_)) = edit.
    getSettingType(timeZone(_)) = timeZone.
    getSettingType(customMenu(_)) = customMenu.
    getSettingType(multiField(_, _, _, _)) = null.
    getSettingType(button(_)) = button.

%=====================================================================================================
% Get Options
%=====================================================================================================
class predicates
    getSettingOptions : (settingDef Def) -> options* Options.
clauses
    getSettingOptions(select(Defs)) = Options:value :-
        Options = varM{options*}::new([]),
        foreach Def in Defs do
            if Def = optlist(Key, Params) then
                Options:value := list::append(Options:value, [optlist(Key, Params)])
            end if
        end foreach,
        !.

    getSettingOptions(edit(Defs)) = Options:value :-
        Options = varM{options*}::new([]),
        foreach Def in Defs do
            if Def = optlist(Key, Params) then
                Options:value := list::append(Options:value, [optlist(Key, Params)])
            end if
        end foreach,
        !.

    getSettingOptions(theme(Defs)) = Options:value :-
        Options = varM{options*}::new([]),
        foreach Def in Defs do
            if Def = optlist(Key, Params) then
                Options:value := list::append(Options:value, [optlist(Key, Params)])
            end if
        end foreach,
        !.

    getSettingOptions(str(Defs)) = Options:value :-
        Options = varM{options*}::new([]),
        foreach Def in Defs do
            if Def = password(true) then
                Options:value := list::append(Options:value, [optlist("password", ["true"])])
            end if
        end foreach,
        !.

    getSettingOptions(_) = [].

%=====================================================================================================
% Get Validators
%=====================================================================================================
class predicates
    getSettingValidator : (settingDef Def) -> validator* Validators.
clauses
    getSettingValidator(multiField(_, _, _, _)) = [] :-
        !.

    getSettingValidator(int(Defs)) = Result :-
        !,
        FromStr = varM{string}::new(""),
        ToStr = varM{string}::new(""),
        foreach Def in Defs do
            if Def = min(From) then
                FromStr:value := toString(From)
            elseif Def = max(To) then
                ToStr:value := toString(To)
            end if
        end foreach,
        Result = if FromStr:value <> "" and ToStr:value <> "" then [validator("main", "number.range", [FromStr:value, ToStr:value])] else [] end if.

    getSettingValidator(unsignedInt(Defs)) = Result :-
        !,
        FromStr = varM{string}::new(""),
        ToStr = varM{string}::new(""),
        foreach Def in Defs do
            if Def = min(From) then
                FromStr:value := toString(From)
            elseif Def = max(To) then
                ToStr:value := toString(To)
            end if
        end foreach,
        Result = if FromStr:value <> "" and ToStr:value <> "" then [validator("main", "number.range", [FromStr:value, ToStr:value])] else [] end if.

    getSettingValidator(real(Defs)) = Result :-
        !,
        FromStr = varM{string}::new(""),
        ToStr = varM{string}::new(""),
        foreach Def in Defs do
            if Def = min(From) then
                FromStr:value := toString(From)
            elseif Def = max(To) then
                ToStr:value := toString(To)
            end if
        end foreach,
        Result = if FromStr:value <> "" and ToStr:value <> "" then [validator("main", "number.range", [FromStr:value, ToStr:value])] else [] end if.

    getSettingValidator(str(Defs)) = Result :-
        !,
        Max = varM{string}::new(""),
        foreach Def in Defs do
            if Def = maxlength(Value) then
                Max:value := toString(Value)
            end if
        end foreach,
        Result = if Max:value <> "" then [validator("main", "string.length", ["0", Max:value])] else [] end if.

    getSettingValidator(_) = [].

%=====================================================================================================
% Add section
%=====================================================================================================
class predicates
    addSection : (string Key, jsonObject JSONObj, layout Layout).
clauses
    addSection(Key, Obj, layout(SectionID, SectionName, Elem)) :-
        Sections = Obj:get_array("sections"),
        SectionObj = findSectionObject(Sections, SectionID, SectionName, IsNewSectionCreated),
        setElements(Key, SectionObj, Elem),
        if true = IsNewSectionCreated then
            Obj:set_array("sections", list::append(Sections, [o(SectionObj)]))
        end if.

class predicates
    setElements : (string Key, jsonObject JSONSectionObj, elem Elem).
clauses
    setElements(Key, SectionObj, help(Element, HelpText)) :-
        !,
        setElements(Key, SectionObj, Element, HelpText).

    setElements(Key, SectionObj, Element) :-
        setElements(Key, SectionObj, Element, "").

class predicates
    % HelpText is rendered as a hover tooltip on the field. It is carried on the "parameter" element
    % rather than the label, because that is the one the client turns into a Parameter.
    setElements : (string Key, jsonObject JSONSectionObj, elem Elem, string HelpText).
clauses
    setElements(Key, SectionObj, Element, HelpText) :-
        if Element = twolineelem(Title) then
            Elem1 = jsonObject::new(),
            Elem1:set_string("text", Title),
            Elem1:set_string("type", "label"),
            Elem2 = jsonObject::new(),
            Elem2:set_string("id", Key),
            Elem2:set_string("type", "parameter"),
            setHelpText(Elem2, HelpText),
            Elements = list::append(SectionObj:get_array("elements"), [o(Elem1), o(Elem2)]),
            SectionObj:set_array("elements", Elements)
        elseif Element = onelineelem(Title) then
            Elem = jsonObject::new(),
            Elem:set_string("id", Key),
            Elem:set_string("type", "parameter"),
            Elem:set_string("title", Title),
            setHelpText(Elem, HelpText),
            Elements = list::append(SectionObj:get_array("elements"), [o(Elem)]),
            SectionObj:set_array("elements", Elements)
        elseif Element = inlineelem(Title, InlineLayout, Descr) then
            Elem = jsonObject::new(),
            Elem:set_string("id", Key),
            Elem:set_string("type", "parameter"),
            Elem:set_string("title", Title),
            Elem:set_integer("inlineFixed", InlineLayout),
            Elem:set_string("description", Descr),
            setHelpText(Elem, HelpText),
            Elements = list::append(SectionObj:get_array("elements"), [o(Elem)]),
            SectionObj:set_array("elements", Elements)
        else
            Elem = jsonObject::new(),
            Elem:set_string("id", Key),
            Elem:set_string("type", "parameter"),
            setHelpText(Elem, HelpText),
            Elements = list::append(SectionObj:get_array("elements"), [o(Elem)]),
            SectionObj:set_array("elements", Elements)
        end if.

class predicates
    setHelpText : (jsonObject ParameterObj, string HelpText).
clauses
    setHelpText(ParameterObj, HelpText) :-
        if HelpText <> "" then
            ParameterObj:set_string("description", HelpText)
        end if.

class predicates
    setSimpleField : (string Key, settingType Type, string Default, string Module, options* Options, validator* Validators, fieldType FieldType)
        -> jsonObject Object.
clauses
    setSimpleField(Key, Type, Default, Module, Options, Validators, FieldType) = Object :-
        !,
        Object = jsonObject::new(),
        Object:set_string("_default", Default),
        Object:set_string("id", Key),
        Object:set_string("module", Module),
        OptionsObject = setOptionsObject(Type, Options, FieldType),
        Object:set_object("options", OptionsObject),
        setValidators(Object, Type, Validators).

class predicates
    setOptionsObject : (settingType Type, options* DefOptions, fieldType FieldType) -> jsonObject Object.
clauses
    setOptionsObject(workspace, _DefOptions, _) = Object :-
        Object = jsonObject::new(),
        Object:set_string("mode", "workspace-multiple"),
        !.

    setOptionsObject(edit, DefOptions, _) = Object :-
        Object = jsonObject::new(),
        EditorConfig = jsonObject::new(),
        foreach optlist(Key, Values) in DefOptions do
            Value = list::nth(0, Values),
            EditorConfig:set_string(Key, Value)
        end foreach,
        Object:set_object("editorConfig", EditorConfig),
        !.

    setOptionsObject(Type, DefOptions, FieldType) = Object :-
        Object = jsonObject::new(),
        foreach Option in DefOptions do
            setOption(Object, Option)
        end foreach,
        if bool = Type then
            Object:set_boolean("noTitle", toBoolean(oneline = FieldType))
        end if.

class predicates
    setElementsObject : (layout* SettingLayouts) -> jsonObject Object.
clauses
    setElementsObject(SettingLayouts) = Object :-
        Object = jsonObject::new(),
        Object:set_array("elements", []),
        foreach layout(FieldKey, FieldTitle, _) in SettingLayouts do
            setElements(FieldKey, Object, twolineelem(FieldTitle))
        end foreach.

class predicates
    setFieldsDictObject : (settingDef* SettingDefs, layout* SettingLayouts) -> jsonObject Object.
clauses
    setFieldsDictObject(SettingDefs, SettingLayouts) = Object :-
        Object = jsonObject::new(),
        Idx = varM_integer::new(),
        foreach SettingDef in SettingDefs do
            getSettingParams(SettingDef, Type, Default, Module, Options, Validators),
            layout(Key, Title, Elem) = list::nth(Idx:value, SettingLayouts),
            FieldType = getFieldType(layout(Key, Title, Elem)),
            FieldObj = setSimpleField(Key, Type, Default, Module, Options, Validators, FieldType),
            Object:set_object(Key, FieldObj),
            Idx:inc()
        end foreach.

class predicates
    setValidators : (jsonObject Object, settingType Type, validator* ElemList).
clauses
    setValidators(Object, Type, ValidatorList) :-
        Object:set_array("validators", []),
        if Type = int or Type = unsignedInt or Type = real or Type = str then
            foreach validator(Module, Path, Arguments) in ValidatorList do
                Obj = jsonObject::new(),
                Obj:set_string("module", Module),
                Obj:set_string("path", Path),
                ArgArray =
                    if str = Type then
                        [ s(X) ||
                            Argument in Arguments,
                            X = Argument
                        ]
                    else
                        [ r(X) ||
                            Argument in Arguments,
                            X = toTerm(Argument)
                        ]
                    end if,
                Obj:set_array("args", ArgArray),
                Object:set_array("validators", [o(Obj) | Object:get_array("validators")])
            end foreach
        end if.

class predicates
    setOption : (jsonObject Object, options Option).
clauses
    setOption(Object, optlist("password", ["true"])) :-
        !,
        Object:set_boolean("passwordField", true).
    setOption(Object, optlist(Key, Parameters)) :-
        !,
        ValueList =
            [ s(X) ||
                Parameter in Parameters,
                X = Parameter
            ],
        Object:set_array(Key, ValueList).

class predicates
    findSectionObject : (json::jsonValue* Array, string ID, string Name, boolean IsNewSectionCreated [out]) -> jsonObject SectionObj.
clauses
    findSectionObject(Sections, ID, Name, IsNewSectionCreated) = SectionObj :-
        SectionObjTemp = jsonObject::new(),
        Found = varM_boolean::new(),
        foreach o(Section) in Sections and Found:isFalse() do
            if Section:get_string("id") = ID then
                SectionObjTemp:set_object("temp", Section),
                Found:setTrue()
            end if
        end foreach,
        if Found:isTrue() then
            SectionObj = SectionObjTemp:get_object("temp"),
            IsNewSectionCreated = false
        else
            SectionObj = jsonObject::new(),
            SectionObj:set_array("children", []),
            SectionObj:set_string("id", ID),
            SectionObj:set_string("name", Name),
            SectionObj:set_array("elements", []),
            IsNewSectionCreated = true
        end if.

%=====================================================================================================
% Table Counters
%=====================================================================================================
%=====================================================================================================
% Dummy validation function
%=====================================================================================================
clauses
    dummyValidate(_Param) = none.

end implement appSettings
