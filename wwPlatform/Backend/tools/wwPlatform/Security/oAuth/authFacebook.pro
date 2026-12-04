% Copyright PDC

implement authFacebook inherits oAuth
    open core

clauses
    new(OAuthProvider, _ClientID) :-
        oAuth::new(OAuthProvider).

constants
    fb_getMe : string = "https://graph.facebook.com/me?fields=id,name,username,email&access_token=%s".
    fb_picture_Url : string = "http://graph.facebook.com/%s/picture".

clauses
    validateToken(AccessToken) = UserProfile :-
        URL = string::format(fb_getMe, AccessToken),
        Req = xmlhttp60::new(),
        Req:open_predicate("GET", URL, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
        Req:setRequestHeader("Content-Type", "application/json; charset=utf-8"),
        try
            Req:send(comDomains::string("")),
            Responce = Req:responseText,
            Json = jsonObject::fromString(Responce),
            UserProfile = userProfile::new(),
            DN = Json:get_string_default("name", ""),
            UN = Json:get_string_default("username", ""),
            ID = Json:get_string_default("id", "-1"),
            EMAIL = Json:get_string_default("email", ""),
            UserProfile:displayName := DN,
            UserProfile:login := UN,
            UserProfile:id := ID,
            UserProfile:imageUrl := string::format(fb_picture_url, ID),
            UserProfile:email := EMAIL,
            UserProfile:authenticatedBy := "Facebook"
        catch _TraceId do
            exception::raise_error("Unauthorized")
        end try.

end implement authFacebook
