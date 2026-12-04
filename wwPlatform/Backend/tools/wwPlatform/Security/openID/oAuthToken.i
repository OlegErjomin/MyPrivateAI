namespace wwPlatform

interface oAuthToken
    open core

% fields from openid service
properties
    expires_in : integer. % seconds
    access_token : string.
    resource : optional{string}.
    refresh_token : optional{string}.
    id_token : optional{string}.
    error : optional{string}.
    error_description : optional{string}.

properties
    refreshTokenExpiresAt : core::localTimeValue (o).

properties
    tokenExpiresAt : core::localTimeValue (o).

predicates
    validateToken : (boolean RequireRefresh).

predicates
    decodeIdToken : () -> idTokenPayload.

predicates
    decodeAccessToken : () -> accessTokenPayload.

end interface oAuthToken
