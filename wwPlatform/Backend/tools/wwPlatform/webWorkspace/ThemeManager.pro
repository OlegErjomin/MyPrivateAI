% Copyright PDC
%
% @desc
% Themes  are stored in the database as a table:
%
% 	id:          Integer_Type identity wwTheme
% 	name:        strings(100) mandatory /* systemuniqueue - fixed by making name primary key */
% 	data:        Clob_Type mandatory
% 	whenUpdated: datetime
% 	updatedBy:   Integer_Type foreignkey (nullable) wwUsers.userId

namespace wwPlatform

implement themeManager
    open core, common, json, dbutils, appSettings, pfc\log, dbManagement

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection) :-
        log::write(log::debug, "Init themeManager"),
        dataSources::addAQLRenameListener(onAQLRename),
        dataSources::addAQLValidationResponder(onAQLValidate),
        jsonWithAQL::addDataMigrateListner(onJSONMigration),
        importExport::addDataImportListner(onImportFailure),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwTheme, clearCache),
        appSettings::register(ODBCConnection,
            [
                setting("theme/default", theme([optlist("levels", ["application"])]),
                    layout("theme", "Options",
                        help(twolineelem("Application-wide appearance"),
                            "Appearance options that apply to the whole site. Workspaces and widgets inherit these unless they set their own.")))
            ]).

%=====================================================================================================
% If import fails, notify other servers and clear the cache
%=====================================================================================================
class predicates
    onImportFailure : (odbcConnection ODBCConnection).
clauses
    onImportFailure(ODBCConnection) :-
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwTheme),
        clearCache(ODBCConnection).

%=====================================================================================================
% Cache handling
% There are usually few Theme templates, which are seldomly updated - just cache the table!
%=====================================================================================================
domains
    themeTableEntry = tuple{string Name, string Data, localTimeValue WhenUpdated}.

class facts
    themeTableCache : mapM{integer ThemeID, themeTableEntry} := erroneous.
    themeNameIDTableCache : mapM{string Name, integer Theme} := erroneous.
    %Used only under Validation and Renaming
    themeJSONCache : mapM{integer ThemeID, jsonValue} := mapM_redBlack_cas::new().
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearTableCache : (odbcConnection).
    clearCache : (odbcConnection).

clauses
    clearCache(ODBCConnection) :-
        themeJSONCache:clear(),
        clearTableCache(ODBCConnection).

    clearTableCache(_) :-
        cs:enter(),
        themeTableCache := erroneous,
        themeNameIDTableCache := erroneous,
        cs:leave().

constants
    sql_GetAll : string = "SELECT id, name, whenUpdated, updatedBy, data FROM wwTheme ORDER BY name".

class predicates
    loadTableToCache : (odbcConnection ODBCConnection).
clauses
    loadTableToCache(ODBCConnection) :-
        ThemeTableCache = mapM_redBlack::new(),
        ThemeNameIDTableCache = mapM_redBlack::new(),
        Stmt = ODBCConnection:execDirect(sql_GetAll),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024),
                Stmt:bindCol_string(5, 102400)
            end if,
            foreach Stmt:fetch_nd() do
                ThemeID = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2),
                WhenUpdated = Stmt:getColumnValue_localTimeValue(3),
                _UpdatedBy = Stmt:getColumnValue_integer(4),
                Data = Stmt:getColumnValue_string(5),
                ThemeTableCache:set(ThemeID, tuple(Name, Data, WhenUpdated)),
                ThemeNameIDTableCache:set(string::toLowerCase(Name), ThemeID)
            end foreach
        finally
            Stmt:free()
        end try,
        themeTableCache := ThemeTableCache,
        themeNameIDTableCache := ThemeNameIDTableCache.

class predicates
    getThemeTableCache : (odbcConnection) -> mapM{integer ThemeID, themeTableEntry}.
clauses
    getThemeTableCache(ODBCConnection) = ThemeTableCache :-
        cs:enter(),
        if isErroneous(themeTableCache) then
            loadTableToCache(ODBCConnection)
        end if,
        ThemeTableCache = themeTableCache,
        cs:leave().

class predicates
    tryGetThemeTableEntry : (odbcConnection, integer Theme) -> themeTableEntry determ.
clauses
    tryGetThemeTableEntry(ODBCConnection, Theme) = Result :-
        ThemeTableCache = getThemeTableCache(ODBCConnection),
        Result = ThemeTableCache:tryGet(Theme).

class predicates
    getThemeTableEntry : (odbcConnection, integer Theme) -> themeTableEntry.
clauses
    getThemeTableEntry(ODBCConnection, Theme) = Result :-
        if Result = tryGetThemeTableEntry(ODBCConnection, Theme) then
        else
            serviceException::userError("Theme not found")
        end if.

class predicates
    getThemeJSON : (odbcConnection, integer Theme) -> jsonValue.
clauses
    getThemeJSON(ODBCConnection, Theme) = ThemeAsJSON :-
        if ThemeAsJSON = themeJSONCache:tryGet(Theme) then
        else
            tuple(_, Data, _) = getThemeTableEntry(ODBCConnection, Theme),
            ThemeAsJSON = json::fromString(Data),
            themeJSONCache:set(Theme, ThemeAsJSON)
        end if.

%=====================================================================================================
% Actions on update
%=====================================================================================================
class predicates
    notifyUpdate : (odbcConnection ODBCConnection, integer Theme).
clauses
    notifyUpdate(ODBCConnection, Theme) :-
        clearTableCache(ODBCConnection),
        themeJSONCache:removeKey(Theme),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwTheme).

%=====================================================================================================
%=====================================================================================================
% Validate And Rename AQL references
%=====================================================================================================
%=====================================================================================================
%
%
%=====================================================================================================
% Validate AQL references
%=====================================================================================================
class predicates
    onAQLValidate : dataSources::validationResponder.
clauses
    onAQLValidate(ODBCConnection) = ValidateResult :-
        log::write(log::debug, "Validate Themes"),
        S = outputStream_string::new(),
        foreach tuple(ThemeID, tuple(ThemeName, _, _)) in getThemeTableCache(ODBCConnection) do
            Theme = getThemeJSON(ODBCConnection, ThemeID),
            ErrorCallBack =
                { (tuple(Error, ErrorContent)) :-
                    if Error = jsonWithAQL::error_InvalidAttrRef then
                        S:writef("\nINVALID Attribute reference in Theme '%': %", ThemeName, ErrorContent)
                    elseif Error = jsonWithAQL::error_UnknownDataSource then
                        S:writef("\nUnknown data source '%' in Theme '%'", ErrorContent, ThemeName)
                    end if
                },
            jsonWithAQL::validate(ODBCConnection, Theme, ErrorCallBack, "theme", ThemeName)
        end foreach,
        ValidateResult = S:getString().

%=====================================================================================================
% Rename AQL references
%=====================================================================================================
class predicates
    onAQLRename : dataSources::entityRenameListener.
clauses
    onAQLRename(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList) :-
        UpdateThemeSet = mapM_redBlack::new(),
        foreach tuple(ThemeID, _) in getThemeTableCache(ODBCConnection) do
            Theme = getThemeJSON(ODBCConnection, ThemeID),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::rename(ODBCConnection, Theme, CallBack, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
                "theme"),
            if true = Updated:value then
                UpdateThemeSet:set(ThemeId, Theme)
            end if
        end foreach,
        foreach tuple(ThemeID, ThemeData) = UpdateThemeSet:getAll_nd() do
            ThemeAsString = json::asString(ThemeData),
            updateInternal(ODBCConnection, ThemeID, ThemeAsString, UserID)
        end foreach.

%=====================================================================================================
% Migrate JSON Structures
%=====================================================================================================
class predicates
    onJSONMigration : jsonWithAQL::dataMigrateListner.
clauses
    onJSONMigration(ODBCConnection, UserID, NewVersionID) :-
        UpdateThemeSet = mapM_redBlack::new(),
        foreach tuple(ThemeID, tuple(TName, _, _)) in getThemeTableCache(ODBCConnection) do
            Theme = getThemeJSON(ODBCConnection, ThemeID),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::dataMigrate(ODBCConnection, NewVersionID, Theme, CallBack, "theme", TName),
            if true = Updated:value then
                UpdateThemeSet:set(ThemeId, Theme)
            end if
        end foreach,
        foreach tuple(ThemeID, WorkSpace) = UpdateThemeSet:getAll_nd() do
            WorkSpaceAsString = json::asString(WorkSpace),
            updateInternal(ODBCConnection, ThemeID, WorkSpaceAsString, UserID)
        end foreach.

%=====================================================================================================
% create a new Theme
%=====================================================================================================
constants
    sql_Create : string = "INSERT INTO wwTheme (name,data,whenUpdated,updatedBy) VALUES (?,?,?,?)".

clauses
    create(ODBCConnection, Name, Data, User) = ID :-
        checkNameLength(Name),
        Now = time::getCurrentGmtTimeValue(),
        try
            ExistingUser = if User = userStore::systemUser then userStore::user_administrator else User end if,
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            ODBCConnection:execCommand(sql_Create, [string(Name), string(Data), gmtTimeValue(Now), integer(ExistingUser)]),
            Id = dbUtils::getIdentityValue(ODBCConnection, "wwTheme")
        catch _ do
            serviceException::userError("Theme could not be created")
        end try,
        notifyUpdate(ODBCConnection, ID).

%=====================================================================================================
% update the content of a Theme
%=====================================================================================================
constants
    sql_Update : string = "UPDATE wwTheme SET data=?,whenUpdated=?,updatedBy=? WHERE id=?".

clauses
    update(ODBCConnection, ID, Data, User) :-
        checkThemeExist(ODBCConnection, ID),
        Now = time::getCurrentGmtTimeValue(),
        ExistingUser = if User = userStore::systemUser then userStore::user_administrator else User end if,
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ODBCConnection:execCommand(sql_Update, [string(Data), gmtTimeValue(Now), integer(ExistingUser), integer(ID)]),
        notifyUpdate(ODBCConnection, ID).

%=====================================================================================================
% update based on Attribute renamings in Entity Model Editor
%=====================================================================================================
constants
    sql_UpdateInternal : string = "UPDATE wwTheme SET data=?, updatedBy=? WHERE id=?".

class predicates
    updateInternal : (odbcConnection, integer ID, string Data, integer UserID).
clauses
    updateInternal(ODBCConnection, ID, Data, UserID) :-
        ODBCConnection:execCommand(sql_UpdateInternal, [string(Data), integer(UserID), integer(ID)]),
        notifyUpdate(ODBCConnection, ID).

%=====================================================================================================
% rename a Theme
%=====================================================================================================
constants
    sql_Rename : string = "UPDATE wwTheme SET name=?, updatedBy=? WHERE id=?".

clauses
    rename(ODBCConnection, ID, NewName, User) :-
        checkNameLength(NewName),
        checkThemeExist(ODBCConnection, ID),
        try
            Stmt = ODBCConnection:execDirect(sql_Rename, [string(NewName), integer(User), integer(ID)]),
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Theme could not be renamed")
        end try,
        notifyUpdate(ODBCConnection, ID).

%=====================================================================================================
% delete a Theme
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwTheme WHERE id=?".

clauses
    delete(ODBCConnection, ID) :-
        checkThemeExist(ODBCConnection, ID),
        try
            Stmt = ODBCConnection:execDirect(sql_Delete, [integer(ID)]),
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Theme could not be deleted")
        end try,
        notifyUpdate(ODBCConnection, ID).

%=====================================================================================================
% Return the data for a Theme
%=====================================================================================================
clauses
    get(ODBCConnection, ID) = Data :-
        tuple(_, Data, _) = getThemeTableEntry(ODBCConnection, ID).

%=====================================================================================================
% return the list of Themes
%=====================================================================================================
clauses
    getList(ODBCConnection) =
        [ tuple(ID, Name, Data, WhenUpdated) || tuple(Id, tuple(Name, Data, WhenUpdated)) in getThemeTableCache(ODBCConnection) ].

%=====================================================================================================
% Return the Name for a Theme
%=====================================================================================================
clauses
    tryGetNameByID(ODBCConnection, ID) = Name :-
        tuple(Name, _, _) = tryGetThemeTableEntry(ODBCConnection, ID).

%=====================================================================================================
% Return the ID for a ThemeName
%=====================================================================================================
clauses
    tryGetIDByName(ODBCConnection, Name) = ID :-
        _ = getThemeTableCache(ODBCConnection),
        ID = themeNameIDTableCache:tryGet(string::toLowerCase(Name)),
        !.

%=====================================================================================================
% Check that Theme exist
%=====================================================================================================
class predicates
    checkThemeExist : (odbcConnection, integer ID).
clauses
    checkThemeExist(ODBCConnection, ID) :-
        _ = getThemeTableEntry(ODBCConnection, ID).

%=====================================================================================================
% exportThemes
%=====================================================================================================
clauses
    export(ODBCConnection, ThemeIDList) =
        [ tuple(Name, ExportAsSting) ||
            tuple(Id, tuple(Name, ThemeAsString, _)) in getThemeTableCache(ODBCConnection),
            ID in ThemeIDList,
            ThemeObject = jsonObject::fromString(ThemeAsString),
            jsonWithAQL::convertForExport(ODBCConnection, o(ThemeObject), "theme", 0),
            ExportAsSting = json::asString(o(ThemeObject))
        ].

%=====================================================================================================
% import
%=====================================================================================================
clauses
    import(ODBCConnection, User, Themes, Override) = Messages :-
        Messages = setM_redBlack::new(),
        foreach Theme in Themes do
            JSONObject = jsonObject::fromString(Theme),
            Name = JSONObject:get_string("name"),
            if ThemeAsString = JSONObject:tryGet_string("data") then
                ThemeObject = jsonObject::fromString(ThemeAsString),
                jsonWithAQL::convertForImport(ODBCConnection, o(ThemeObject), "theme", 0, Name, Messages),
                ImportAsString = json::asString(o(ThemeObject)),
                if ThemeID = tryGetIDByName(ODBCConnection, Name) then
                    if true = Override then
                        update(ODBCConnection, ThemeID, ImportAsString, User),
                        Messages:insert(tuple(false, string::format("Theme '%s' updated", Name)))
                    else
                        Messages:insert(tuple(true, string::format("Theme '%s' already exists", Name)))
                    end if
                else
                    _ = create(ODBCConnection, Name, ImportAsString, User),
                    Messages:insert(tuple(false, string::format("New theme '%s' is created", Name)))
                end if
            else
                Messages:insert(tuple(true, string::format("Theme '%s' does not contain data", Name)))
            end if
        end foreach.

end implement themeManager
