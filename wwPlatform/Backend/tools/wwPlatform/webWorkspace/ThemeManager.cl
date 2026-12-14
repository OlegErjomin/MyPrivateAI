% Copyright PDC

namespace wwPlatform

class themeManager
    open core

predicates
    init : (odbcConnection ODBCConnection).

predicates
    get : (odbcConnection, integer ID) -> string Data.
    tryGetNameByID : (odbcConnection, integer ID) -> string Name determ.
    tryGetIDByName : (odbcConnection, string Name) -> integer ID determ.
    getList : (odbcConnection) -> tuple{integer ID, string Name, string Data, localTimeValue WhenUpdated}*.
    create : (odbcConnection, string Name, string Data, integer User) -> integer ID.
    update : (odbcConnection, integer ID, string Data, integer User).
    rename : (odbcConnection, integer ID, string NewName, integer User).
    delete : (odbcConnection, integer ID).
    export : (odbcConnection ODBCConnection, integer* Themes) -> tuple{string Name, string Data}*.
    import : (odbcConnection ODBCConnection, integer User, string* SList, boolean Override) -> setM{tuple{boolean IsError, string Message}} Result.

end class themeManager
