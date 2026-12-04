% Copyright PDC

namespace wwPlatform

class wsRecent

domains
    recentTuple = recent(integer WSID, string Name, integer DirID, string* DirPath).

predicates
    init : (odbcConnection, userStore).
    get : (odbcConnection, integer UserID) -> recentTUple*.

end class wsRecent