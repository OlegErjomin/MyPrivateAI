% Copyright PDC

namespace wwPlatform

class wSManager
    open core, json

predicates
    init : (odbcConnection, userstore).
    getData : (odbcConnection, integer UserID, integer WSId, boolean AddToRecent)
        -> tuple{string Data, integer Owner, dirPermissions::permissions, string Name, integer Dir, string* DirPath, integer* DirIDPath,
                gmtTimeValue DateUpdated, string GUID}.
    getDir : (odbcConnection, integer WSId) -> integer DirID.
    getDirContent : (odbcConnection, integer DirID, integer UserID)
        -> tuple{integer WSId, string WSName, integer Owner, gmtTimeValue DateCreated, gmtTimeValue DateUpdated, value UserID, string GUID}*.
    create : (odbcConnection, string WSName, integer DirID, integer UserID, string Data, integer Owner, boolean Overwrite, string GUID,
        boolean WithTabLock = false) -> integer WSID.
    update : (odbcConnection, integer WSID, integer UserID, string Data).
    rename : (odbcConnection, integer WSID, integer UserID, string WSName).
    delete : (odbcConnection, integer WSID, integer UserID).
    move : (odbcConnection, integer WSID, integer NewDirID, integer UserID, boolean Overwrite).
    getName : (odbcConnection, integer WSID) -> string Name.
    tryGetNameByID : (odbcConnection, integer WSID) -> string Name determ.
    tryGetWSID : (odbcConnection, string Name, integer Dir) -> integer WSID determ.
    getDirAndWSID_nd : (odbcConnection, string Name) -> tuple{integer Dir, integer WSID} nondeterm.
    getInfo : (odbcConnection, integer WSID)
        -> tuple{string Name, integer DirID, integer Owner, gmtTimeValue DateCreated, gmtTimeValue DateUpdated, value UpdatedBy, string GUID}.
    tryGetInfo : (odbcConnection, integer WSID)
        -> tuple{string Name, integer DirID, integer Owner, gmtTimeValue DateCreated, gmtTimeValue DateUpdated, value UpdatedBy, string GUID} determ.
    tryGetWSIDByName : (odbcConnection, string Name) -> integer WSID determ.
    tryGetWSIDByGuid : (odbcConnection, string Guid) -> integer WSID determ.
    onOpen : (odbcConnection, integer WSID, integer UserID).
    doesExist : (odbcConnection, integer WSID) determ.
    checkExist : (odbcConnection, integer WSID).
    %onUpdate : attrQueryService::appSpecificUpdate.
    convertWorkspaces : (odbcConnection, integer Src, integer Dest).
    getDefaultWorkspaces : (odbcConnection ODBCConnection, integer UserID) -> jsonValue Result.

domains
    dependencyTree =
        tree(tuple{string Name, string* DirPath}, dependencyTree*);
        nil.

predicates
    getDependenciesDown : (odbcConnection, integer WSID, integer UserID) -> dependencyTree* WSList.
    getDependenciesUp : (odbcConnection, integer WSID, integer UserID) -> string* WSList.
    getWSDependencies : (odbcConnection, integer UserID) -> objXRefMap::dependencyMap Dependencies.

predicates
    getDirRoot : (odbcConnection) -> integer WSRootDir.

predicates
    export : (odbcConnection, integer User, integer HomeDir, integer* DirIDList, integer* Workspaces,
        setM{tuple{integer WSID, string Name, string* DirPath, string Data, string GUID}} Accum).
    import : (odbcConnection, string* Workspaces, integer UserID, integer ImportDir, boolean DropPath, boolean Override, boolean UseImportWSGUID)
        -> setM{tuple{boolean IsError, string Message}} Result.

domains
    openListener = predicate{odbcConnection, integer UserID, integer WSID, boolean AddToRecent}.
    deleteListener = predicate{odbcConnection, integer WSID}.

predicates
    addOpenListener : (openListener).
    addDeleteListener : (deleteListener).

end class wSManager
