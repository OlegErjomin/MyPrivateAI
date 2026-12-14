% Copyright PDC

namespace wwPlatform

class objXRefMap
    open core

predicates
    init : (odbcConnection ODBCConnection, userstore UserStore).

domains
    dependencyMap = tuple{string ObjType, tuple{tuple{string Name, integer ID}, tuple{string ObjType, string ObjName}*}*}*.

predicates
    getObjectMap : (integer UserID, string ObjType, integer* IDs) -> dependencyMap ObjMap.

end class objXRefMap
