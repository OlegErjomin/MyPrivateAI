% Copyright PDC

namespace wwPlatform

implement stateStorageWebService
    open
        core %, json, methodContext, dbUtils

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(_Service).
/*
        Service:setProc_name("statestorage_GetData", statestorage_GetData),
        Service:setProc_name("statestorage_Create", statestorage_Create).
        Service:setProc_name("statestorage_Delete", statestorage_Delete).
*/
%=====================================================================================================
%METHOD: statestorage_GetData(id:integer) : data:string
%=====================================================================================================
/*
class predicates
    statestorage_GetData : wwMethod.
clauses
    statestorage_GetData(Context, ArgMap) = s(Data) :-
        ODBCConnection = Context:odbcConnection,
        ID = ArgMap:get_integer("id"),
        Data = statestorage::getData(ODBCConnection, ID, Context:userID).
*/
%=====================================================================================================
%METHOD: statestorage_Create(data:string) : id:integer
%=====================================================================================================
/*
class predicates
    statestorage_Create : wwMethod.
clauses
    statestorage_Create(Context, ArgMap) = r(ID) :-
        ODBCConnection = Context:odbcConnection,
        Data = ArgMap:get_string("data"),
        ID = transactionFunc(ODBCConnection, {  = statestorage::create(ODBCConnection, Data, Context:userID) }).
*/
%=====================================================================================================
%METHOD: statestorage_Delete(id:integer)
%=====================================================================================================
/*
class predicates
    statestorage_Delete : wwMethod.
clauses
    statestorage_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        ID = ArgMap:get_integer("id"),
        statestorage::delete(ODBCConnection, ID).
*/

end implement stateStorageWebService
