% Copyright (c) PDC A/S

namespace wwPlatform

class openIDConnect : openIDConnect
    open core

constants
    state_loginType_field = "loginType".
    state_origurl_field = "origurl".
    state_id_field = "id".

constructors
    new : (string ConfigPathName, string BaseUrl, string ClientPath).

predicates
    sendAuthorizeRequest : (httpRequest Request, string Provider, string RedirectUri = "").
    verifyCode : (string Id, string CodeVerifier) determ.

predicates
    validateIdToken : (string ProviderName, string IdToken) -> idTokenPayload Payload.
    % @short FED-01. Verify an OpenID id_token and return its payload.
    % @detail Verifies the RSA signature against the provider's published JWKS, then checks `iss`,
    % `aud` and `exp`. Raises rather than failing on any problem, so a caller cannot proceed with an
    % unverified token by mistake. This is the only safe way to read claims out of an id_token; the
    % payload must not be trusted from oAuthToken::decodeIdToken, which does not verify anything.
    % @end

end class openIDConnect
