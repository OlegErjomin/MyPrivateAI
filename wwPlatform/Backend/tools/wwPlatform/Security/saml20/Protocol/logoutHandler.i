% Copyright PDC

interface logoutHandler supports requestHandler, endPointHandler
    open core, wwPlatform, httpServerApi\

domains
    logoutCallback = (request Request, mapM{string, string*} Assertions).

properties
    onLogout : logoutCallback.

predicates
    sendLogoutRequest : (httpRequest Request, string* SessionIndex, string Subject) -> tuple{string RequestID, userStore::clientAction Action}.

end interface logoutHandler
