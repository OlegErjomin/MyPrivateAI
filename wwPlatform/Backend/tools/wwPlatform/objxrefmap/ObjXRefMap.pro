% Copyright PDC

namespace wwPlatform

implement objXRefMap
    open core

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirPermissions, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkspaces, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirTree, clearCache),
        dirManager::addDeleteListener(onDeleteDir),
        wsManager::addDeleteListener(onDeleteWS),
        UserStore:addUserDeleteListener(onUserDelete).

%=====================================================================================================
% Cache support
%=====================================================================================================
class facts
    objectUserMapCache :
        mapM{integer UserID,
            mapM{tuple{string ObjectType, integer ObjectID}, tuple{string ObjectName, tuple{string ObjType, string ObjName}*}} ObjectMap} :=
        mapM_redBlack_cas::new().
    isReady : boolean := false.
    inProgress : boolean := false.
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        cs:enter(),
        objectUserMapCache:clear(),
        isReady := false,
        cs:leave().

class predicates
    onDeleteDir : dirManager::listner.
clauses
    onDeleteDir(_, _) :-
        cs:enter(),
        objectUserMapCache:clear(),
        cs:leave().

class predicates
    onDeleteWS : (odbcConnection, integer WSID).
clauses
    onDeleteWS(_, _) :-
        cs:enter(),
        objectUserMapCache:clear(),
        cs:leave().

class predicates
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    onUserDelete(_, UserID, _) :-
        cs:enter(),
        if _ = objectUserMapCache:tryGet(UserID) then
            objectUserMapCache:removeKey(UserID)
        end if,
        cs:leave().

class predicates
    addToCache : (integer UserID, dependencyMap DependenciesMap).
clauses
    addToCache(UserID, DependenciesMap) :-
        ObjectMap =
            mapM_redBlack_cas{tuple{string ObjectType, integer ObjectID}, tuple{string ObjectName, tuple{string ObjType, string ObjName}*}}::new(),
        foreach tuple(ObjType, Dependencies) in DependenciesMap do
            foreach tuple(tuple(ObjName, ObjID), DepList) in Dependencies do
                ObjectMap:set(tuple(ObjType, ObjID), tuple(ObjName, DepList))
            end foreach
        end foreach,
        objectUserMapCache:set(UserID, ObjectMap).

class predicates
    getFromCache : (integer UserID, string ObjType, integer* ObjIDList) -> dependencyMap DependencyMap.
clauses
    getFromCache(UserID, ObjType, ObjIDList) = DependencyMap :-
        Result = varM{tuple{tuple{string Name, integer ID}, tuple{string ObjType, string ObjName}*}*}::new([]),
        if ObjectMap = objectUserMapCache:tryGet(UserID) then
            ObjectIDList = if ObjIDList <> [] then ObjIDList else [ OID || tuple(_, OID) = ObjectMap:getKey_nd() ] end if,
            foreach ObjId in ObjectIDList do
                if tuple(ObjName, Dependencies) = ObjectMap:tryGet(tuple(ObjType, ObjId)) then
                    Result:value := list::append([tuple(tuple(ObjName, ObjId), Dependencies)], Result:value)
                end if
            end foreach
        end if,
        DependencyMap = [tuple(ObjType, Result:value)].

%=====================================================================================================
% Get object dependency map
%=====================================================================================================
clauses
    getObjectMap(UserID, _, _) = [] :-
        isReady = false,
        if inProgress = false then
            collectDependencies(UserID)
        end if,
        !.

    getObjectMap(UserID, "workspaces", ObjIDList) = WSMap :-
        !,
        WSMap = getFromCache(UserID, "workspaces", ObjIDList).

    getObjectMap(_, _, _) = _ :-
        serviceException::userError("Unknown object type").

%=====================================================================================================
% Collect object dependency map in separate thread
%=====================================================================================================
class predicates
    collectDependencies : (integer UserID).
clauses
    collectDependencies(UserID) :-
        _ = thread::start({  :- collectObjRefMap(UserID) }).

class predicates
    collectObjRefMap : (integer UserID).
clauses
    collectObjRefMap(UserID) :-
        cs:enter(),
        inProgress := true,
        cs:leave(),
        ODBCConnection = dbManagement::getODBCConnection(),
        Result = wsManager::getWSDependencies(ODBCConnection, UserID),
        addToCache(UserID, Result),
        cs:enter(),
        isReady := true,
        inProgress := false,
        cs:leave().

end implement objXRefMap
