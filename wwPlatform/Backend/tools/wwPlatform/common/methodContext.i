% Copyright PDC

namespace wwPlatform

interface methodContext supports rpcContext
    open json

properties
    odbcConnection : odbcConnection (o).
    userID : integer (o).
    userToken : string (o).

predicates
    getServerURL : (string Path, string URLServer) -> string URL.

domains
    wwMethod = (methodContext Context, jsonObject ArgumentMap) -> jsonValue Result.

end interface methodContext
