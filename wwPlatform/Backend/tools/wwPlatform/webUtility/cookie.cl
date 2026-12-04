% Copyright (c) PDC A/S

namespace wwPlatform

class cookie
    open core

predicates
    addAuthCookie : (httpRequest Request,
        tuple{string Token, unsigned ExpiresInMs, boolean Secure, boolean HttpOnly, boolean SameSite, string CookeName, string CookiePath}*).
    deleteAuthCookie : (httpRequest Request, string Token).
    tryGetAuthToken : (httpRequest) -> string Token determ.

end class cookie
