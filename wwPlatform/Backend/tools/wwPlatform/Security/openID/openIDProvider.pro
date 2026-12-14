% Copyright (c) PDC A/S

namespace wwPlatform

implement openIDProvider
    open core

facts
    autorizationEndpoint : string := erroneous.
    tokenEndpoint : string := erroneous.
    revokeEndpoint : string := erroneous.
    endSessionEndPoint : string := erroneous.
    client_secret : string := erroneous.
    jwks_uri : string := "".
    issuer : string := "".
    signing_public_key : string := "".
    % required. See OpenID connect specification https://openid.net/specs/openid-connect-core-1_0.html
    scope : string := erroneous.
    response_type : string := erroneous.
    client_id : string := erroneous.
    redirect_uri : string := erroneous.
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

clauses
    new() :-
        state := none,
        response_mode := none,
        nonce := none,
        display := none,
        prompt := none,
        max_age := none,
        ui_locales := none,
        id_token_hint := none,
        login_hint := none,
        acr_values := none.

clauses
    new(ConfigObj) :-
        autorizationEndpoint := ConfigObj:get_string("auth_uri"),
        tokenEndpoint := ConfigObj:get_string("token_uri"),
        revokeEndpoint := ConfigObj:get_string("revoke_uri"),
        endSessionEndpoint := ConfigObj:get_string_default("endSessionEndpoint", ""),
        client_secret := ConfigObj:get_string("client_secret"),
        jwks_uri := ConfigObj:get_string_default("jwks_uri", ""),
        issuer := ConfigObj:get_string_default("issuer", ""),
        signing_public_key := ConfigObj:get_string_default("signing_public_key", ""),
        scope := ConfigObj:get_string_default("scope", "openid profile email phone"),
        client_id := ConfigObj:get_string("client_id"),
        redirect_uri := ConfigObj:get_string("redirect_uri"),
        response_type := ConfigObj:get_string_default("response_type", "code"),
        % optional props
        if json::o(State) = ConfigObj:get_optional("state"):isSome() then
            state := some(State)
        else
            state := none
        end if,
        response_mode := ConfigObj:get_string_optional("response_mode"),
        nonce := ConfigObj:get_string_optional("nonce"),
        display := ConfigObj:get_string_optional("display"),
        prompt := ConfigObj:get_string_optional("prompt"),
        max_age := ConfigObj:get_integer_optional("max_age"),
        ui_locales := ConfigObj:get_string_optional("ui_locales"),
        id_token_hint := ConfigObj:get_string_optional("id_token_hint"),
        login_hint := ConfigObj:get_string_optional("login_hint"),
        acr_values := ConfigObj:get_string_optional("acr_values").

clauses
    toJson() = Value :-
        Value = jsonObject::new(),
        Value:set_string("auth_uri",
            if isErroneous(autorizationEndpoint) then
                ""
            else
                autorizationEndpoint
            end if),
        Value:set_string("token_uri",
            if isErroneous(tokenEndpoint) then
                ""
            else
                tokenEndpoint
            end if),
        Value:set_string("revoke_uri",
            if isErroneous(revokeEndpoint) then
                ""
            else
                revokeEndpoint
            end if),
        Value:set_string("client_secret",
            if isErroneous(client_secret) then
                ""
            else
                client_secret
            end if),
        Value:set_string("scope",
            if isErroneous(scope) then
                "openid"
            else
                scope
            end if),
        Value:set_string("client_id",
            if isErroneous(client_id) then
                ""
            else
                client_id
            end if),
        Value:set_string("redirect_uri",
            if isErroneous(redirect_uri) then
                ""
            else
                redirect_uri
            end if),
        Value:set_string("response_type",
            if isErroneous(response_type) then
                ""
            else
                response_type
            end if),
        % Optional props
        if State = state:isSome() then
            Value:set("state", json::o(State))
        end if,
        if response_mode = some(Mode) then
            Value:set_string("response_mode", Mode)
        end if,
        if nonce = some(Nonce) then
            Value:set_string("nonce", Nonce)
        end if,
        if display = some(Display) then
            Value:set_string("display", Display)
        end if,
        if prompt = some(Prompt) then
            Value:set_string("prompt", Prompt)
        end if,
        if max_age = some(MaxAge) then
            Value:set_integer("max_age", MaxAge)
        end if,
        if ui_locales = some(Locales) then
            Value:set_string("ui_locales", Locales)
        end if,
        if id_token_hint = some(TokenHint) then
            Value:set_string("id_token_hint", TokenHint)
        end if,
        if login_hint = some(LoginHint) then
            Value:set_string("login_hint", LoginHint)
        end if,
        if acr_values = some(ArcValues) then
            Value:set_string("acr_values", ArcValues)
        end if.

end implement openIDProvider
