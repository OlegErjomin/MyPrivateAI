% Copyright PDC

namespace wwPlatform

class samlAuth
    open core

properties
    defaultDomain : string.
    defaultContainer : string.
    allowImportUsersFromAD : boolean.

domains
    nameIdTransform = function{string, string}.
    getUserIDbyProviderKey = function{odbcConnection, string, integer}.

predicates
    init : (odbcConnection ODBCConnection, nameIdTransform NameIDTransform, getUserIDbyProviderKey GetUserIDFunc).
    onSignOn : signOnHandler::signOnCallback.
    onLogout : logoutHandler::logoutCallback.
    assertLogoutRequest : (string RequetsID, string Token).

predicates
    tryGetSessionObject : (string Token) -> tuple{string SessionID, tuple{string NameIDFormat, string NameID}} determ.

end class samlAuth
