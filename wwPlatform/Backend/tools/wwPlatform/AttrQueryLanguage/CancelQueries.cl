% Copyright PDC

namespace wwPlatform

class cancelQueries
    open core

predicates
    cancelQuery : (integer UserId).
    registerQuery : (integer UserId, tuple{time QueryTime, odbcStatement Stmt}).
    unregisterQuery : (integer UserId, tuple{time QueryTime, odbcStatement Stmt}).
    checkCancelQuery : (integer UserId, time QueryTime).

end class cancelQueries
