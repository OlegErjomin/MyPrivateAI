% Copyright (c) PDC A/S

namespace wwPlatform

class sessionStore
    open core

constants
    authType_local = 0.
    authType_saml = 1.
    authType_oidc = 2.

domains
    % Classification of a refresh secret presented by a client. See classifyRefreshToken.
    refreshTokenStatus =
        current(integer UserID, integer SessionID); % the session's live secret; the caller should rotate it
        withinGrace(integer UserID, integer SessionID); % the immediately preceding secret, still inside the grace window
        replayed; % a preceding secret presented after the window; the session has been revoked
        unknown. % matches no usable session

predicates
    initialize : (odbcConnection, unsigned AccessTokenExpireTimeInSeconds, unsigned RefreshTokenExpireTimeInSeconds, unsigned IdleTimeout, userStore,
        string BaseUrl).
    createLocalSession : (odbcConnection, integer UserID, boolean RememberMe) -> tuple{string Token, unsigned ExpiresInSec}.
    createSamlSession : (odbcConnection, integer UserID, string EntityID, string SessionId, string NameIdFormat, string NameId)
        -> tuple{string Token, unsigned ExpiresInSec}.
    createOidSession : (odbcConnection, integer UserID, string Issuer, string IdToken, optional{string} OidRefreshToken)
        -> tuple{string Token, unsigned ExpiresInSec}.
    deleteSessionByUserID : (odbcConnection, integer UserID).
    deleteSessionByRefreshToken : (odbcConnection, string Token).

predicates
    createAccessToken : (odbcConnection, integer UserID, string SessionRefreshToken) -> tuple{string AccessToken, unsigned ExpiresIn}.
    createAccessTokenForSession : (integer UserID, integer SessionID) -> tuple{string AccessToken, unsigned ExpiresIn}.
    % @short Mint an access token for an already-resolved session.
    % @detail Preferred over createAccessToken where the session identity is already known, because it
    % cannot fall back to the "no session" sid. Required on the grace-window path, where the presented
    % secret is no longer the session's current one and so cannot be looked up by it.
    % @end
    classifyRefreshToken : (odbcConnection, string RefreshToken) -> refreshTokenStatus.
    % @short Classify a presented refresh secret, and apply the theft response if it has been replayed.
    % @detail Implements "Race condition handling" and "Reuse detection policy" from the session
    % specification. NOTE: when the result is replayed, this call has ALREADY deleted the session - the
    % revocation is deliberately a side effect of detection so that a caller cannot fail to apply it.
    % @end
    tryValidateAccessToken : (odbcConnection, string AccessToken) -> tuple{integer UserID, unsigned ExpiresIn, boolean NotExpired} determ.
    tryValidateRefreshToken : (odbcConnection, string RefreshToken) determ.
    tryGetUserIdForRefreshToken : (odbcConnection, string RefreshToken) -> integer UserID determ.
    tryGetAnonymousUserToken : () -> string AccessToken determ.
    updateLastUsage : (odbcConnection, string RefreshToken).
    rotateRefreshToken : (odbcConnection, string RefreshToken) -> tuple{string Token, unsigned ExpiresInSec}.

predicates
    tryGetSamlSessionParams : (odbcConnection, string RefreshToken) -> tuple{string SessionId, string NameIdFormat, string NameId} determ.
    tryGetOidSessionParams : (odbcConnection, string RefreshToken) -> tuple{string Provider, string IdToken, optional{string} OidRefreshToken} determ.

% Listener support for module
domains
    listener = predicate{integer UserID}.

predicates
    addUserAccessListener : (listener).

end class sessionStore
