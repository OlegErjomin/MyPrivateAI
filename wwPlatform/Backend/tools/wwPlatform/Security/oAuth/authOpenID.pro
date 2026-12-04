% Copyright PDC

implement authOpenID inherits oAuth
    open core

clauses
    new(OAuthProvider) :-
        oAuth::new(OAuthProvider).

constants
    userProfileRelativeUri : string = "/api/userInfo".

clauses
    validateToken(AccessToken) = UserProfile :-
        URL = string::concat(oAuthProviderAddress, userProfileRelativeUri),
        Req = xmlhttp60::new(),
        Req:open_predicate("POST", URL, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
        Req:setRequestHeader("Content-Type", "application/json; charset=utf-8"),
        Req:setRequestHeader("Authorization", string::concat("Bearer ", AccessToken)),
        try
            Req:send(comDomains::string("")),
            Responce = Req:responseText,
            Json = jsonObject::fromString(Responce),
            UserProfile = userProfile::new(),
            DN = Json:get_string_default("FriendlyName", ""),
            EMAIL = Json:get_string_default("emaiAddr", ""),
            UN = EMAIL,
            % OID userName and eMail are equal
            ID = Json:get_string_default("id", "-1"),
            PIC = Json:get_string_default("picture", ""),
            UserProfile:displayName := DN,
            UserProfile:login := UN,
            UserProfile:id := ID,
            UserProfile:imageUrl := PIC,
            UserProfile:email := EMAIL,
            UserProfile:authenticatedBy := "CustomOpenID"
        catch _TraceId do
            %
            exception::raise_error("Unauthorized")
        end try.

end implement authOpenID
