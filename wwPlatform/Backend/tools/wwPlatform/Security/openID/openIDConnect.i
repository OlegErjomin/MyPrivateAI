% Copyright (c) PDC A/S

namespace wwPlatform

interface openIDConnect
    open core

domains
    oAuthMethod = authorizationCode; refreshToken; revokeToken; endSession.

domains
    authSendFrom = backend; frontend.

properties
    authSendFrom : authSendFrom.

predicates
    setResponseHandler : (openIDResponseHandler::oAuthResponseCallback Handler).

predicates
    sendLogoutRequest : (httpRequest Request, string Provider, string RefreshToken, string IdToken, optional{string} OidRefreshToken).
    start : (httpServerApi\session Session).
    shutdown : ().
    getDefaultProvider : () -> string ProviderName.
    getOpenIDProvider : (string ProviderName) -> openIDProvider determ.
    addProvider : (string ProviderName, string Icon, string Description, openIDProvider Provider).
    %tryGetQueryString : (string Nonce) -> webQueryString determ.

end interface openIDConnect
