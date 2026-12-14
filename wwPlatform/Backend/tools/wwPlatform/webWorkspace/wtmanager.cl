% Copyright PDC

namespace wwPlatform

class wtmanager
    open core

predicates
    init : (odbcConnection ODBCConnection, userStore).
    getData : (odbcConnection, integer WTId, integer User) -> string Data.
    getDirContent : (odbcConnection, integer DirID, integer User) -> tuple{integer WTID, string Name}*.
    import : (odbcConnection, string* Templates, integer UserID, integer ImportDir, boolean DropPath, boolean Override)
        -> setM{tuple{boolean IsError, string Message}} Result.
    export : (odbcConnection, integer User, integer HomeDir, integer* DirIDList, integer* WidgetTemplates,
        setM{tuple{integer WTID, string Name, string* DirPath, string Data, string GUID}} Accum).
    create : (odbcConnection, string Name, integer DirID, string Data, integer User, boolean Overwrite) -> integer WTID.
    update : (odbcConnection, integer WTID, integer User, string Data).
    rename : (odbcConnection, integer WTID, integer User, string Name).
    delete : (odbcConnection, integer WTID, integer User).
    move : (odbcConnection, integer WTID, integer User, integer NewDirID, boolean Overwrite).
    getName : (odbcConnection, integer WTID) -> string Name.
    getAllVisible : (odbcConnection, integer User) -> tuple{integer WTID, string Name, integer DirID, string* DirPath}*.
    getDirRoot : (odbcConnection) -> integer WTRootDir.
    getDirPath : (odbcConnection, integer WTID) -> string* DirPath.

end class wtmanager
