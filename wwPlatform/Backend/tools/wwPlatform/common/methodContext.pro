% Copyright PDC

namespace wwPlatform

implement methodContext
    open httpServerApi

facts
    odbcConnectionFact : odbcConnection := erroneous.
    rpcContext : rpcContext.

delegate
    interface rpcContext to rpcContext

clauses
    new(RpcContext) :-
        rpcContext := RpcContext.

clauses
    odbcConnection() = odbcConnectionFact :-
        if isErroneous(odbcConnectionFact) then
            OdbcConnection = odbcConnection::new(),
            if not(_ = OdbcConnection:driverConnect(nullHandle, dbmanagement::getConnectionString(), odbc_native::sql_driver_noprompt)) then
                serviceException::infrastructureError("Could not connect to Database")
            end if,
            odbcConnectionFact := ODBCConnection,
            This:cleanUpEvent:addListener({  :- OdbcConnection:disconnect() })
        end if.

clauses
    userId() = UserId :-
        UserId = toTerm(integer, This:headers:get(requestQueue::header_authorized_userid)),
        if UserID <= 0 then
            serviceException::infrastructureError("UserID must be>0")
        end if.

clauses
    userToken() = This:headers:get(requestQueue::header_authorized_usertoken).

clauses
    getServerURL(Path, Server) = URL :-
        FullHost = This:host,
        if Pos = string::search(FullHost, ":") then
            string::front(FullHost, Pos, Host, _)
        else
            Host = FullHost
        end if,
        if Pos1 = string::search(Server, ":") then
            string::front(Server, Pos1, Protocol, _)
        else
            Protocol = "http"
        end if,
        URL = string::concat(Protocol, "://", Host, Path).

end implement methodContext
