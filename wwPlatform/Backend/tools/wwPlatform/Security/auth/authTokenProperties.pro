% Copyright PDC

namespace wwPlatform

implement authTokenProperties
    open appSettings, pfc\log

class facts
    authCookieName : string := erroneous.
    authCookiePath : string := erroneous.

clauses
    init(ODBCConnection) :-
        log::write(log::debug, "Init Authentication"),
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/AUTH_COOKIE_NAME", str([default("userToken"), maxlength(255), apply({ (_, Val) :- authCookieName := Val })]),
                    layout("UserToken", "Sign-in and sessions",
                        help(inlineelem("Sign-in cookie name", 200, ""),
                            "Name of the cookie holding the sign-in credential. Change it only when two PDC sites share a host name and must not overwrite each other's cookie. Changing it signs everyone out."))),
                setting("Authentication/AUTH_COOKIE_PATH", str([default("/"), maxlength(255), apply({ (_, Val) :- authCookiePath := Val })]),
                    layout("UserToken", "Sign-in and sessions",
                        help(inlineelem("Sign-in cookie path", 200, ""),
                            "URL path the sign-in cookie is sent for. Keep it as a single slash unless the site is served from a sub-path and must not share its cookie with other applications on the same host. Changing it signs everyone out.")))
            ]).

end implement authTokenProperties
