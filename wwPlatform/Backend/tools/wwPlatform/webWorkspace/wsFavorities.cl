% Copyright PDC

namespace wwPlatform

class wsFavorities

domains
    fvTuple = favorite(integer WSID, string Name).

predicates
    init : (odbcConnection, userStore).
    add : (odbcConnection, integer UserID, integer WSID, string Name).
    delete : (odbcConnection, integer UserID, integer WSID).
    rename : (odbcConnection, integer UserID, integer WSID, string Name).
    get : (odbcConnection, integer UserID) -> fvTuple*.

end class wsFavorities
