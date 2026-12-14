% Copyright PDC

namespace wwPlatform

implement dataPermissions
    open core, json, pfc\log, dbManagement

/*=====================================================================================================
This module implements a Data Permission concept on top of the Entity Model

The wwDataPermissionsDef table stores defined Entity Permissions,
WhereAs the wwDataPermission table assigns these Entity permissions to Users, UserGroups or to Users defined in a Table

systemtable ww:  wwDataPermissionsDef
  group ww is
  fields
	id: Integer_Type identity mandatory
	dataSourceId : integer                                 <-- Datasource for the definition
	entity: strings(100) mandatory                     <-- Name of Entity in the definition
	title: strings(100) null                                 <-- Title of the Permission definition like "Read access to basic tables"
	dataPermissions: Integer_Type mandatory     <-- Mask for defining CRUD access
	dataFilter: Clob_Type null                            <-- JSONVALUE  as a STRING
	primary key(id)
finish systemtable

systemtable ww:  wwDataPermissions
  group ww is
  fields
	dataPermissionID: Integer_Type foreignkey wwDataPermissionsDef.id  <-- Reference to the Permission definition in the wwDataPermisionDef table
	aql: Clob_Type null                                       <-- Attribute list for granting permission as dotted STRING like "Customer.Contacts"
	userID: Integer_Type null                              <-- Granting access to User/Group
finish systemtable

Default permission is Read, but if a record exist for specifying ReadPermission for an Entity, this will define the permissions for the entity.
Write, Update, Delete permissions are denied per default.

=====================================================================================================*/
%
%
%=====================================================================================================
% Initialization of module
%=====================================================================================================
clauses
    init(OdbcConnection, UserStore) :-
        log::write(log::debug, "Init dataPermissions"),
        userStore := UserStore,
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, onOtherServerUpdatedDBAction),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, onOtherServerUpdatedDBAction),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwEntityModel, onOtherServerUpdatedDBAction),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions, onOtherServerUpdatedDBAction),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissionsDef, onOtherServerUpdatedDBAction),
        dataSources::addAQLRenameListener(onAQLRename),
        dataSources::addAQLValidationResponder(onAQLValidate),
        dataSources::addEntityDeleteListener(onEntityDelete),
        UserStore:addUserDeleteListener(onUserDelete),
        UserStore:addUserGroupDeleteListener(onUserGroupDelete),
        UserStore:addUserGroupUpdateListener({ (_, _) :- clearUserPermissionCache() }),
        UserStore:addUserGroupsUpdateListener({ (_) :- clearUserPermissionCache() }).

/*=====================================================================================================
Caching
We work with two cache structures:
   - dataPermissionsTableCache: Caching the tables into memory
   - userPermissionCache: Calculated access permissions
=====================================================================================================*/
domains
    dataPermissionDef = tuple{aql::expression AQLFilterExpression, unsigned CRUDPermissions}.
    dataPermission = tuple{dataPermissionDef, integer* GroupUserList, jsonValue** AQLUserAttributes}.

class facts
    dataPermissionsTableCache : mapM{tuple{integer DataSourceID, string Entity}, dataPermission*} := erroneous.
    userPermissionCache : mapM{tuple{integer User, integer DataSourceID, string Entity, unsigned AccessMode}, returnUserDataPermission} :=
        mapM_redBlack_cas::new().
    userStore : userstore := erroneous.
    cs : criticalSection := criticalSection::new() [immediate].

%=====================================================================================================
% Cache of table content of wwDataPermissions and wwDataPermissionsDef
%=====================================================================================================
constants
    sql_getAllDataPermissions = @"SELECT Def.dataSourceId, Def.entity, Def.dataPermissions, Perm.userID, Def.dataFilter, Perm.aql
FROM wwDataPermissionsDef Def
INNER JOIN wwDataPermissions Perm ON Def.id = Perm.dataPermissionID".

class predicates
    getTableCache : (odbcConnection) -> mapM{tuple{integer DataSourceID, string Entity}, dataPermission*}.
clauses
    getTableCache(OdbcConnection) = TableCache :-
        try
            cs:enter(),
            if isErroneous(dataPermissionsTableCache) then
                TableCache = mapM_redBlack::new(),
                SQLServerType = getServerType(ODBCConnection),
                Stmt = OdbcConnection:execDirect(sql_getAllDataPermissions),
                try
                    if SQLServerType = oracle then
                        Stmt:bindCol_string(2, 102400),
                        Stmt:bindCol_string(5, 102400),
                        Stmt:bindCol_string(6, 102400)
                    end if,
                    foreach Stmt:fetch_nd() do
                        DataSourceID = Stmt:getColumnValue_integer(1),
                        EntityTemp = Stmt:getColumnValue_string(2),
                        Entity = if SQLServerType <> oracle then EntityTemp elseif EntityTemp = " " then "" else EntityTemp end if,
                        CRUDPermissions = convert(unsigned, Stmt:getColumnValue_integer(3)),
                        UserOrGroupOrNull = Stmt:getColumnValue(4),
                        FilterStringValue = Stmt:getColumnValue(5),
                        if FilterStringValue = core::string(FilterString) then
                        elseif FilterStringValue = core::string8(V) then
                            FilterString = string8::fromUtf8(V)
                        else
                            FilterString = ""
                        end if,
                        AQLUserAttributeValue = Stmt:getColumnValue(6),
                        if AQLUserAttributeValue = core::string(AQLUserAttribute) then
                        elseif AQLUserAttributeValue = core::string8(V1) then
                            AQLUserAttribute = string8::fromUtf8(V1)
                        else
                            AQLUserAttribute = ""
                        end if,
                        AQLFIlterExpression = stringToAQLFilterExpression(FilterString),
                        insertInTableCache(TableCache, DataSourceID, Entity, tuple(AQLFIlterExpression, CRUDPermissions), UserOrGroupOrNull,
                            AQLUserAttribute)
                    end foreach
                finally
                    Stmt:free()
                end try,
                dataPermissionsTableCache := TableCache
            else
                TableCache = dataPermissionsTableCache
            end if
        finally
            cs:leave()
        end try.

class predicates
    stringToAQLFilterExpression : (string FilterString) -> aql::expression AQLFIlterExpression.
clauses
    stringToAQLFilterExpression("") = aql::null :-
        !.
    stringToAQLFilterExpression(FilterString) = AQLFilterExpression :-
        if a(JSONFilter) = json::fromString(FilterString) then
            AQLFilterExpression = parseinput::jsonFilter2AQLFilterExpression(JSONFilter)
        else
            serviceException::frontendErrorf("% is not a well formatted filter", FilterString)
        end if.

class predicates
    insertInTableCache : (mapM{tuple{integer DataSourceID, string Entity}, dataPermission*} TableCache, integer DataSourceID, string Entity,
        dataPermissionDef, value UserOrGroupOrNull, string AQLUserAttribute).
clauses
    insertInTableCache(TableCache, DataSourceID, Entity, DataPermissionDef, UserOrGroupOrNull, AQLUserAttribute) :-
        if DataPermissions = TableCache:tryGet(tuple(DataSourceID, Entity)) then
            if DataPermission = tryFindSameDefinition(DataPermissionDef, DataPermissions) then
                tuple(_DataPermissionDef, UserOrGroups, AQLUserAttributes) = DataPermission,
                NewGroupUserList = if integer(UserOrGroup) = UserOrGroupOrNull then [UserOrGroup | UserOrGroups] else UserOrGroups end if,
                NewAQLUserAttributes =
                    if AQLUserAttribute <> "" then [string2JSONList(AQLUserAttribute) | AQLUserAttributes] else AQLUserAttributes end if,
                NewDataPermission = tuple(DataPermissionDef, NewGroupUserList, NewAQLUserAttributes),
                NewDataPermissions = [NewDataPermission | list::remove(DataPermissions, DataPermission)],
                TableCache:set(tuple(DataSourceID, Entity), NewDataPermissions)
            else
                GroupUserList = if integer(UserOrGroup) = UserOrGroupOrNull then [UserOrGroup] else [] end if,
                AQLUserAttributes = if AQLUserAttribute <> "" then [string2JSONList(AQLUserAttribute)] else [] end if,
                NewDataPermission = tuple(DataPermissionDef, GroupUserList, AQLUserAttributes),
                NewDataPermissions = [NewDataPermission | DataPermissions],
                TableCache:set(tuple(DataSourceID, Entity), NewDataPermissions)
            end if
        else
            GroupUserList = if integer(UserOrGroup) = UserOrGroupOrNull then [UserOrGroup] else [] end if,
            AQLUserAttributes = if AQLUserAttribute <> "" then [string2JSONList(AQLUserAttribute)] else [] end if,
            TableCache:set(tuple(DataSourceID, Entity), [tuple(DataPermissionDef, GroupUserList, AQLUserAttributes)])
        end if.

class predicates
    string2JSONList : (string) -> jsonvalue*.
clauses
    string2JSONList(Str) = Result :-
        L = string::split_delimiter(Str, "."),
        Result = [ s(A) || A in L ].

class predicates
    tryFindSameDefinition : (dataPermissionDef, dataPermission*) -> dataPermission determ.
clauses
    tryFindSameDefinition(DataPermissionDef, DataPermissions) = ExistingDef :-
        ExistingDef in DataPermissions,
        ExistingDef = tuple(DataPermissionDef, _, _),
        !.

%=====================================================================================================
% Clear both table cache and user permission cache
%=====================================================================================================
class predicates
    clearAllCache : ().
clauses
    clearAllCache() :-
        clearDataPermissionsTableCache(),
        clearUserPermissionCache().

class predicates
    clearDataPermissionsTableCache : ().
clauses
    clearDataPermissionsTableCache() :-
        cs:enter(),
        dataPermissionsTableCache := erroneous,
        cs:leave().

class predicates
    clearUserPermissionCache : ().
clauses
    clearUserPermissionCache() :-
        userPermissionCache:clear().

%=====================================================================================================
% Listener actions
%=====================================================================================================
class predicates
    onOtherServerUpdatedDBAction : (odbcConnection).
clauses
    onOtherServerUpdatedDBAction(_OdbcConnection) :-
        clearAllCache().

class predicates
    onUserDelete : (odbcConnection, integer User, integer _CurrentUser).
clauses
    onUserDelete(OdbcConnection, User, _CurrentUser) :-
        removePermissionsForUserOrGroup(OdbcConnection, User).

class predicates
    onUserGroupDelete : (odbcConnection, integer Group).
clauses
    onUserGroupDelete(OdbcConnection, Group) :-
        removePermissionsForUserOrGroup(OdbcConnection, -Group).

constants
    sql_removeUserOrGroupDataPermissions = "DELETE FROM wwDataPermissions WHERE userID = ?".

class predicates
    removePermissionsForUserOrGroup : (odbcConnection, integer UserOrGroup).
clauses
    removePermissionsForUserOrGroup(OdbcConnection, UserOrGroup) :-
        ODBCConnection:execCommand(sql_removeUserOrGroupDataPermissions, [integer(UserOrGroup)]),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions),
        clearAllCache().

%=====================================================================================================
% On AQL Delete Entity
%=====================================================================================================
constants
    sql_idsForEntity = "SELECT id FROM wwDataPermissionsDef WHERE dataSourceId = ? and entity = ?".

class predicates
    onEntityDelete : dataSources::entityDeleteListener.
clauses
    onEntityDelete(OdbcConnection, DataSourceId, Entity) :-
        Stmt = OdbcConnection:execDirect(sql_idsForEntity, [integer(DataSourceId), string(Entity)]),
        try
            DataPermissionIDs =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try,
        deleteDataPermissionDef(OdbcConnection, DataPermissionIDs).

%=====================================================================================================
% On AQL Rename
%=====================================================================================================
constants
    sql_updateDataFilterForRenamedEntity = "UPDATE wwDataPermissionsDef SET dataFilter = ? WHERE id = ?".
    sql_updateDataFilterForRenamedEntitySystemVersioned = "UPDATE wwDataPermissionsDef SET dataFilter = ?, SysUser=? WHERE id = ?".
    sql_updateEntityName = "UPDATE wwDataPermissionsDef SET entity=? WHERE entity=? and dataSourceId=?".
    sql_updateEntityNameSystemVersioned = "UPDATE wwDataPermissionsDef SET entity=?, SysUser=? WHERE entity=? and dataSourceId=?".
    sql_updateAqlUsersForRenamingSystemVersioned =
        "UPDATE wwDataPermissions SET aql = ?, SysUser=? WHERE aql = ? and aql is not null and dataPermissionID = ?".
    sql_getAqlUsersForRenamedEntity = "SELECT dataPermissionID, aql FROM wwDataPermissions WHERE dataPermissionID = ? AND aql IS NOT NULL".
    sql_dataFiltersMSSQL = "SELECT id, dataFilter FROM wwDataPermissionsDef WHERE dataFilter <> '[]' AND dataSourceId = ?".
    sql_updateAqlUsersForRenamingMSSQL = "UPDATE wwDataPermissions SET aql = ? WHERE aql = ? and aql is not null and dataPermissionID = ?".
    % For oracle CLOB cannot be in WHERE part
    sql_dataFiltersOracle = "SELECT id, dataFilter FROM wwDataPermissionsDef WHERE to_char(dataFilter) <> '[]' AND dataSourceId = ?".
    sql_updateAqlUsersForRenamingOracle = "UPDATE wwDataPermissions SET aql = ? WHERE to_char(aql) = ? and aql is not null and dataPermissionID = ?".

class predicates
    onAQLRename : dataSources::entityRenameListener.
clauses
    onAQLRename(OdbcConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList) :-
        EntityModels = tuple(_, EM),
        AnyUpdates = varM_boolean::new(false),
        SQLServerType = getServerType(ODBCConnection),
        %
        % Rename entities
        if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
            EntitiesStmt =
                OdbcConnection:execDirect(sql_updateEntityNameSystemVersioned,
                    [string(NewEntityName), integer(UserID), string(OldEntityName), integer(DataSourceId)])
        else
            EntitiesStmt = OdbcConnection:execDirect(sql_updateEntityName, [string(NewEntityName), string(OldEntityName), integer(DataSourceId)])
        end if,
        try
            if EntitiesStmt:rowCount() >< 0 then
                AnyUpdates:setTrue()
            end if
        finally
            EntitiesStmt:free()
        end try,
        %
        % Rename in AQL references to users
        StmtUsersAQL = OdbcConnection:execDirect(sql_getAqlUsersForRenamedEntity, [integer(DataSourceId)]),
        try
            if SQLServerType = oracle then
                StmtUsersAQL:bindCol_string(2, 102400)
            end if,
            UserAQLReferences =
                [ tuple(ID, AQL) ||
                    StmtUsersAQL:fetch_nd(),
                    ID = StmtUsersAQL:getColumnValue_integer(1),
                    AQLValue = StmtUsersAQL:getColumnValue(2),
                    if AQLValue = core::string(AQL) then
                    elseif AQLValue = core::string8(V) then
                        AQL = string8::fromUtf8(V)
                    else
                        AQL = ""
                    end if
                ]
        finally
            StmtUsersAQL:free()
        end try,
        foreach tuple(ID, OldAql) in UserAQLReferences do
            if NewAql = jsonWithAQL::tryRenameAttribute(EM, OldAql, OldEntityName, NewEntityName, AttributeRenameList) then
                AnyUpdates:setTrue(),
                if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissions") then
                    OdbcConnection:execCommand(sql_updateAqlUsersForRenamingSystemVersioned,
                        [string(NewAql), integer(UserID), string(OldAql), integer(ID)])
                else
                    SQLUpdateAqlUsersForRenaming =
                        if SQLServerType = oracle then sql_updateAqlUsersForRenamingOracle else sql_updateAqlUsersForRenamingMSSQL end if,
                    OdbcConnection:execCommand(SQLUpdateAqlUsersForRenaming, [string(NewAql), string(OldAql), integer(ID)])
                end if
            end if
        end foreach,
        %
        % Rename filters
        SQLDataFilters = if SQLServerType = oracle then sql_dataFiltersOracle else sql_dataFiltersMSSQL end if,
        StmtFilters = OdbcConnection:execDirect(SQLDataFilters, [integer(DataSourceId)]),
        try
            if SQLServerType = oracle then
                StmtFilters:bindCol_string(2, 102400)
            end if,
            FiltersForDataSource =
                [ tuple(ID, OldFilter) ||
                    StmtFilters:fetch_nd(),
                    ID = StmtFilters:getColumnValue_integer(1),
                    OldFilterValue = StmtFilters:getColumnValue(2),
                    if OldFilterValue = core::string(OldFilter) then
                    elseif OldFilterValue = core::string8(V) then
                        OldFilter = string8::fromUtf8(V)
                    else
                        OldFilter = ""
                    end if
                ]
        finally
            StmtFilters:free()
        end try,
        foreach tuple(ID, OldFilter) in FiltersForDataSource do
            JSON = json::fromstring(OldFilter),
            FIlterUpdated = varM_boolean::new(false),
            CallBack =
                { () :-
                    FIlterUpdated:setTrue(),
                    AnyUpdates:setTrue()
                },
            jsonWithAQL::rename(ODBCConnection, JSON, CallBack, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
                "Data Permission Filter"),
            if true = FIlterUpdated:value then
                if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                    OdbcConnection:execCommand(sql_updateDataFilterForRenamedEntitySystemVersioned,
                        [string(json::asString(JSON)), integer(UserID), integer(ID)])
                else
                    OdbcConnection:execCommand(sql_updateDataFilterForRenamedEntity, [string(json::asString(JSON)), integer(ID)])
                end if
            end if
        end foreach,
        %
        if true = AnyUpdates:value then
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions),
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissionsDef),
            clearAllCache()
        end if.

%=====================================================================================================
% AQL Validation
%=====================================================================================================
constants
    sql_selectAllDataPermissions = "SELECT dataPermissionID, aql FROM wwDataPermissions".
    sql_selectAllDataPermissionsDef = "SELECT id, dataSourceID, title, entity, dataFilter FROM wwDataPermissionsDef".

class predicates
    onAQLValidate : dataSources::validationResponder.
clauses
    onAQLValidate(ODBCConnection) = S:getString() :-
        log::write(log::debug, "Validate Workspaces"),
        S = outputStream_string::new(),
        %
        % Validate entities
        PermissionsDefStmt = OdbcConnection:execDirect(sql_selectAllDataPermissionsDef),
        ServerType = getServerType(ODBCConnection),
        if ServerType = oracle then
            PermissionsDefStmt:bindCol_string(3, 1024),
            PermissionsDefStmt:bindCol_string(4, 102400),
            PermissionsDefStmt:bindCol_string(5, 102400)
        end if,
        PermissionsDefMap = mapM_redBlack::new(),
        foreach PermissionsDefStmt:fetch_nd() do
            ID = PermissionsDefStmt:getColumnValue_integer(1),
            DataSourceId = PermissionsDefStmt:getColumnValue_integer(2),
            TitleValue = PermissionsDefStmt:getColumnValue(3),
            if TitleValue = core::string(Title) then
            elseif TitleValue = core::string8(V) then
                Title = string8::fromUtf8(V)
            else
                Title = ""
            end if,
            EntityValue = PermissionsDefStmt:getColumnValue_string(4),
            Entity = if EntityValue = " " then "" else EntityValue end if,
            FilterValue = PermissionsDefStmt:getColumnValue(5),
            if FilterValue = core::string(Filter) then
            elseif FilterValue = core::string8(V1) then
                Filter = string8::fromUtf8(V1)
            else
                Filter = ""
            end if,
            PermissionsDefMap:set(Id, tuple(DataSourceID, Title, Entity, Filter))
        end foreach,
        PermissionsDefStmt:free(),
        foreach tuple(DataPermissionId, tuple(DataSourceID, Title, Entity, Filter)) in PermissionsDefMap do
            try
                EntityModel = dataSources::getEntityModel(ODBCConnection, DataSourceID),
                if Entity <> "" then
                    if _ = EntityModel:tryGetEntity(Entity) then
                    else
                        S:writef("\nFor the DataSource: '%', with the Data Permission Definition: '%', the entity: '%' is unknown\n",
                            dataSources::getNameById(ODBCConnection, DataSourceId), Title, Entity)
                    end if
                end if,
                CallBack =
                    { (tuple(Error, AttributeReference)) :-
                        if Error = jsonWithAQL::error_InvalidAttrRef then
                            S:writef(
                                "\nFor the DataSource: '%', with the Data Permission Definition: '%', the Filter has invalid attribute referrence: %\n",
                                dataSources::getNameById(ODBCConnection, DataSourceId), Title, AttributeReference)
                        end if
                    },
                jsonWithAQL::validate(ODBCConnection, json::fromstring(Filter), CallBack, "Data Permission Filter", Title)
            catch _ do
                S:writef("DataSource % does not exist for the Data Permission Definition: % (will be deleted)\n", DataSourceID, Title),
                deleteDataPermissionDef(ODBCConnection, [DataPermissionID])
            end try
        end foreach,
        %
        % Validate AQL references to users
        PermissionsStmt = OdbcConnection:execDirect(sql_selectAllDataPermissions),
        try
            if ServerType = oracle then
                PermissionsStmt:bindCol_string(2, 102400)
            end if,
            foreach PermissionsStmt:fetch_nd() do
                DataPermissionID = PermissionsStmt:getColumnValue_integer(1),
                UserReferenceValue = PermissionsStmt:getColumnValue(2),
                if UserReferenceValue = core::string(UserReferenceAQL) then
                elseif UserReferenceValue = core::string8(V) then
                    UserReferenceAQL = string8::fromUtf8(V)
                else
                    UserReferenceAQL = ""
                end if,
                tuple(DataSourceID, PermisionTitle, _, _) = PermissionsDefMap:get(DataPermissionID),
                EntityModel = dataSources::getEntityModel(ODBCConnection, DataSourceID),
                if UserReferenceAQL = "" or jsonWithAQL::isValidAttributeReference(EntityModel, string::split_delimiter(UserReferenceAQL, ".")) then
                else
                    S:writef("For the DataSource: %, with the Data Permission Definition: %, the Attribute User Reference: % is invalid\n",
                        dataSources::getNameById(ODBCConnection, DataSourceId), PermisionTitle, UserReferenceAQL)
                end if
            end foreach
        finally
            PermissionsStmt:free()
        end try.

%=====================================================================================================
% Insert new Data Permission Definition
%=====================================================================================================
constants
    sql_insertDataPermissionDefMSSQL =
        "INSERT INTO wwDataPermissionsDef WITH(TABLOCK) (dataSourceId, entity, title, dataPermissions, dataFilter, groupID) VALUES (?, ?, ?, ?, ?, ?)".
    sql_insertDataPermissionDefOracle = % also PostgreSQL
        "INSERT INTO wwDataPermissionsDef (dataSourceId, entity, title, dataPermissions, dataFilter, groupID) VALUES (?, ?, ?, ?, ?, ?)".
    sql_insertDataPermissionDefSystemVersioned =
        "INSERT INTO wwDataPermissionsDef WITH(TABLOCK) (dataSourceId, entity, title, dataPermissions, dataFilter, groupID, SysUser) VALUES (?, ?, ?, ?, ?, ?, ?)".
    sql_setGroupID = "update wwDataPermissionsDef set groupID=? where id = ?".
    sql_setGroupIDSystemVersioned = "update wwDataPermissionsDef set groupID=?, SysUser=? where id = ?".
    sql_getIdentity = "SELECT @@IDENTITY".
    pgsql_getIdentity = "SELECT CAST(lastval() AS integer)".

clauses
    insertDataPermissionDefList(OdbcConnection, DataSourceID, EntityList, Title, DataPermissions, DataFilter_opt, CurrentUser) =
            DataPermissionID:value :-
        DataPermissionID = varM_integer::new(-1),
        DataFilter = if DataFilterArray = DataFilter_opt:isSome() then string(json::asString(a(DataFilterArray))) else none end if,
        ServerType = getServerType(ODBCConnection),
        if _ = isExists(ODBCConnection, DataSourceID, Title) then
            serviceException::frontendErrorf("Data Permission % already exists", Title)
        end if,
        ExistingUserID = if CurrentUser = userStore::systemUser then userStore::user_administrator else CurrentUser end if,
        foreach Entity in EntityList do
            EntityNorm = if ServerType <> oracle then Entity elseif Entity = "" then " " else Entity end if,
            if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                ODBCConnection:execCommand(sql_insertDataPermissionDefSystemVersioned,
                    [
                        integer(DataSourceId),
                        string(EntityNorm),
                        string(Title),
                        unsigned(DataPermissions),
                        DataFilter,
                        integer(-1),
                        integer(ExistingUserID)
                    ])
            else
                ODBCConnection:execCommand(
                    if ServerType = ms_sql then
                        sql_insertDataPermissionDefMSSQL
                    else
                        sql_insertDataPermissionDefOracle
                    end if,
                    [integer(DataSourceId), string(EntityNorm), string(Title), unsigned(DataPermissions), DataFilter, integer(-1)])
            end if,
            Stmt =
                if ServerType = ms_sql then
                    ODBCConnection:execDirect(sql_getIdentity)
                elseif ServerType = postgreSql then
                    ODBCConnection:execDirect(pgsql_getIdentity)
                else
                    ODBCConnection:execDirect(string::format("select seq_%.currval from dual", "wwDataPermissionsDef"))
                end if,
            try
                Stmt:bindCol_integer(1),
                if not(Stmt:fetch()) then
                    serviceException::internalError("Could not retrieve Identity value")
                end if,
                ID = Stmt:getColumnValue_integer(1),
                if DataPermissionID:value = -1 then
                    DataPermissionID:value := ID
                end if,
                if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                    ODBCConnection:execCommand(sql_setGroupIDSystemVersioned, [integer(DataPermissionID:value), integer(ExistingUserID), integer(ID)])
                else
                    ODBCConnection:execCommand(sql_setGroupID, [integer(DataPermissionID:value), integer(ID)])
                end if
            finally
                Stmt:free()
            end try
        end foreach,
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissionsDef),
        clearAllCache().

%=====================================================================================================
% Update Data Permission Definition
%=====================================================================================================
clauses
    updateDataPermissionDefByUser(OdbcConnection, DataPermissionGroupID, EntityList, Title_opt, DataPermissions_opt, DataFilter_opt, CurrentUser) :-
        updateDataPermissionDef(OdbcConnection, DataPermissionGroupID, EntityList, Title_opt, DataPermissions_opt, DataFilter_opt, CurrentUser).

constants
    sql_updateDataPermissionDef = "UPDATE wwDataPermissionsDef SET % WHERE groupID = ?".
    sql_updateDataPermissionDefSystemVersioned = "UPDATE wwDataPermissionsDef SET %, SysUser=? WHERE groupID = ?".
    sql_insertNewDataPermissionDef =
        "INSERT INTO wwDataPermissionsDef (dataSourceId, entity, title, dataPermissions, dataFilter, groupID) VALUES (?, ?, ?, ?, ?, ?)".
    sql_insertNewDataPermissionDefSystemVersioned =
        "INSERT INTO wwDataPermissionsDef (dataSourceId, entity, title, dataPermissions, dataFilter, groupID, SysUser) VALUES (?, ?, ?, ?, ?, ?, ?)".

class predicates
    updateDataPermissionDef : (odbcConnection, integer DataPermissionGroupID, string* EntityList, optional{string} Title,
        optional{integer} DataPermissions, optional{jsonValue*} DataFilter, integer CurrentUser).
clauses
    updateDataPermissionDef(OdbcConnection, DataPermissionGroupID, EntityList, Title_opt, DataPermissions_opt, DataFilter_opt, CurrentUser) :-
        List = getEntityListForTheGroup(OdbcConnection, DataPermissionGroupID),
        ExistingEntityList = [ E || tuple(_, s(E), _, _, _, _) in List ],
        ListToAdd = list::difference(EntityList, ExistingEntityList),
        tuple(ID, _, DataSourceID, Title, DataPermissions, DataFilterToAdd) =
            list::tryGetNth(0, List) otherwise serviceException::userError("Could not retrieve Data Permission Definition"),
        tuple(UserOrGroupList, AqlUserRefList) = getUsersForDataPermission(ODBCConnection, ID),
        ServerType = getServerType(ODBCConnection),
        ExistingUserID = if CurrentUser = userStore::systemUser then userStore::user_administrator else CurrentUser end if,
        foreach Entity in ListToadd do
            EntityNorm = if ServerType <> oracle then Entity elseif Entity = "" then " " else Entity end if,
            if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                ODBCConnection:execCommand(sql_insertNewDataPermissionDefSystemVersioned,
                    [
                        integer(DataSourceId),
                        string(EntityNorm),
                        string(Title),
                        integer(DataPermissions),
                        string(DataFilterToAdd),
                        integer(DataPermissionGroupID),
                        integer(ExistingUserID)
                    ])
            else
                ODBCConnection:execCommand(sql_insertNewDataPermissionDef,
                    [
                        integer(DataSourceId),
                        string(EntityNorm),
                        string(Title),
                        integer(DataPermissions),
                        string(DataFilterToAdd),
                        integer(DataPermissionGroupID)
                    ])
            end if,
            Stmt =
                if ServerType = ms_sql then
                    ODBCConnection:execDirect(sql_getIdentity)
                elseif ServerType = postgreSql then
                    ODBCConnection:execDirect(pgsql_getIdentity)
                else
                    ODBCConnection:execDirect(string::format("select seq_%.currval from dual", "wwDataPermissionsDef"))
                end if,
            try
                Stmt:bindCol_integer(1),
                if not(Stmt:fetch()) then
                    serviceException::internalError("Could not retrieve Identity value")
                end if,
                NewIdentityID = Stmt:getColumnValue_integer(1),
                foreach UserOrGroup in UserOrGroupList do
                    if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissions") then
                        ODBCConnection:execCommand(sql_addDataPermissionForUserGroupSystemVersioned,
                            [integer(UserOrGroup), integer(NewIdentityID), integer(ExistingUserID)])
                    else
                        ODBCConnection:execCommand(sql_addDataPermissionForUserGroup, [integer(UserOrGroup), integer(NewIdentityID)])
                    end if
                end foreach,
                foreach AqlUserRef in AqlUserRefList do
                    if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissions") then
                        ODBCConnection:execCommand(sql_addDataPermissionForAqlUserSystemVersioned,
                            [string(string::concatWithDelimiter(AqlUserRef, ".")), integer(NewIdentityID), integer(ExistingUserID)])
                    else
                        ODBCConnection:execCommand(sql_addDataPermissionForAqlUser,
                            [string(string::concatWithDelimiter(AqlUserRef, ".")), integer(NewIdentityID)])
                    end if
                end foreach
            finally
                Stmt:free()
            end try
        end foreach,
        ListToDelete = list::difference(ExistingEntityList, EntityList),
        IdsToDelete =
            [ IdToDelete ||
                tuple(IdToDelete, s(E), _, _, _, _) in List,
                E in ListToDelete
            ],
        deleteDataPermissionDef(ODBCConnection, IdsToDelete),
        TitleOrEmpty = if Title_opt = none then "" else "title = ?" end if,
        DataPermissionsOrEmpty = if DataPermissions_opt = none then "" else "dataPermissions = ?" end if,
        DataFilterOrEmpty = if DataFilter_opt = none then "" else "dataFilter = ?" end if,
        ArgsFiltered = list::filter([TitleOrEmpty, DataPermissionsOrEmpty, DataFilterOrEmpty], { (S) :- S <> "" }),
        ArgsConcatenated = string::concatWithDelimiter(ArgsFiltered, ", "),
        SqlUpdate =
            if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                string::format(sql_updateDataPermissionDefSystemVersioned, ArgsConcatenated)
            else
                string::format(sql_updateDataPermissionDef, ArgsConcatenated)
            end if,
        % Find SQL parameters
        TitleOrNone = if Title_opt:isSome() = Title1 then string(Title1) else none end if,
        DataPermissionsOrNone = if DataPermissions_opt:isSome() = DataPermissions1 then integer(DataPermissions1) else none end if,
        DataFilterOrNone = if DataFilter_opt:isSome() = DataFilter1 then string(json::asString(a(DataFilter1))) else none end if,
        SqlParams = list::filter([TitleOrNone, DataPermissionsOrNone, DataFilterOrNone, integer(DataPermissionGroupID)], { (X) :- X <> none }),
        % Execute SQL if something was changed
        if SqlParams <> [] then
            NewTitle = if Title_opt = some(T) then T else "" end if,
            if isExistsEx(ODBCConnection, DataSourceID, NewTitle, DataPermissionGroupID) then
                serviceException::frontendErrorf("Data Permission % already exists", NewTitle)
            end if,
            if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissionsDef") then
                OdbcConnection:execCommand(SqlUpdate, list::append(SqlParams, [integer(ExistingUserID)]))
            else
                OdbcConnection:execCommand(SqlUpdate, SqlParams)
            end if,
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissionsDef),
            clearAllCache()
        end if.

%=====================================================================================================
% Delete Data Permission Definition
%=====================================================================================================
clauses
    deleteDataPermissionDefByUser(OdbcConnection, DataPermissionGroupID) :-
        deleteDataPermissionDefByGroupID(ODBCConnection, DataPermissionGroupID).

constants
    sql_getIDs = "SELECT id FROM wwDataPermissionsDef WHERE groupID = ?".
    sql_deleteDataPermissionDef = "DELETE FROM wwDataPermissionsDef WHERE id = ?".
    sql_deleteDataPermissionIDMSSQL = "DELETE FROM wwDataPermissions WITH(TABLOCK) WHERE dataPermissionID = ?".
    sql_deleteDataPermissionIDOracle = "DELETE FROM wwDataPermissions WHERE dataPermissionID = ?". % also PostgreSQL

class predicates
    deleteDataPermissionDefByGroupID : (odbcConnection, integer DataPermissionGroupID).
clauses
    deleteDataPermissionDefByGroupID(OdbcConnection, DataPermissionGroupID) :-
        Stmt = OdbcConnection:execDirect(sql_getIDs, [integer(DataPermissionGroupID)]),
        try
            IDList =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try,
        deleteDataPermissionDef(ODBCConnection, IDList).

class predicates
    deleteDataPermissionDef : (odbcConnection, integer* DataPermissionID).
clauses
    deleteDataPermissionDef(ODBCConnection, DataPermissionIDList) :-
        SQLDelete = if getServerType(ODBCConnection) = ms_sql then sql_deleteDataPermissionIDMSSQL else sql_deleteDataPermissionIDOracle end if,
        foreach ID in DataPermissionIDList do
            OdbcConnection:execCommand(SQLDelete, [integer(ID)]),
            OdbcConnection:execCommand(sql_deleteDataPermissionDef, [integer(ID)])
        end foreach,
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissionsDef),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions),
        clearAllCache().

%=====================================================================================================
% Get all Data Permission Definitions
%=====================================================================================================
constants
    sql_getDataPermissionDef = "SELECT entity, title, dataPermissions, dataFilter FROM wwDataPermissionsDef WHERE id = ?".

clauses
    getDataPermissionDef(OdbcConnection, DataPermissionGroupID) = Definition :-
        List = getEntityListForTheGroup(OdbcConnection, DataPermissionGroupID),
        SQLServerType = getServerType(ODBCConnection),
        EntityList =
            [ Entity ||
                tuple(_, E, _, _, _, _) in List,
                Entity = if SQLServerType <> oracle then E elseif E = s(" ") then s("") else E end if
            ],
        tuple(DataPermissionID, _, _, _, _, _) =
            list::tryGetNth(0, List) otherwise serviceException::userError("Could not retrieve Data Permission Definition"),
        Stmt1 = OdbcConnection:execDirect(sql_getDataPermissionDef, [integer(DataPermissionID)]),
        try
            if SQLServerType = oracle then
                Stmt1:bindCol_string(1, 102400),
                Stmt1:bindCol_string(2, 102400),
                Stmt1:bindCol_string(4, 102400)
            end if,
            if Stmt1:fetch() then
                _Entity = Stmt1:getColumnValue_string(1),
                TitleValue = Stmt1:getColumnValue(2),
                if TitleValue = core::string(Title) then
                elseif TitleValue = core::string8(V) then
                    Title = string8::fromUtf8(V)
                else
                    Title = ""
                end if,
                CRUD = convert(unsigned, Stmt1:getColumnValue_integer(3)),
                DataFilterString = Stmt1:getColumnValue(4),
                if string(JSONDataFilter) = DataFilterString and JSONDataFilter >< "" then
                    a(DataFilter) == json::fromString(JSONDataFilter)
                else
                    DataFilter = []
                end if,
                Definition = tuple(EntityList, Title, CRUD, DataFilter)
            else
                serviceException::userError("Could not retrieve Data Permission Definition")
            end if
        finally
            Stmt1:free()
        end try.

%=====================================================================================================
% Get entity list for the group
%=====================================================================================================
constants
    sql_getIDsAndEntities = "SELECT id, entity, dataSourceId, title, dataPermissions, dataFilter FROM wwDataPermissionsDef WHERE groupID = ?".

class predicates
    getEntityListForTheGroup : (odbcConnection OdbcConnection, integer DataPermissionGroupID)
        -> tuple{integer ID, jsonValue Entity, integer DataSourceID, string Title, integer DataPermission, string DataFilter}*.
clauses
    getEntityListForTheGroup(OdbcConnection, DataPermissionGroupID) = List :-
        Stmt = OdbcConnection:execDirect(sql_getIDsAndEntities, [integer(DataPermissionGroupID)]),
        try
            if getServerType(ODBCConnection) = oracle then
                Stmt:bindCol_string(2, 102400),
                Stmt:bindCol_string(4, 102400),
                Stmt:bindCol_string(6, 102400)
            end if,
            List =
                [ tuple(ID, s(Entity), DataSourceID, Title, DataPermissions, DataFilterString) ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1),
                    Entity = Stmt:getColumnValue_string(2),
                    DataSourceID = Stmt:getColumnValue_integer(3),
                    TitleValue = Stmt:getColumnValue(4),
                    if TitleValue = core::string(Title) then
                    elseif TitleValue = core::string8(V) then
                        Title = string8::fromUtf8(V)
                    else
                        Title = ""
                    end if,
                    DataPermissions = Stmt:getColumnValue_integer(5),
                    DataFilterStringValue = Stmt:getColumnValue(6),
                    if DataFilterStringValue = core::string(DataFilterString) then
                    elseif DataFilterStringValue = core::string8(V1) then
                        DataFilterString = string8::fromUtf8(V1)
                    else
                        DataFilterString = ""
                    end if
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Get all Data Permission Definitions
%=====================================================================================================
constants
    sql_getDataPermissionsOverview = @"SELECT wwDataPermissionsDef.id, wwDataPermissionsDef.groupID, wwDataPermissionsDef.title, wwDataPermissions.userID, wwDataPermissions.aql
        FROM wwDataPermissionsDef
        LEFT JOIN wwDataPermissions ON wwDataPermissionsDef.id=wwDataPermissions.dataPermissionID
        WHERE  wwDataPermissionsDef.dataSourceId = ?".

clauses
    getAllDataPermissions(OdbcConnection, DataSourceID) = Definitions :-
        Map = mapM_redBlack::new(),
        Stmt = OdbcConnection:execDirect(sql_getDataPermissionsOverview, [integer(DataSourceId)]),
        try
            if getServerType(ODBCConnection) = oracle then
                Stmt:bindCol_string(5, 102400)
            end if,
            foreach Stmt:fetch_nd() do
                DataPermissionID = Stmt:getColumnValue_integer(1),
                DataPermissionGroupID = Stmt:getColumnValue_integer(2),
                TitleValue = Stmt:getColumnValue(3),
                if TitleValue = core::string(Title) then
                elseif TitleValue = core::string8(V) then
                    Title = string8::fromUtf8(V)
                else
                    Title = ""
                end if,
                UserOrGroupValue = Stmt:getColumnValue(4),
                if UserOrGroupValue = core::integer(UserOrGroup) then
                else
                    UserOrGroup = 0
                end if,
                AQLUserAttribStrValue = Stmt:getColumnValue(5),
                if AQLUserAttribStrValue = core::string(AQLUserAttribStr) then
                    AQLUserList = if AQLUserAttribStr >< "" then string::split_delimiter(AQLUserAttribStr, ".") else [] end if
                elseif AQLUserAttribStrValue = core::string8(V1) then
                    AQLUserAttribStr = string8::fromUtf8(V1),
                    AQLUserList = if AQLUserAttribStr >< "" then string::split_delimiter(AQLUserAttribStr, ".") else [] end if
                else
                    AQLUserList = []
                end if,
                if tuple(_, _Title, OldUserOrGroupList, OldAQLUserAttribList) = Map:tryGet(DataPermissionID) then
                    NewUserOrGroupList = if UserOrGroup >< 0 then [UserOrGroup | OldUserOrGroupList] else OldUserOrGroupList end if,
                    NewAQLUserAttribList = if AQLUserList >< [] then [AQLUserList | OldAQLUserAttribList] else OldAQLUserAttribList end if,
                    Map:set(DataPermissionID, tuple(DataPermissionGroupID, Title, NewUserOrGroupList, NewAQLUserAttribList))
                else
                    NewUserOrGroupList = if UserOrGroup >< 0 then [UserOrGroup] else [] end if,
                    NewAQLUserAttribList = if AQLUserList >< [] then [AQLUserList] else [] end if,
                    Map:set(DataPermissionID, tuple(DataPermissionGroupID, Title, NewUserOrGroupList, NewAQLUserAttribList))
                end if
            end foreach
        finally
            Stmt:free()
        end try,
        Temp =
            [ tuple(DataPermissionGroupID, Title, UserAndGroupList, AQLAttribList) ||
                tuple(_DataPermissionID, tuple(DataPermissionGroupID, Title, UserAndGroupList, AQLAttribList)) in Map
            ],
        Definitions = list::removeDuplicates(Temp).

%=====================================================================================================
% Get users for a given Data Permission Definition
%=====================================================================================================
constants
    sql_getUsersAndGroupsForDataPermission = "SELECT userID, aql FROM wwDataPermissions WHERE dataPermissionID = ?".

clauses
    getUsersForDataPermission(ODBCConnection, DataPermissionID) = tuple(UserOrGroupList, UserAttributeRefList) :-
        Stmt = ODBCConnection:execDirect(sql_getUsersAndGroupsForDataPermission, [integer(DataPermissionID)]),
        try
            UserOrGroupSet = setM_redBlack::new(),
            AQLUserSet = setM_redBlack::new(),
            foreach Stmt:fetch_nd() do
                if Stmt:getColumnValue(1) = integer(UserOrGroup) then
                    UserOrGroupSet:insert(UserOrGroup)
                end if,
                if Stmt:getColumnValue(2) = string(AQLUser) and AQLUser >< "" then
                    AQLUserSet:insert(string::split_delimiter(AQLUser, "."))
                end if
            end foreach
        finally
            Stmt:free()
        end try,
        UserOrGroupList = [ UserOrGroup || UserOrGroup in UserOrGroupSet ],
        UserAttributeRefList = [ AqlUser || AqlUser in AQLUserSet ].

%=====================================================================================================
% Set users for a given Data Permission Definition
%=====================================================================================================
constants
    sql_addDataPermissionForUserGroup = "INSERT INTO wwDataPermissions (userID, dataPermissionID) VALUES (?,?)".
    sql_addDataPermissionForUserGroupSystemVersioned = "INSERT INTO wwDataPermissions (userID, dataPermissionID,SysUser) VALUES (?,?,?)".
    sql_addDataPermissionForAqlUser = "INSERT INTO wwDataPermissions (aql, dataPermissionID) VALUES (?,?)".
    sql_addDataPermissionForAqlUserSystemVersioned = "INSERT INTO wwDataPermissions (aql, dataPermissionID,SysUser) VALUES (?,?,?)".

clauses
    setUsersForDataPermission(ODBCConnection, DataPermissionGroupID, UserOrGroupList, AqlUserRefList, CurrentUser) :-
        Stmt = OdbcConnection:execDirect(sql_getIDs, [integer(DataPermissionGroupID)]),
        try
            DataPermissionIDList =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try,
        SQLDelete = if getServerType(ODBCConnection) = ms_sql then sql_deleteDataPermissionIDMSSQL else sql_deleteDataPermissionIDOracle end if,
        foreach DataPermissionID in DataPermissionIDList do
            ODBCConnection:execCommand(SQLDelete, [integer(DataPermissionID)]),
            foreach UserOrGroup in UserOrGroupList do
                if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissions") then
                    ODBCConnection:execCommand(sql_addDataPermissionForUserGroupSystemVersioned,
                        [integer(UserOrGroup), integer(DataPermissionID), integer(CurrentUser)])
                else
                    ODBCConnection:execCommand(sql_addDataPermissionForUserGroup, [integer(UserOrGroup), integer(DataPermissionID)])
                end if
            end foreach,
            foreach AqlUserRef in AqlUserRefList do
                if dataSources::isSysUserExists(ODBCConnection, "wwDataPermissions") then
                    ODBCConnection:execCommand(sql_addDataPermissionForAqlUserSystemVersioned,
                        [string(string::concatWithDelimiter(AqlUserRef, ".")), integer(DataPermissionID), integer(CurrentUser)])
                else
                    ODBCConnection:execCommand(sql_addDataPermissionForAqlUser,
                        [string(string::concatWithDelimiter(AqlUserRef, ".")), integer(DataPermissionID)])
                end if
            end foreach
        end foreach,
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions),
        clearAllCache().

%=====================================================================================================
%  Permission calculation when accessing the data
%=====================================================================================================
%
%=====================================================================================================
% Get Data Permission Filter for CRUD accessing one Entity (User, DataSource,Entity,Accessmode)
% Return:
%   - Exception if user do not have access to the Data
%   - Empty list if User has been granted static permissions (direct or group membership, and no data filtering)
%   - Filter for dynamic permission granting
%=====================================================================================================
clauses
    getUserDataPermissionsForEntity(OdbcConnection, User, DataSourceID, Entity, AccessMode) = Filter :-
        tuple(Filter, AccessGranted) = getPermissionsEntityFilter(OdbcConnection, User, DataSourceID, Entity, AccessMode),
        if AccessGranted = false then
            Permission = permission2Str(AccessMode),
            serviceException::userErrorf("User does not have %s permission for Entity '%s'", Permission, Entity)
        end if.

class predicates
    permission2Str : (unsigned PermissionInt) -> string PermissionStr.
clauses
    permission2Str(createPermission) = "'create'" :-
        !.
    permission2Str(readPermission) = "'read'" :-
        !.
    permission2Str(updatePermission) = "'update'" :-
        !.
    permission2Str(deletePermission) = "'delete'" :-
        !.
    permission2Str(_) = "proper".

%=====================================================================================================
% Return a Permission Filter for the given User, and the list of Entities referred
% Return:
%   - Exception if user do not have access to the Data
%   - Empty list if User has been granted static permissions (direct or group membership, and no data filtering)
%   - Filter for dynamic permission granting
%=====================================================================================================
clauses
    getUserFilterForRead(OdbcConnection, User, DataSourceID, EntitiesRefered) = Result :-
        L =
            [ FilterForEntity ||
                Entity in EntitiesRefered,
                tuple(FilterFromPermission, AccessGranted) = getPermissionsEntityFilter(OdbcConnection, User, DataSourceID, Entity, readPermission),
                if AccessGranted = false then
                    serviceException::userError("User has no read permission for Entity: ", Entity)
                else
                    FilterForEntity = FilterFromPermission
                end if,
                FilterForEntity <> aql::null
            ],
        Result = if L = [] then aql::null else aql::and_(L) end if.

%=====================================================================================================
% Get data permissions for a User and Entity
% Return:
%   - tupple(Bool AccessGranted,Filter) if at least one permission exists for the (Entity,Accessmode)
%=====================================================================================================
class predicates
    getPermissionsEntityFilter : (odbcConnection, integer User, integer DataSourceId, string Entity, unsigned AccessMode) -> returnUserDataPermission.
clauses
    getPermissionsEntityFilter(OdbcConnection, User, DataSourceID, Entity, AccessMode) = ReturnUserPermission :-
        if ReturnUserPermission = userPermissionCache:tryGet(tuple(User, DataSourceID, Entity, AccessMode)) then
        else
            DataPermissionsTableCache = getTableCache(OdbcConnection),
            P1 = if R1 = DataPermissionsTableCache:tryGet(tuple(DataSourceID, Entity)) then R1 else [] end if,
            P2 = if R2 = DataPermissionsTableCache:tryGet(tuple(DataSourceID, "")) then R2 else [] end if,
            DataPermissionsForEntity = list::append(P1, P2),
            if DataPermissionsForEntity <> [] then
                GroupList = userStore:getGroupsWhereMemberBelongs(OdbcConnection, User),
                AccessUserList = [User | [ -G || G in GroupList ]],
                ReturnUserPermission = getDataPermissionDefsForUser(DataPermissionsForEntity, User, AccessUserList, AccessMode),
                userPermissionCache:set(tuple(User, DataSourceID, Entity, AccessMode), ReturnUserPermission)
            else
                ReturnUserPermission = tuple(aql::null, false),
                userPermissionCache:set(tuple(User, DataSourceID, Entity, AccessMode), ReturnUserPermission)
            end if
        end if.

%=====================================================================================================
% Calculate Data Permission Definitions for a User
%
% Fail-closed: if no permission covers the requested access mode this returns AccessGranted = false,
% and both callers (getUserDataPermissionsForEntity, getUserFilterForRead) turn that into an exception.
% The comment that used to sit here said the opposite - "if no Permission is defined for specified mode
% it means access is allowed, so predicate fails!" - which was wrong twice over: access is denied, and
% the predicate returns false rather than failing.
%
% What follows from the real behaviour: the entity model is not the access boundary, the data permission
% is. A freshly installed platform answers no AQL query from anyone, including the administrator, until
% an administrator defines a data permission. But a grant is entity-level and carries every attribute
% the entity has, so a read permission on wwUsers is also a read permission on wwUsers.password.
%=====================================================================================================
class predicates
    getDataPermissionDefsForUser : (dataPermission*, integer User, integer* GroupUserList, unsigned AccessMode) -> returnUserDataPermission.
clauses
    getDataPermissionDefsForUser(DataPermissionsForEntity, User, GroupsWhereUserIsMember, AccessMode) = ReturnUserDataPermission :-
        % Filter the list of permissions by specifiedaccessmode
        PermissionsForAccessMode =
            [ tuple(tuple(Filter, CRUD), GroupUserList, AQLAttribSpec) ||
                tuple(tuple(Filter, CRUD), GroupUserList, AQLAttribSpec) in DataPermissionsForEntity,
                bit::isSet(CRUD, AccessMode)
            ],
        % If no permissions are specifiedd for the
        if PermissionsForAccessMode = [] then
            ReturnUserDataPermission = tuple(aql::null, false)
        else
            % Find the list of permissions relevant for given User
            StaticPermissionsForUser =
                [ FilterElem ||
                    tuple(tuple(FilterElem, _), GroupUserList, _) in PermissionsForAccessMode,
                    if not((U in GroupUserList and (U = User or U in GroupsWhereUserIsMember))) then
                        fail
                    end if
                ],
            if aql::null in StaticPermissionsForUser then
                ReturnUserDataPermission = tuple(aql::null, true)
            else
                StaticPermissionsForUserNoDulicates = list::removeDuplicates(StaticPermissionsForUser),
                AQLFilterList =
                    [ AQLFilter ||
                        tuple(tuple(_, _), _, ListOfAQLAttribSpec) in PermissionsForAccessMode,
                        AQLAttribSpec in ListOfAQLAttribSpec,
                        AQLAttribSpec >< [],
                        AQLFilter = constructFilterForAQLSpec(AQLAttribSpec, User)
                    ],
                ORFilterList = list::append(StaticPermissionsForUserNoDulicates, AQLFilterList),
                Filter = aql::or_(ORFilterList),
                if StaticPermissionsForUserNoDulicates = [] and AQLFilterList = [] then
                    ReturnUserDataPermission = tuple(aql::null, false)
                else
                    ReturnUserDataPermission = tuple(Filter, true)
                end if
            end if
        end if.

%=====================================================================================================
% Construct AQL filter for testing if user is member of the specified users by AQL reference like "Airport.Coordinators"
%=====================================================================================================
class predicates
    constructFilterForAQLSpec : (jsonValue* AttribSpec, integer User) -> aql::expression AQLFilterExpression.
clauses
    constructFilterForAQLSpec(JSONAttribSpec, User) =
            aql::relation(aql::attrRef(AttributeReference, aql::getLinkedValue), aql::eq, aql::value(aql::i(User)), true) :-
        AttributeReference = parseinput::getAttributeListFromArray(JSONAttribSpec).

%=====================================================================================================
% Export data permissions
%=====================================================================================================
clauses
    exportDataPermissions(OdbcConnection, DataSourceIDList) = a(JSONLIST) :-
        DSList =
            if DataSourceIDList = [] then [ ID || tuple(Id, _, _, _, _, _, _, _) in dataSources::getAll(ODBCConnection) ] else DataSourceIDList end if,
        JSONList =
            [ o(Object) ||
                DataSourceID in DSList,
                if Name = dataSources::tryGetNameByID(ODBCConnection, DataSourceID) then
                    DataPermissions = getAllDataPermissions(ODBCConnection, DataSourceId),
                    Objects =
                        [ o(DPObject) ||
                            tuple(DataPermissionGroupID, _Title, UserAndGroupsList, _UserAttributeRefList) in DataPermissions,
                            tuple(EntityList, Title, CRUD, DataFilter) = getDataPermissionDef(ODBCConnection, DataPermissionGroupID),
                            DPObject = jsonObject::new(),
                            DPObject:set_string("Title", Title),
                            if EntityList = [s("")] then
                                DPObject:set_array("EntityList", [])
                            else
                                DPObject:set_array("EntityList", EntityList)
                            end if,
                            DPObject:set_integer("CRUD", convert(integer, CRUD)),
                            renameDataSourceIDs(ODBCConnection, DataFilter),
                            DPObject:set_array("DataFilter", DataFilter),
                            Users =
                                [ s(UserEmail) ||
                                    UserID in UserAndGroupsList,
                                    UserID > 0,
                                    try
                                        User = userStore:getUserById(ODBCConnection, UserID),
                                        UserEmail = User:eMail
                                    catch _ do
                                        fail
                                    end try
                                ],
                            Groups =
                                [ s(GroupName) ||
                                    Group in UserAndGroupsList,
                                    Group < 0,
                                    try
                                        GroupName = userStore:getGroupName(ODBCConnection, -Group)
                                    catch _ do
                                        fail
                                    end try
                                ],
                            DPObject:set_array("Users", Users),
                            DPObject:set_array("Groups", Groups)
                        ],
                    Object = jsonObject::new(),
                    Object:set_string("Name", Name),
                    Object:set_array("Permissions", Objects)
                else
                    exception::raise_DefiniteUser(string::format("Invalid Datasource: %", DataSourceID))
                end if
            ].

%=====================================================================================================
% Import data permissions
%=====================================================================================================
clauses
    importDataPermissions(OdbcConnection, ImportAsJSON, User, Override) = Messages :-
        Messages = setM_redBlack::new(),
        try
            if a(List) = ImportAsJSON then
                foreach V in List do
                    if V = o(O) then
                        if Name = O:tryGet_string("Name") and DataSourceID = dataSources::tryGetIDByName(OdbcConnection, Name) then
                            if Permissions = O:tryGet_array("Permissions") then
                                PermissionList =
                                    [ tuple(CRUD, EntityList, Title, DataFilter, DataPermissionGroupID, UserAndGroupList, Exists) ||
                                        o(Permission) in Permissions,
                                        CRUD = Permission:tryGet_integer("CRUD"),
                                        EntityListJSON = Permission:tryGet_array("EntityList"),
                                        EntityListTemp = [ Entity || s(Entity) in EntityListJSON ],
                                        EntityList = if EntityListTemp = [] then [""] else EntityListTemp end if,
                                        Title = Permission:tryGet_string("Title"),
                                        DataFilter = Permission:tryGet_array("DataFilter"),
                                        renameDataSourceNames(ODBCConnection, DataFilter),
                                        if ID = isExists(ODBCConnection, DataSourceID, Title) then
                                            Exists = true,
                                            DataPermissionGroupID = ID
                                        else
                                            Exists = false,
                                            DataPermissionGroupID = -1
                                        end if,
                                        UserList =
                                            if Users = Permission:tryGet_array("Users") then
                                                [ UserID ||
                                                    s(UserEmail) in Users,
                                                    U = userStore:tryGetUserByEmail(ODBCConnection, UserEmail, false),
                                                    UserID = U:id
                                                ]
                                            else
                                                []
                                            end if,
                                        GroupList =
                                            if Groups = Permission:tryGet_array("Groups") then
                                                [ -GroupID ||
                                                    s(GroupName) in Groups,
                                                    GroupID = userStore:getGroupId(ODBCConnection, GroupName)
                                                ]
                                            else
                                                []
                                            end if,
                                        UserAndGroupList = list::append(UserList, GroupList)
                                    ],
                                ExistingUserID = if User = userStore::systemUser then userStore::user_administrator else User end if,
                                foreach tuple(CRUD, EntityList, Title, DataFilter, DataPermissionID, UserAndGroupList, IsExists) in PermissionList do
                                    if IsExists = true then
                                        if Override = true then
                                            updateDataPermissionDef(ODBCConnection, DataPermissionID, EntityList, some(Title), some(CRUD),
                                                some(DataFilter), User),
                                            L = getEntityListForTheGroup(OdbcConnection, DataPermissionID),
                                            foreach tuple(IdToDelete, _, _, _, _, _) in L do
                                                deleteDataPermissionById(ODBCConnection, IdToDelete)
                                            end foreach,
                                            if UserAndGroupList <> [] then
                                                setUsersForDataPermission(ODBCConnection, DataPermissionID, UserAndGroupList, [], ExistingUserID)
                                            end if,
                                            Error = false,
                                            Msg = string::format("Data Permissions '%s' for data source '%s' updated", Title, Name)
                                        else
                                            Error = false,
                                            Msg = string::format("Data Permissions '%s' for data source '%s' already exists", Title, Name)
                                        end if
                                    else
                                        DataPermissionIDNew =
                                            insertDataPermissionDefList(OdbcConnection, DataSourceID, EntityList, Title, convert(unsigned, CRUD),
                                                some(DataFilter), User),
                                        if UserAndGroupList <> [] then
                                            setUsersForDataPermission(ODBCConnection, DataPermissionIDNew, UserAndGroupList, [], ExistingUserID)
                                        end if,
                                        Error = false,
                                        Msg = string::format("Data Permissions '%s' for data source '%s' created", Title, Name)
                                    end if,
                                    Messages:insert(tuple(Error, Msg))
                                end foreach
                            end if
                        end if
                    end if
                end foreach
            else
                exception::raise_DefiniteUser("Invalid format for Data Permissions Import")
            end if
        catch TraceId do
            exception::continue_unknown(TraceId)
        finally
            clearAllCache()
        end try.

%=====================================================================================================
% Check if data permissions already exist
%=====================================================================================================
constants
    sql_getPermissionGroupID = "SELECT id FROM wwDataPermissionsDef WHERE dataSourceId = ? and title = ?".
    sql_getPermissionGroupIDEx = "SELECT id FROM wwDataPermissionsDef WHERE dataSourceId = ? and title = ? and groupid <> ?".

class predicates
    isExists : (odbcConnection ODBCConnection, integer DataSourceID, string Title) -> integer DataPermissionGroupID determ.
clauses
    isExists(ODBCConnection, DataSourceID, Title) = DataPermissionGroupID :-
        Stmt = OdbcConnection:execDirect(sql_getPermissionGroupID, [integer(DataSourceId), string(Title)]),
        try
            Stmt:fetch(),
            DataPermissionGroupID = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try.

class predicates
    isExistsEx : (odbcConnection ODBCConnection, integer DataSourceID, string Title, integer ID) determ.
clauses
    isExistsEx(ODBCConnection, DataSourceID, Title, ID) :-
        Stmt = OdbcConnection:execDirect(sql_getPermissionGroupIDEx, [integer(DataSourceId), string(Title), integer(ID)]),
        try
            Stmt:fetch()
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Delete user/groups in Data Permissions
%=====================================================================================================
class predicates
    deleteDataPermissionById : (odbcConnection, integer DataPermissionID).
clauses
    deleteDataPermissionById(ODBCConnection, DataPermissionID) :-
        SQLDelete = if getServerType(ODBCConnection) = ms_sql then sql_deleteDataPermissionIDMSSQL else sql_deleteDataPermissionIDOracle end if,
        try
            OdbcConnection:execCommand(SQLDelete, [integer(DataPermissionID)]),
            tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDataPermissions)
        finally
            succeed
        end try.

%=====================================================================================================
% Helpers: rename DataSource IDs to names and back
%=====================================================================================================
class predicates
    renameDataSourceIDs : (odbcConnection ODBConnection, jsonValue* DataFilter).
clauses
    renameDataSourceIDs(ODBCConnection, DataFilter) :-
        foreach o(FilterObj) in DataFilter do
            renameDataSourceIDsHelper(ODBCConnection, FilterObj)
        end foreach.

class predicates
    renameDataSourceIDsHelper : (odbcConnection ODBConnection, jsonObject FilterObject).
clauses
    renameDataSourceIDsHelper(ODBCConnection, FilterObject) :-
        foreach Key in FilterObject:map:keyList do
            if Key = "dataSourceID" and DSID = FilterObject:tryGet_integer(Key) then
                if DSName = dataSources::tryGetNameByID(ODBCConnection, DSID) then
                    FilterObject:set(Key, s(DSName))
                end if
            elseif o(O) = FilterObject:get(Key) then
                renameDataSourceIDsHelper(ODBCConnection, O)
            elseif a(Array) = FilterObject:get(Key) then
                foreach o(O1) in Array do
                    renameDataSourceIDsHelper(ODBCConnection, O1)
                end foreach
            end if
        end foreach.

class predicates
    renameDataSourceNames : (odbcConnection ODBConnection, jsonValue* DataFilter).
clauses
    renameDataSourceNames(ODBCConnection, DataFilter) :-
        foreach o(FilterObj) in DataFilter do
            renameDataSourceNamesHelper(ODBCConnection, FilterObj)
        end foreach.

class predicates
    renameDataSourceNamesHelper : (odbcConnection ODBConnection, jsonObject FilterObject).
clauses
    renameDataSourceNamesHelper(ODBCConnection, FilterObject) :-
        foreach Key in FilterObject:map:keyList do
            if Key = "dataSourceID" and DSName = FilterObject:tryGet_string(Key) then
                if DSID = dataSources::tryGetIDByName(ODBCConnection, DSName) then
                    FilterObject:set(Key, r(DSID))
                end if
            elseif o(O) = FilterObject:get(Key) then
                renameDataSourceNamesHelper(ODBCConnection, O)
            elseif a(Array) = FilterObject:get(Key) then
                foreach o(O1) in Array do
                    renameDataSourceNamesHelper(ODBCConnection, O1)
                end foreach
            end if
        end foreach.

end implement dataPermissions
