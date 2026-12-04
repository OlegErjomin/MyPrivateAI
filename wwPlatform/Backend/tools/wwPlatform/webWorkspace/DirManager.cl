% Copyright PDC

namespace wwPlatform

class dirManager
    open core, json

constants
    dir_rootid = 0.

constants
    dir_rootwsid = 1.
    dir_rootwtid = 2.
    dir_rootusersid = 4.
    dir_rootresid = 5.

domains
    subdir = subdir(integer ChildDir, string Name, subdir* SubDirList).

predicates
    init : (odbcConnection, userstore).
    create : (odbcConnection, integer Owner, integer Parent, string Name, integer User) -> integer Dir.
    createPath : (odbcConnection ODBCConnection, integer User, integer Parent, string* Path) -> integer Dir.
    createPathEx : (odbcConnection ODBCConnection, integer User, integer Parent, string* Path) -> integer Dir.
    rename : (odbcConnection, integer User, integer Dir, string Name).
    delete : (odbcConnection, integer User, integer Dir, boolean DeleteNonEmpty).
    move : (odbcConnection, integer User, integer Dir, integer NewParent).

predicates
    getName : (odbcConnection, integer Dir) -> string Name.
    getSubDir : (odbcConnection, integer Parent, string Name) -> integer SubDir.
    getParent : (odbcConnection ODBCConnection, integer Dir) -> integer Parent.
    getDirByPath : (odbcConnection, integer FromDir, string* Path) -> integer SubDir.
    tryGetDirByPath : (odbcConnection, integer FromDir, string* PathList) -> integer SubDir determ.
    tryGetDirByPathForImport : (odbcConnection, integer FromDir, string* PathList) -> integer SubDir determ.

predicates
    getVisibleSubDirTree : (odbcConnection, integer Dir, integer User) -> subdir*.
    getVisibleSubDir_nd : (odbcConnection, integer Dir, integer User) -> integer Dir nondeterm.

predicates
    getPath : (odbcconnection, integer Dir) -> string* Path.
    getPathEx : (odbcconnection, integer Dir) -> tuple{string* Path, integer* DirID}.
    getPathAsString : (odbcconnection, integer Dir) -> string Path.
    getPathDownFrom : (odbcconnection, integer FromDir, integer SubDir) -> string* Path.
    getPathFromTo : (odbcconnection, integer FromDir, integer ToDir) -> string* RelativePath.
    tryGetAbsolutePathFromRelativePath : (odbcconnection, integer BaseDir, string* RelativePathToDest) -> string* PathToDest determ.

predicates
    doesExist : (odbcConnection, integer Dir) determ.
    checkExist : (odbcConnection, integer Dir).
    clearDirCache : (odbcConnection).

predicates
    export : (odbcConnection, integer* Dirs) -> jsonValue* Result.
    import : (odbcConnection ODBCConnection, jsonValue* Array, integer User, boolean Override) -> setM{tuple{boolean IsError, string Message}} Result.

domains
    listner = predicate{odbcConnection, integer Dir}.

domains
    deleteContentListener = predicate{odbcConnection, integer* DirList, integer User}.

predicates
    addBeforeDeleteListener : (listner).
    addDeleteListener : (listner).
    addBeforeMoveListener : (listner).
    addMoveListener : (listner).
    addBeforeRenameListener : (listner).
    addDeleteContentListener : (deleteContentListener).

end class dirManager
