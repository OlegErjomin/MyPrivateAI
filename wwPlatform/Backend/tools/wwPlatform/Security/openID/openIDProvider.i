% Copyright (c) PDC A/S

namespace wwPlatform

interface openIDProvider
    open core

properties
    autorizationEndpoint : string.
    tokenEndpoint : string.
    revokeEndpoint : string.
    endSessionEndPoint : string.
    client_secret : string.

properties
    % FED-01. How this provider's id_token signature is verified. openIDConnect::getVerificationKey
    % tries these in order and refuses if none is configured - it never falls back to trusting the
    % token.
    %
    %   jwks_uri            the provider's published key set. Preferred: it survives key rotation, which
    %                       matters because the estate includes public IdPs - Google rotates roughly
    %                       fortnightly, and ADFS/Entra/NetIQ all roll over too.
    %   signing_public_key  a static PEM public key, for an IdP that publishes no key set at all.
    %                       Any format nCryptStorageProvider::importKey_rsa_string accepts. Rotation is
    %                       manual, so prefer jwks_uri wherever the provider offers one.
    %   issuer              with neither of the above, the jwks_uri is found by OIDC discovery at
    %                       <issuer>/.well-known/openid-configuration. Every compliant provider serves
    %                       this, so configuring issuer alone is usually enough.
    %
    % issuer is also checked against the id_token's iss claim whenever it is set, independently of its
    % role in discovery.
    jwks_uri : string.
    issuer : string.
    signing_public_key : string.

properties
    % required. See OpenID connect specification https://openid.net/specs/openid-connect-core-1_0.html
    scope : string.
    response_type : string.
    client_id : string.
    redirect_uri : string.
    % recommended
    state : optional{jsonObject}.
    % optional
    response_mode : optional{string}.
    nonce : optional{string}.
    display : optional{string}.
    prompt : optional{string}.
    max_age : optional{integer}.
    ui_locales : optional{string}.
    id_token_hint : optional{string}.
    login_hint : optional{string}.
    acr_values : optional{string}.

predicates
    toJson : () -> jsonObject.

end interface openIDProvider
