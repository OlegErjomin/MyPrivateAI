% Copyright (c) PDC A/S

namespace wwPlatform

implement openIDConnect
    open core, json, pfc\log, http, appSettings, httpServerApi, bCrypt_api

facts
    authSendFrom : authSendFrom := backend.

facts
    %requestQueryStrings : mapM{string, webQueryString} := mapM_redBlack{string, webQueryString}::new(). %(string Nonce, webQueryString QueryString) nondeterm.
    openIDResponseHandler : openIDResponseHandler::oAuthResponseCallback.
    requestQueueOpenID : requestQueue := erroneous.
    urlGroupOpenID : urlGroup := erroneous.

class facts
    usePKCE : boolean := false.
    providers : mapM{string, tuple{string, string, openIDProvider}} := mapM_redBlack{string, tuple{string, string, openIdProvider}}::new().
    baseUrl : string := erroneous.
    clientPath : string := erroneous.

clauses
    new(ConfigPathName, BaseUrl, ClientPath) :-
        baseUrl := BaseUrl,
        clientPath := ClientPath,
        try
            ConfigText = file::readString(ConfigPathName),
            openIDResponseHandler := onOpenIDResponse,
            J = json::fromString(ConfigText),
            if o(ConfigObj) = J then
                if some(Options) = ConfigObj:get_object_optional("options") then
                    AuthFrom = Options:get_string_default("authSendFrom", "backend"),
                    if "backend" = AuthFrom then
                        authSendFrom := backend
                    else
                        authSendFrom := frontend
                    end if,
                    usePKCE := Options:get_boolean_default("usePKCE", false)
                end if,
                Providers = ConfigObj:get_array("providers"),
                foreach o(ProviderObj) in Providers do
                    Name = ProviderObj:get_string("name"),
                    Icon = ProviderObj:get_string_default("icon", ""),
                    Description = ProviderObj:get_string_default("description", ""),
                    ProviderConfigObj = ProviderObj:get_object("config"),
                    ProviderConfig = openIdProvider::new(ProviderConfigObj),
                    providers:set(Name, tuple(Icon, Description, ProviderConfig))
                end foreach,
                log::write(log::info, "Config parsed")
            else
                exception::raise_definiteUser("Malformed OpenID configuration")
            end if
        catch TraceId do
            if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                exception::raise_definiteUser(ErrorMessage)
            end if
        end try.

clauses
    setResponseHandler(Handler) :-
        openIDResponseHandler := Handler.

clauses
    addProvider(ProviderName, Icon, Description, ProviderConfig) :-
        providers:set(ProviderName, tuple(Icon, Description, ProviderConfig)).

clauses
    % Returns the first provider in a list. Used for backend initiated authentication
    getDefaultProvider() = ProviderName :-
        [ProviderName | _] = providers:keyList,
        !.
    getDefaultProvider() = "".

clauses
    getOpenIDProvider(ProviderName) = Provider :-
        tuple(_Icon, _Descr, Provider) = providers:tryGet(ProviderName).

clauses
    sendAuthorizeRequest(Request, ProviderName, RedirectUri) :-
        if tuple(_Icon, _Descr, Provider) = providers:tryGet(ProviderName) then
            Id = guid::fromNativeGuid(guid::create()),
            State = Provider:state:isSome() otherwise jsonObject::new(),
            OrigUri = if Referer = Request:headers:tryGet(http::header_referer) then Referer else Request:url_raw end if,
            %OrigUri = if [Path | _] = string::split_delimiter(Request:url_raw, "/oauth?provider") then Path else Request:url_raw end if,
            State:set_string(state_origurl_field, OrigUri),
            State:set_string(state_id_field, Id),
            ActualRedirectUri =
                if RedirectUri = "" then
                    makeNormalizedUrl(getBaseUrl(), Provider:redirect_uri)
                else
                    makeNormalizedUrl(getBaseUrl(), RedirectUri)
                end if,
            QueryParams0 =
                [
                    string::format("client_id=%", Provider:client_id),
                    string::format("response_type=%", Provider:response_type),
                    string::format("scope=%", Provider:scope),
                    string::format("redirect_uri=%", ActualRedirectUri),
                    string::format("state=%", openID::encodeState(State))
                ],
            if true = usePKCE then
                QueryParams1 = list::append(QueryParams0, [string::format("code_challenge=%", createCodeChallenge(Id)), "code_challenge_method=S256"])
            else
                QueryParams1 = QueryParams0
            end if,
            QueryParams2 =
                if some(AcrValues) = Provider:acr_values then [string::format("acr_values=%", AcrValues) | QueryParams1] else QueryParams1 end if,
            QueryParams = if some(Prompt) = Provider:prompt then [string::format("prompt=%", Prompt) | QueryParams2] else QueryParams2 end if,
            Location = string::format("%?%", Provider:autorizationEndpoint, string::concatWithDelimiter(QueryParams, "&")),
            Request:status := http::status_302_found,
            ResponseHeaders = Request:responseHeaders,
            ResponseHeaders:set(http::header_contentType, "text/plain"),
            % default
            ResponseHeaders:set(http::header_accessControlAllowOrigin, "*"),
            ResponseHeaders:set(http::header_accessControlAllowMethods, "GET, POST"),
            ResponseHeaders:set(http::header_accessControlAllowHeaders, "origin, content-type"),
            ResponseHeaders:set(http::header_location, Location)
        else
            exception::raise_definiteUser(string::format("OpenID provider % is not configured", ProviderName))
        end if.

class predicates
    getBaseUrl : () -> string.
clauses
    getBaseUrl() = BaseUrl :-
        BaseURL0 = getKeyValue("Authentication/REDIRECT_URI"),
        if BaseURL0 <> "" then
            BaseURL = if string::hasSuffix(BaseURL0, "/") then BaseUrl0 else string::concat(BaseURL0, "/") end if
        else
            BaseURL = baseUrl
        end if.

class predicates
    makeNormalizedUrl : (string BaseUrl, string LocalPath) -> string.
clauses
    makeNormalizedURL(BaseUrl, LocalDocument) = URL :-
        httputility::uri(LocalScheme, LocalServer, LocalPath, _) = httpUtility::uriParse(LocalDocument),
        if not(string::isWhitespace(LocalScheme)) and not(string::isWhitespace(LocalServer)) and not(string::isWhitespace(LocalPath)) then
            URL = LocalDocument
        else
            Path2 = if '/' <> string::tryFrontChar(LocalDocument) then string::concat("/", LocalDocument) else LocalDocument end if,
            httpUtility::uri(Scheme, Server, Path, _Query) = httpUtility::uriParse(BaseUrl),
            BasePath = cutTailSlash(Path),
            FullPath = string::replaceAll(string::concatList(["/", BasePath, Path2]), "//", "/"),
            URL = string::concatList([Scheme, Server, FullPath])
        end if.

class facts
    codeChallenges : (string Id, string Verifier, string Challenge).

constants
    verifierTokenLength : byteCount = 32.

class predicates
    createCodeChallenge : (string Id) -> string Challenge.
clauses
    createCodeChallenge(Id) = CodeChallenge :-
        VerifierBin = binary::createAtomic(verifierTokenLength),
        bCryptGenRandom(VerifierBin),
        CodeVerifier = cryptography::base64uri_encode(VerifierBin),
        VerifierHash = cryptHash::hash(binary::mkBinary(CodeVerifier), cryptHash::sha256),
        CodeChallenge = cryptography::base64uri_encode(VerifierHash),
        assert(codeChallenges(Id, CodeVerifier, CodeChallenge)).
        %% Store CodeVerifier in session for token exchange lat

/*
        VerifierHash = cryptHash::hash(VerifierBin, cryptHash::sha256),
        Challenge0 = cryptography::base64_encode(VerifierHash),
        Challenge = if string::hasSuffix(Challenge0, "=", Challenge1) then Challenge1 else Challenge0 end if,
        assert(codeChallenges(VerifierHash, Challenge)).
*/
    verifyCode(Id, CodeVerifier) :-
        codeChallenges(Id, CodeVerifier, CodeChallenge),
        VerifierHash = cryptHash::hash(binary::mkBinary(CodeVerifier), cryptHash::sha256),
        CodeChallenge = cryptography::base64uri_encode(VerifierHash),
        !.

clauses
    sendLogoutRequest(Request, ProviderName, RefreshToken, IdToken, OidRefreshToken) :-
        openId::onLogout(Request, RefreshToken),
        %requestQueryStrings:removeKey(SessionId),
        if some(RToken) = OidRefreshToken then
            Response1 = callOpenIdProvider(ProviderName, revokeToken, RToken, none),
            log::write(log::info, "Revoke refresh token response: ", Response1)
        end if,
        Response2 = callOpenIdProvider(ProviderName, endSession, IdToken, none),
        log::write(log::info, "End Session: ", Response2).
%        if not(string::isWhitespace(AccessToken)) then
%            Response2 = callOpenIdProvider(ProviderName, revokeToken, AccessToken),
%            log::write(log::info, "Revoke access token response: ", Response2)
%        end if.

class predicates
    cutTailSlash : (string) -> string.
    addTailSlash : (string) -> string.

clauses
    cutTailSlash(In) = if string::hasSuffix(In, "/", Front) then Front else In end if.
    addTailSlash(In) = if string::hasSuffix(In, "/", _Front) then In else string::concat(In, "/") end if.

/**********************************************************************************
    OpenID callback endpoints
**********************************************************************************/
facts
    endPoints : (string Url, httpServerApi\requestHandler Handler).

clauses
    start(Session) :-
        retractAll(endPoints(_, _)),
        requestQueueOpenID := httpServerApi\requestQueue::new(),
        urlGroupOpenID := httpServerApi\urlGroup::new(Session),
        urlGroupOpenID:binding := requestQueueOpenID,
        httpUtility::uri(_Scheme, _Server, Url_Path, _Query) = httpUtility::uriParse(baseUrl),
        foreach ProviderName = providers:getKey_nd() do
            if tuple(_, _, Provider) = providers:tryGet(ProviderName) then
                SignOnUrl = makeNormalizedUrl(baseUrl, Provider:redirect_uri),
                NormalRedirectUrl =
                    if '/' <> string::tryFrontChar(Provider:redirect_uri) then
                        string::concat("/", Provider:redirect_uri)
                    else
                        Provider:redirect_uri
                    end if,
                SignOnSubUrl =
                    string::format("%s%s",
                        cutTailSlash(
                            if '/' <> string::tryFrontChar(Url_Path) then
                                string::concat("/", Url_Path)
                            else
                                Url_Path
                            end if),
                        addTailSlash(NormalRedirectUrl)),
                if not(endPoints(SignOnSubUrl, _)) then
                    urlGroupOpenID:addUrl(string::concat(SignOnUrl, "/")), % maybe not needed %"https://+:443/FHSDashboard/openidcb/"
                    createEndPoint(SignOnSubUrl, ProviderName), % needed
                    log::writef(log::info, "% %", ProviderName, SignOnUrl)
                end if
            end if
        end foreach,
        if authSendFrom = openIDConnect::frontend then
            OAuthUrl = makeNormalizedUrl(baseUrl, "/oauth/"),
            urlGroupOpenID:addUrl(OAuthUrl),
            Handler = openIDAuthHandler::new(),
            OAuthSubUrl =
                string::format("%s%s",
                    cutTailSlash(
                        if '/' <> string::tryFrontChar(Url_Path) then
                            string::concat("/", Url_Path)
                        else
                            Url_Path
                        end if),
                    "/oauth/"),
            requestQueueOpenID:addRequestHandler(OAuthSubUrl, Handler)
        end if,
        requestQueueOpenID:receive(async\executionContext_pool::defaultPool).

predicates
    createEndPoint : (string Url, string ProviderName).
clauses
    createEndPoint(Url, ProviderName) :-
        Handler = openIDResponseHandler::new(),
        Handler:onResponse := openIDResponseHandler,
        Handler:provider := ProviderName,
        Handler:authSendFrom := authSendFrom,
        Handler:clientPath := clientPath,
        requestQueueOpenID:addRequestHandler(Url, Handler),
        assert(endPoints(Url, Handler)).

/**********************************************************************************
   Close OpenID callback endpoint
**********************************************************************************/
clauses
    shutdown() :-
        if not(isErroneous(requestQueueOpenID)) then
            requestQueueOpenID:dispose()
        end if,
        if not(isErroneous(urlGroupOpenID)) then
            urlGroupOpenID:dispose()
        end if.

/**********************************************************************************
    OpenID Response handling
**********************************************************************************/
predicates
    onOpenIDResponse : openIDResponseHandler::oAuthResponseCallback.
clauses
    onOpenIDResponse(Request, ProviderName, Response) = RedirectTo :-
        try
            StateString = Response:get_default("state", ""),
            State = openID::decodeState(StateString),
            % FED-01. Only the authorization-code branch below is accepted. A second branch used to
            % follow it, taking an id_token straight off the callback for the implicit flow. It is
            % removed: this handler is anonymous and reachable by GET or POST, decodeIdToken does not
            % verify the RSA signature (oAuthToken.pro), and openID::onSignOn resolves the local
            % account from the id_token's email claim alone - so that branch let an unauthenticated
            % caller present a self-made token and be signed in as any user, with no involvement from
            % the identity provider at all.
            %
            % In the code flow the id_token instead arrives over the server-to-IdP back channel. Every
            % configured provider already uses response_type=code, so nothing in the estate depended on
            % the removed branch. Do NOT restore it to re-enable the implicit flow without first
            % implementing signature, iss, aud, exp and nonce validation - it is not safe on its own.
            if Code = Response:tryGet("code") then
                if StateString = Response:tryGet("state") and StateObj = openID::decodeState(StateString) and
                    Id = StateObj:get_string(openIDConnect::state_id_field) and codeChallenges(Id, CodeVerifier, _)
                then
                    Verifier = some(CodeVerifier)
                else
                    Verifier = none
                end if,
                SubResponse = callOpenIdProvider(ProviderName, authorizationCode, Code, Verifier),
                OAuthToken = oAuthToken::decode(SubResponse),
                _IdTokenPayload = OAuthToken:decodeIdToken()
            else
                OAuthToken = oAuthToken::newNothing(),
                _IdTokenPayload = OAuthToken:decodeIdToken()
            end if,
            Error = openID::onSignOn(Request, OAuthToken:id_token, OAuthToken:refresh_token, OAuthToken:access_token, ProviderName),
            RedirectUrl = getBaseUrl(),
            if Message = Error:isSome() then
                RedirectTo = string::format("%s/#authfailed/%s", RedirectUrl, cryptography::base64_encode(binary::mkBinary_utf8(Message)))
            elseif RedirectTo = State:tryGet_string(state_origurl_field) then
                succeed
            else
                exception::raise_error("could not find original Url")
            end if
        catch Tr do
            exception::continue_unknown(Tr)
        end try.

predicates
    callOpenIdProvider : (string ProviderName, oAuthMethod, string Param, optional{string} CodeVerifier) -> string.
clauses
    callOpenIdProvider(ProviderName, authorizationCode, Code, Verifier) = Response :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        RedirectUri = makeNormalizedUrl(getBaseUrl(), Provider:redirect_uri),
        Request =
            string::concat(
                string::concat("grant_type=authorization_code", "&"), %
                string::concat("code=", Code, "&"), %
                string::concat("redirect_uri=", string::replaceAll(RedirectUri, "&", "%26"), "&"),
                string::concat("client_id=", Provider:client_id, "&"), %
                string::concat("client_secret=", Provider:client_secret),
                if some(CodeVerifier) = Verifier then
                    string::concat("&code_verifier=", CodeVerifier)
                else
                    ""
                end if),
        Response = sendRequest(Request, Provider:tokenEndpoint).

    callOpenIdProvider(ProviderName, refreshToken, RefreshToken, _Opt) = Response :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        Request =
            string::concat(
                string::concat("grant_type=refresh_token", "&"), %
                string::concat("refresh_token=", RefreshToken, "&"), %
                string::concat("client_id=", Provider:client_id, "&"), %
                string::concat("client_secret=", Provider:client_secret)),
        Response = sendRequest(Request, Provider:tokenEndpoint).

    callOpenIdProvider(ProviderName, revokeToken, RefreshToken, _Opt) = Response :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        if string::isWhiteSpace(Provider:revokeEndpoint) then
            Response = ""
        else
            Request =
                string::concat(
                    string::concat("token=", RefreshToken, "&"), %
                    string::concat("client_id=", Provider:client_id, "&"), %
                    string::concat("client_secret=", Provider:client_secret)),
            Response = sendRequest(Request, Provider:revokeEndpoint)
        end if.

    callOpenIdProvider(ProviderName, endSession, IdToken, _Opt) = Response :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        if string::isWhiteSpace(Provider:endSessionEndpoint) then
            Response = ""
        else
            Request =
                string::concat(
                    string::concat("id_token_hint=", IdToken, "&"), %
                    string::concat("client_id=", Provider:client_id, "&"), %
                    string::concat("client_secret=", Provider:client_secret)),
            Response = sendRequest(Request, Provider:endSessionEndpoint)
        end if.

/***********************************************************************************************************
   FED-01 - id_token validation

   Before this existed, oAuthToken::decodeIdToken parsed the token with a validator that always
   succeeded, and openID::onSignOn resolved the local account from the email claim of that unverified
   payload. Nothing established that the token came from the identity provider at all.

   Keys come from the provider's published JWKS rather than a pinned certificate, because the estate
   includes public IdPs: Google rotates its signing keys roughly fortnightly, and ADFS, Entra and NetIQ
   all roll over as well. A pinned certificate would turn every rotation into a sign-on outage.
************************************************************************************************************/
class facts
    % One entry per published signing key. Cleared and refilled wholesale by refreshJwks.
    jwksKey : (string ProviderName, string Kid, nCryptKey Key).
    jwksFetchedAt : (string ProviderName, gmtTimeValue At).

constants
    % An unknown kid normally means the provider has rotated, so a refetch is the right response. It is
    % also reachable by anyone who can call the callback with a made-up kid, so refetching is rate
    % limited: without this, forged kids would drive unbounded outbound requests to the IdP.
    jwksMinRefreshIntervalInSeconds = 300.
    % Tolerance for clock drift between this host and the IdP when checking exp.
    idTokenClockSkewInSeconds = 120.

class predicates
    getVerificationKey : (string ProviderName, openIDProvider Provider, string Kid) -> nCryptKey Key determ.
clauses
    % 1. An explicit jwks_uri wins. Preferred everywhere the provider offers one, because it survives
    %    key rotation without a config change.
    getVerificationKey(ProviderName, Provider, Kid) = Key :-
        not(string::isWhiteSpace(Provider:jwks_uri)),
        !,
        Key =
            tryGetJwksKey(ProviderName, Kid)
                otherwise exception::raise_definiteUser(string::format("No signing key '%' published by OpenID provider %", Kid, ProviderName)).

    % 2. A statically configured PEM key, for an IdP that publishes no key set. Checked before
    %    discovery so that such a provider does not make a pointless discovery request: it will have
    %    issuer set too, since iss is validated independently of how the key is found.
    getVerificationKey(ProviderName, Provider, _Kid) = Key :-
        Key = tryGetStaticSigningKey(ProviderName, Provider),
        !.

    % 3. Neither configured, but the issuer is known: every compliant OIDC provider publishes its
    %    jwks_uri at <issuer>/.well-known/openid-configuration.
    getVerificationKey(ProviderName, Provider, Kid) = Key :-
        not(string::isWhiteSpace(Provider:issuer)),
        !,
        Key =
            tryGetJwksKey(ProviderName, Kid)
                otherwise exception::raise_definiteUser(string::format("No signing key '%' published by OpenID provider %", Kid, ProviderName)).

% No fourth clause: with nothing configured this fails, and validateIdToken turns that into a
% refusal. There is deliberately no "skip verification" fallback - that is the original defect.
class facts
    staticSigningKey : (string ProviderName, nCryptKey Key).

class predicates
    tryGetStaticSigningKey : (string ProviderName, openIDProvider Provider) -> nCryptKey Key determ.
clauses
    tryGetStaticSigningKey(ProviderName, _Provider) = Key :-
        staticSigningKey(ProviderName, Cached),
        !,
        Key = Cached.

    tryGetStaticSigningKey(ProviderName, Provider) = Key :-
        not(string::isWhiteSpace(Provider:signing_public_key)),
        !,
        KeyStore = nCryptStorageProvider::openStorageProvider(),
        % Accepts PEM "BEGIN PUBLIC KEY" / "BEGIN RSA PUBLIC KEY" / SSH2, or bare base64.
        Key = KeyStore:importKey_rsa_string(Provider:signing_public_key),
        assert(staticSigningKey(ProviderName, Key)),
        log::writef(log::info, "Using statically configured signing key for OpenID provider %", ProviderName).

class predicates
    tryGetJwksKey : (string ProviderName, string Kid) -> nCryptKey Key determ.
clauses
    tryGetJwksKey(ProviderName, Kid) = Key :-
        jwksKey(ProviderName, Kid, Cached),
        !,
        Key = Cached.

    tryGetJwksKey(ProviderName, Kid) = Key :-
        canRefreshJwks(ProviderName),
        refreshJwks(ProviderName),
        jwksKey(ProviderName, Kid, Key),
        !.

class predicates
    canRefreshJwks : (string ProviderName) determ.
clauses
    canRefreshJwks(ProviderName) :-
        Now = time::getCurrentGmtTimeValue(),
        if jwksFetchedAt(ProviderName, At) then
            LastFetch = At
        else
            LastFetch = 0
        end if,
        Now > LastFetch + jwksMinRefreshIntervalInSeconds * hundredNanosecsPerSecond.

constants
    hundredNanosecsPerSecond = 10 ^ 7.

class facts
    % jwks_uri found by discovery. Cached for the process lifetime: a provider does not move its key
    % set, and this saves a second round trip on every rotation window.
    discoveredJwksUri : (string ProviderName, string Uri).

class predicates
    resolveJwksUri : (string ProviderName, openIDProvider Provider) -> string Uri.
clauses
    resolveJwksUri(_ProviderName, Provider) = Provider:jwks_uri :-
        not(string::isWhiteSpace(Provider:jwks_uri)),
        !.

    resolveJwksUri(ProviderName, _Provider) = Uri :-
        discoveredJwksUri(ProviderName, Cached),
        !,
        Uri = Cached.

    resolveJwksUri(ProviderName, Provider) = Uri :-
        not(string::isWhiteSpace(Provider:issuer)),
        !,
        % OIDC Discovery. The document is fetched from the issuer itself, so the issuer value is the
        % trust anchor for the whole chain - which is why it is configuration and never read from the
        % token.
        DiscoveryUrl = string::concat(cutTailSlash(Provider:issuer), "/.well-known/openid-configuration"),
        Document = httpGet(DiscoveryUrl),
        if o(Config) = json::fromString(Document) then
            Uri = Config:get_string("jwks_uri"),
            assert(discoveredJwksUri(ProviderName, Uri)),
            log::writef(log::info, "Discovered jwks_uri % for OpenID provider %", Uri, ProviderName)
        else
            exception::raise_definiteUser(string::format("Malformed discovery document at % for OpenID provider %", DiscoveryUrl, ProviderName))
        end if.

    resolveJwksUri(ProviderName, _Provider) = _Uri :-
        exception::raise_definiteUser(
            string::format(
                "OpenID provider % has no jwks_uri, no issuer to discover one from, and no signing_public_key, " "so its id_token cannot be verified",
                ProviderName)).

class predicates
    refreshJwks : (string ProviderName).
clauses
    refreshJwks(ProviderName) :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        JwksUri = resolveJwksUri(ProviderName, Provider),
        % Recorded before the fetch, so a provider that is unreachable does not get retried on every
        % request.
        retractAll(jwksFetchedAt(ProviderName, _)),
        assert(jwksFetchedAt(ProviderName, time::getCurrentGmtTimeValue())),
        Body = httpGet(JwksUri),
        if o(Jwks) = json::fromString(Body) then
            retractAll(jwksKey(ProviderName, _, _)),
            KeyStore = nCryptStorageProvider::openStorageProvider(),
            foreach o(KeyObj) in Jwks:get_array("keys") do
                if "RSA" = KeyObj:get_string_default("kty", "") and "sig" = KeyObj:get_string_default("use", "sig") and
                    Kid = KeyObj:get_string_default("kid", "") and Kid <> ""
                then
                    % JWKS gives the modulus and exponent base64url encoded, which is exactly the pair
                    % importPublicRsaKey builds a BCRYPT_RSAPUBLIC_BLOB from.
                    Modulus = cryptography::base64uri_decode(KeyObj:get_string("n")),
                    Exponent = cryptography::base64uri_decode(KeyObj:get_string("e")),
                    assert(jwksKey(ProviderName, Kid, KeyStore:importPublicRsaKey(Exponent, Modulus)))
                end if
            end foreach,
            log::writef(log::info, "Loaded % JWKS signing keys for OpenID provider %", list::length([ K || jwksKey(ProviderName, K, _) ]),
                ProviderName)
        else
            exception::raise_definiteUser(string::format("Malformed JWKS document from OpenID provider %", ProviderName))
        end if.

class predicates
    peekIdTokenKid : (string IdToken) -> string Kid.
clauses
    peekIdTokenKid(IdToken) = Kid :-
        % The header is read without verifying anything, which is safe only because the value is used
        % solely to SELECT a key. It never decides whether verification happens - that is
        % parse_signed_rsa below, and an attacker-chosen kid simply selects a key their token was not
        % signed with.
        if [HeaderSegment | _] = string::split_delimiter(IdToken, ".") then
            HeaderJson = binary::fromBinary_utf8(cryptography::base64uri_decode(HeaderSegment)),
            if o(Header) = json::fromString(HeaderJson) then
                Kid = Header:get_string_default("kid", "")
            else
                exception::raise_definiteUser("id_token header is not valid JSON")
            end if
        else
            exception::raise_definiteUser("id_token is not a well-formed JWT")
        end if.

clauses
    validateIdToken(ProviderName, IdToken) = Payload :-
        tuple(_Icon, _Descr, Provider) = providers:get(ProviderName),
        Kid = peekIdTokenKid(IdToken),
        Key =
            getVerificationKey(ProviderName, Provider, Kid)
                otherwise exception::raise_definiteUser(
                    string::format(
                        "Cannot verify an id_token from OpenID provider %: configure jwks_uri, signing_public_key, " "or issuer for discovery",
                        ProviderName)),
        % Raises if the signature does not verify.
        PayloadJson = jwt::parse_signed_rsa(Key, IdToken, Header),
        % Algorithm confusion: parse_signed_rsa is an RSA verifier, but pin the header anyway so a
        % token claiming "none" or an HMAC alg cannot be steered anywhere else later.
        Alg = Header:get_string_default("alg", ""),
        if not(Alg in ["RS256", "RS384", "RS512"]) then
            exception::raise_definiteUser(string::format("id_token uses unsupported algorithm '%'", Alg))
        end if,
        Payload = idTokenPayload::new(PayloadJson:asString()),
        if not(string::isWhiteSpace(Provider:issuer)) and Payload:iss <> Provider:issuer then
            exception::raise_definiteUser(string::format("id_token issuer '%' is not the configured issuer for %", Payload:iss, ProviderName))
        end if,
        if Payload:aud <> Provider:client_id then
            exception::raise_definiteUser(string::format("id_token audience '%' is not this client", Payload:aud))
        end if,
        NowUnix = time::getCurrentGmtTimeValue() div hundredNanosecsPerSecond - unixEpochOffsetInSeconds,
        if Payload:exp + idTokenClockSkewInSeconds < NowUnix then
            exception::raise_definiteUser("id_token has expired")
        end if.
        % TODO FED-03: the nonce claim is parsed (idTokenPayload:nonce) but cannot be checked until an
        % authorization-request record exists to compare it against - see Phase 4.3 of the remediation
        % plan. Until then a captured id_token can be replayed inside its exp window. PKCE is
        % deliberately off by default (some in-house IdPs do not support it), so state and nonce are
        % what would bind the callback to its session; neither is enforced yet.

constants
    % Windows FILETIME epoch is 1601-01-01, Unix is 1970-01-01.
    unixEpochOffsetInSeconds = 11644473600.

class predicates
    httpGet : (string Url) -> string Body.
clauses
    httpGet(Url) = Body :-
        Http = msxml_HTTP_api::newXmlhttp60(),
        Http:open_predicate("GET", Url, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
        Http:send(comDomains::string("")),
        Status = Http:status,
        if Status <> 200 then
            exception::raise_user(Http:statusText)
        end if,
        Body = Http:responseText.

predicates
    sendRequest : (string, string) -> string.
clauses
    sendRequest(Request, Endpoint) = Response :-
        Http = msxml_HTTP_api::newXmlhttp60(),
        Http:open_predicate("POST", Endpoint, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
        Http:setRequestHeader("Content-Type", "application/x-www-form-urlencoded; charset=utf-8"),
        Http:send(comDomains::string(Request)),
        Status = Http:status,
        if Status <> 200 then
            exception::raise_user(Http:statusText)
        end if,
        Response = Http:responseText.

end implement openIDConnect
