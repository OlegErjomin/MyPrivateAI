% Copyright PDC

implement authGoogle inherits oAuth
    open core

%facts
%clientID : string.
clauses
    new(OAuthProvider, _ClientID) :-
        oAuth::new(OAuthProvider).

constants
    google_GetUserInfo : string = "https://www.googleapis.com/oauth2/v1/userinfo?access_token=%s".

clauses
    validateToken(AccessToken) = UserProfile :-
        URL = string::format(google_GetUserInfo, AccessToken),
        Req = xmlhttp60::new(),
        Req:open_predicate("GET", URL, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
        Req:setRequestHeader("Content-Type", "application/json; charset=utf-8"),
        try
            Req:send(comDomains::string("")),
            Responce = Req:responseText,
            Json = jsonObject::fromString(Responce),
            UserProfile = userProfile::new(),
            DN = Json:get_string_default("name", ""),
            EMAIL = Json:get_string_default("email", ""),
            UN = EMAIL,
            % Google userName and eMail are equal
            ID = Json:get_string_default("id", "-1"),
            PIC = Json:get_string_default("picture", ""),
            UserProfile:displayName := DN,
            UserProfile:login := UN,
            UserProfile:id := ID,
            UserProfile:imageUrl := PIC,
            UserProfile:email := EMAIL,
            UserProfile:authenticatedBy := "Google"
        catch _TraceId do
            %
            exception::raise_error("Unauthorized")
        end try.

end implement authGoogle
