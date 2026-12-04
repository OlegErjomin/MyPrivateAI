namespace wwPlatform

implement oAuthToken
    open core

% token fields
facts
    access_token : string.
    refresh_token_expires_in : optional{integer}. % seconds
    expires_in : integer. %seconds
    token_type : string.
    resource : optional{string}. % is in answer, but we do not use it
    refresh_token : optional{string}.
    id_token : optional{string}.
% Error response fields
    error : optional{string}.
    error_description : optional{string}.

facts
    refresh_token_creation_time : core::localTimeValue.
    token_creation_time : core::localTimeValue.

constructors
    new : (jsonObject).
clauses
    new(JsonObject) :-
        access_token := JsonObject:get_string("access_token"),
        refresh_token_expires_in := JsonObject:get_integer_optional("refresh_token_expires_in"),
        expires_in := JsonObject:get_integer("expires_in"),
        token_type := JsonObject:get_string("token_type"),
        resource := JsonObject:get_string_optional("resource"),
        refresh_token := JsonObject:get_string_optional("refresh_token"),
        id_token := JsonObject:get_string_optional("id_token"),
        error := JsonObject:get_string_optional("error"),
        error_description := JsonObject:get_string_optional("error_description"),
        % set time fields
        token_creation_time := time::now():getTime(),
        refresh_token_creation_time := token_creation_time.

clauses
    newNothing() :-
        access_token := "",
        refresh_token_expires_in := core::none,
        expires_in := 0,
        token_type := "",
        resource := core::none,
        refresh_token := core::none,
        id_token := core::none,
        error := core::none,
        error_description := core::none,
        refresh_token_creation_time := 0,
        token_creation_time := 0.

clauses
    refreshTokenExpiresAt() = refresh_token_creation_time + RefreshTokenExpiry * core::oneSecond :-
        refresh_token_expires_in = some(RefreshTokenExpiry),
        RefreshTokenExpiry > 0,
        !.
    refreshTokenExpiresAt() = time::now():getTime().

clauses
    tokenExpiresAt() = token_creation_time + Expires_In :-
        Expires_In = expires_in * core::oneSecond,
        Expires_In > 0,
        !.
    tokenExpiresAt() = time::now():getTime().

clauses
    validateToken(_) :-
        string::isWhiteSpace(token_type),
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(_) :-
        string::isWhiteSpace(access_token),
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(_) :-
        expires_in < 0,
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(_) :-
        id_token = some(IdToken),
        string::isWhiteSpace(IdToken),
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(false).
    validateToken(true) :-
        refresh_token = core::none,
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(true) :-
        refresh_token = some(RefreshToken),
        string::isWhiteSpace(RefreshToken),
        exception::raise_definiteUser("OpenIdTokenError").
    validateToken(true) :-
        if refresh_token_expires_in = some(RefreshTokenExpiry) then
            if RefreshTokenExpiry < 0 then
                exception::raise_definiteUser("OpenIdTokenError")
            end if
        end if.

clauses
    decodeIdToken() = Payload :-
        HeaderValidator =
            { (tuple(Alg, Typ)) :-
                Alg = "RS256",
                Typ = "JWT"
            },
        HeaderParser =
            { (HeaderJson) = tuple(Alg, Typ) :-
                JsonObject = jsonObject::fromString(HeaderJson),
                Alg = JsonObject:get_string("alg"),
                Typ = JsonObject:get_string("typ")
            },
        PayloadParser = { (PayloadString) = idTokenPayload::new(PayloadString) },
        Validator = { (_Signed, _Signature) :- succeed },
        if id_token = some(IdToken) then
            JWT = jwToken{idTokenPayload, tuple{string, string}}::new(IdToken, HeaderParser, HeaderValidator, PayloadParser, Validator),
            Payload = JWT:payload
        else
            exception::raise_definiteUser("OpenIdTokenError")
        end if.

clauses
    decodeAccessToken() = Payload :-
        HeaderValidator =
            { (tuple(Alg, Typ)) :-
                Alg = "RS256",
                Typ = "JWT"
            },
        HeaderParser =
            { (HeaderJson) = tuple(Alg, Typ) :-
                JsonObject = jsonObject::fromString(HeaderJson),
                Alg = JsonObject:get_string("alg"),
                Typ = JsonObject:get_string("typ")
            },
        PayloadParser = { (PayloadString) = accessTokenPayload::new(PayloadString) },
        Validator = { (_Signed, _Signature) :- succeed },
        JWT = jwToken{accessTokenPayload, tuple{string, string}}::new(access_token, HeaderParser, HeaderValidator, PayloadParser, Validator),
        Payload = JWT:payload.

clauses
    decode(OAuthString) = OAuthToken :-
        JsonObject = jsonObject::fromString(OAuthString),
        OAuthToken = oAuthToken::new(JsonObject).

end implement oAuthToken
