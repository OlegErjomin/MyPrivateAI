% Copyright PDC

namespace wwPlatform

implement stateStorage
    open
        core,
        pfc\log %, dbutils,

clauses
    init() :-
        log::write(log::debug, "Init stateStorage"),
        dataSources::addAQLValidationResponder(onAQLValidate),
        jsonWithAQL::addDataMigrateListner(onJSONMigration),
        dataSources::addAQLRenameListener(onAQLRename).

%=====================================================================================================
% create a new workspace state
%=====================================================================================================
/*
constants
    sql_Create : string = "INSERT INTO wwStateStorage (data) VALUES (?)".
    sql_CreateSystemVersioned : string = "INSERT INTO wwStateStorage (data, SysUser) VALUES (?,?)".

clauses
    create(ODBCConnection, Data, UserID) = ID :-
        if dataSources::isSysUserExists(ODBCConnection, "wwStateStorage") then
            ODBCConnection:execCommand(sql_CreateSystemVersioned, [string(Data), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_Create, [string(Data)])
        end if,
        Id = getIdentityValue(ODBCConnection, "wwStateStorage").
*/
%=====================================================================================================
% delete workspace state
%=====================================================================================================
/*
constants
    sql_Delete : string = "DELETE FROM wwStateStorage WHERE id=?".

clauses
    delete(ODBCConnection, ID) :-
        ODBCConnection:execCommand(sql_Delete, [integer(ID)]).
*/
%=====================================================================================================
% Return the data for a workspace state
%=====================================================================================================
/*
constants
    sql_Get : string = "SELECT data FROM wwStateStorage WHERE id=?".
    sql_UpdateWhenAccessed : string = "UPDATE wwStateStorage SET dateReferred=? WHERE id=?".
    sql_UpdateWhenAccessedSystemVersioned : string = "UPDATE wwStateStorage SET dateReferred=?, SysUser=? WHERE id=?".

clauses
    getData(ODBCConnection, Id, UserID) = Data :-
        Stmt = ODBCConnection:execDirect(sql_Get, [integer(Id)]),
        try
            if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            if not(Stmt:fetch()) then
                serviceException::userErrorf("State ID=% does not exist", Id)
            end if,
            Data = Stmt:getColumnValue_string(1)
        finally
            Stmt:free()
        end try,
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        if dataSources::isSysUserExists(ODBCConnection, "wwStateStorage") then
            ODBCConnection:execCommand(sql_UpdateWhenAccessedSystemVersioned, [gmtTimeValue(Now), integer(UserID), integer(ID)])
        else
            ODBCConnection:execCommand(sql_UpdateWhenAccessed, [gmtTimeValue(Now), integer(ID)])
        end if.
*/
%=====================================================================================================
% Get all statestorages into a list
%=====================================================================================================
constants
    sql_GetAll : string = "SELECT id, data FROM wwStateStorage".

class predicates
    getAll : (odbcConnection) -> tuple{integer Id, string Date}*.
clauses
    getAll(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_GetAll),
        try
            if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 102400)
            end if,
            List =
                [ tuple(Id, Data) ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1),
                    Data = Stmt:getColumnValue_string(2)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Validate all AQL references
%=====================================================================================================
class predicates
    onAQLValidate : dataSources::validationResponder.
clauses
    onAQLValidate(ODBCConnection) = ValidateResult :-
        log::write(log::debug, "Validate State Storage"),
        S = outputStream_string::new(),
        List = getAll(ODBCConnection),
        foreach tuple(ID, Data) in List do
            ErrorReports = setM_redBlack::new(),
            ErrorCallBack = { (tuple(Error, ErrorContent)) :- ErrorReports:insert(tuple(ID, tuple(Error, ErrorContent))) },
            JSON = json::fromstring(Data),
            jsonWithAQL::validate(ODBCConnection, JSON, ErrorCallBack, "statestorage", toString(ID)),
            foreach tuple(SSID, tuple(ErrorType, ErrorContent)) in ErrorReports do
                if ErrorType = jsonWithAQL::error_InvalidAttrRef then
                    S:writef("\nINVALID Attribute reference '%' in State Storage '%'", ErrorContent, SSID)
                elseif ErrorType = jsonWithAQL::error_UnknownDataSource then
                    S:writef("\nUnknown DataSource '%' in State Storage '%'", ErrorContent, SSID)
                end if
            end foreach
        end foreach,
        ValidateResult = S:getString().

%=====================================================================================================
% Rename Entity references
%=====================================================================================================
constants
    sql_Update : string = "UPDATE wwStateStorage SET data=? WHERE id=?".
    sql_UpdateSystemVersioned : string = "UPDATE wwStateStorage SET data=?, SysUser=? WHERE id=?".

class predicates
    onAQLRename : dataSources::entityRenameListener.
clauses
    onAQLRename(ODBCConnection, UserID, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList) :-
        List = getAll(ODBCConnection),
        foreach tuple(ID, Data) in List do
            JSON = json::fromstring(Data),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::rename(ODBCConnection, JSON, CallBack, EntityModels, DataSourceId, OldEntityName, NewEntityName, AttributeRenameList,
                "statestorage"),
            if true = Updated:value then
                if dataSources::isSysUserExists(ODBCConnection, "wwStateStorage") then
                    ODBCConnection:execCommand(sql_UpdateSystemVersioned, [string(json::asString(JSON)), integer(UserID), integer(ID)])
                else
                    ODBCConnection:execCommand(sql_Update, [string(json::asString(JSON)), integer(ID)])
                end if
            end if
        end foreach.

%=====================================================================================================
% Migrate JSON Structures
%=====================================================================================================
class predicates
    onJSONMigration : jsonWithAQL::dataMigrateListner.
clauses
    onJSONMigration(ODBCConnection, UserID, NewVersionID) :-
        List = getAll(ODBCConnection),
        foreach tuple(ID, Data) in List do
            JSON = json::fromstring(Data),
            Updated = varM_boolean::new(false),
            CallBack = { () :- Updated:setTrue() },
            jsonWithAQL::dataMigrate(ODBCConnection, NewVersionID, JSON, CallBack, "statestorage", toString(ID)),
            if true = Updated:value then
                if dataSources::isSysUserExists(ODBCConnection, "wwStateStorage") then
                    ODBCConnection:execCommand(sql_UpdateSystemVersioned, [string(json::asString(JSON)), integer(UserID), integer(ID)])
                else
                    ODBCConnection:execCommand(sql_Update, [string(json::asString(JSON)), integer(ID)])
                end if
            end if
        end foreach.

end implement stateStorage
