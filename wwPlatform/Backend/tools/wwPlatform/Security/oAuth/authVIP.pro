% Copyright PDC

implement authVIP inherits oAuth
    open core

domains
    mode = remote; local.

facts
    theMode : mode := remote.
    localAuthHandler : authHandler := erroneous.

clauses
    new(OAuthProvider) :-
        theMode := remote,
        oAuth::new(OAuthProvider).

clauses
    validateToken(Token) = UserProfile :-
        try
            theMode = local,
            !,
            if User = localAuthHandler:getUserInfoLocal(Token) then
                ID = User:providerKey,
                PIC = string::concat(string::replaceAll(oAuthProviderAddress, "/auth/", "/content/profileImage/"), ID),
                UserProfile = userProfile::new(),
                UserProfile:displayName := User:displayName,
                UserProfile:login := User:login,
                UserProfile:id := User:providerKey,
                UserProfile:imageUrl := PIC,
                UserProfile:email := User:eMail,
                UserProfile:authenticatedBy := "VIP"
            else
                exception::raise_error("Unauthorized")
            end if
        catch _TraceId do
            %
            exception::raise_error("Unauthorized")
        end try.

    validateToken(Token) = UserProfile :-
        try
            URL = oAuthProviderAddress,
            Request = jsonObject::new(),
            Request:set_string("jsonrpc", "2.0"),
            Request:set_string("id", toString(math::random(upperBound(unsigned)))),
            Request:set_string("method", "getUserInfo"),
            AuthObject = jsonObject::new(),
            AuthObject:set_string("authtype", "vip"),
            AuthObject:set_string("token", Token),
            Request:set_object("oAuth", AuthObject),
            Stream = outputStream_string::new(),
            Request:writeTo(Stream),
            ReqStr = Stream:getString(),
            XHR = xmlhttp::new(),
            XHR:predicate_open("POST", URL, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
            XHR:setRequestHeader("Content-Type", "application/json; charset=utf-8"),
            XHR:send(comDomains::string(ReqStr)),
            Responce = XHR:get_ResponseText(),
            Json = jsonObject::fromString(Responce),
            UserProfile = userProfile::new(),
            DN = Json:get_string_default("displayName", ""),
            EMAIL = Json:get_string_default("email", ""),
            UN = EMAIL,
            % VIP userName and eMail are equal
            ID = Json:get_string_default("id", "-1"),
            PIC = string::concat(string::replaceAll(oAuthProviderAddress, "/auth/", "/content/profileImage/"), ID),
            UserProfile:displayName := DN,
            UserProfile:login := UN,
            UserProfile:id := ID,
            UserProfile:imageUrl := PIC,
            UserProfile:email := EMAIL,
            UserProfile:authenticatedBy := "VIP"
        catch _TraceId do
            %
            exception::raise_error("Unauthorized")
        end try.

end implement authVIP
