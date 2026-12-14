namespace wwPlatform

implement idTokenPayload
    open core

facts
    % Required fields
    aud : string. % Audience (who or what the token is intended for)
    iss : string. % Issuer (who created and signed this token)
    iat : integer. % Issued at (seconds since Unix epoch)
    exp : integer. % Expiration time (seconds since Unix epoch)
    sub : string. % Subject (whom the token refers to)
    % Optional fields. Standard Claims (See Section 5.1 of https://openid.net/specs/openid-connect-core_1.0.html)
    nonce : optional{string}. % String value to assotiate Client session with ID Token
    state : optional{jsonObject}.
    nbf : optional{integer}. % Not valid before (seconds since Unix epoch)
    auth_time : optional{integer}. % Time when authentication occurred (seconds since Unix epoch)
    email : optional{string}.
    name : optional{string}. % Unique name
    given_name : optional{string}.
    family_name : optional{string}.
    middle_name : optional{string}.
    nickname : optional{string}.
    preferred_username : optional{string}.
    profile : optional{string}. % URL of the End-User's profile page
    picture : optional{string}. % URL of the End-User's profile picture.
    website : optional{string}. % URL of the End-User's Web page or blog
    email_verified : optional{boolean}.
    gender : optional{string}.
    birthdate : optional{string}. % End-User's birthday, represented as an ISO 8601:2004 [ISO8601‑2004] YYYY-MM-DD format.
    zoneinfo : optional{string}. % IANA zone name: Europe/Paris or America/Los_Angeles.
    locale : optional{string}. % End-User's locale, represented as a BCP47 [RFC5646] language tag.
    phone_number : optional{string}. % End-User's preferred telephone number. E.164 [E.164] is RECOMMENDED as the format of this Claim, for example, +1 (425) 555-1212
    phone_number_verified : optional{boolean}.
    address : optional{string}. % End-User's postal address
    pwd_exp : optional{string}. % Password expires (seconds)
    upn : optional{string}. % Unique P name
    sid : optional{string}. %Session id (string identifier for session)

clauses
    new(JsonString) :-
        JsonObject = jsonObject::fromString(JsonString),
        aud := JsonObject:get_string("aud"),
        iss := JsonObject:get_string("iss"),
        iat := JsonObject:get_integer("iat"),
        exp := JsonObject:get_integer("exp"),
        sub := JsonObject:get_string("sub"),
        nonce := JsonObject:get_string_optional("nonce"),
        if State = JsonObject:tryGet_object("state") then
            state := some(State)
        else
            state := none()
        end if,
        email := JsonObject:get_string_optional("email"),
        name := JsonObject:get_string_optional("name"),
        given_name := JsonObject:get_string_optional("given_name"),
        family_name := JsonObject:get_string_optional("family_name"),
        middle_name := JsonObject:get_string_optional("middle_name"),
        nickname := JsonObject:get_string_optional("nickname"),
        preferred_username := JsonObject:get_string_optional("preferred_username"),
        profile := JsonObject:get_string_optional("profile"),
        picture := JsonObject:get_string_optional("picture"),
        website := JsonObject:get_string_optional("website"),
        email_verified := JsonObject:get_boolean_optional("email_verified"),
        gender := JsonObject:get_string_optional("gender"),
        birthdate := JsonObject:get_string_optional("birthdate"),
        zoneinfo := JsonObject:get_string_optional("zoneinfo"),
        locale := JsonObject:get_string_optional("locale"),
        phone_number := JsonObject:get_string_optional("phone_number"),
        phone_number_verified := JsonObject:get_boolean_optional("phone_number_verified"),
        address := JsonObject:get_string_optional("address"),
        auth_time := JsonObject:get_integer_optional("auth_time"),
        pwd_exp := JsonObject:get_string_optional("pwd_exp"),
        upn := JsonObject:get_string_optional("upn"),
        sid := JsonObject:get_string_optional("sid"),
        nbf := JsonObject:get_integer_optional("nbf").

end implement idTokenPayload
