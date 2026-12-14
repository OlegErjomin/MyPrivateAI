namespace wwPlatform

interface idTokenPayload
    open core

properties
    aud : string (o). % Audience (who or what the token is intended for)
    iss : string (o). % Issuer (who created and signed this token)
    iat : integer (o). % Issued at (seconds since Unix epoch)
    exp : integer (o). % Expiration time (seconds since Unix epoch)
    sub : string (o). % Subject (whom the token refers to)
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

end interface idTokenPayload
