% Copyright PDC

namespace wwPlatform

class menu
    open json

predicates
    init : (odbcConnection ODBCConnection, userstore UserStore).
    getCustomMenu : (odbcConnection ODBCConnection, integer UserID) -> jsonValue Result.

end class menu
