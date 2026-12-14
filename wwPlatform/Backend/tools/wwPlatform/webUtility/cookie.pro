% Copyright (c) PDC A/S

namespace wwPlatform

implement cookie
    open core, http

clauses
    addAuthCookie(Request, CookieDefs) :-
        ResponseHeaders = Request:responseHeaders,
        Cookies =
            [ Cookie ||
                tuple(Token, ExpiresIn, Secure, HttpOnly, SameOrigin, CookieName, CookiePath) in CookieDefs,
                if ExpiresIn > 0 then
                    Expires = time::now(),
                    Expires:addDuration(duration::new(0, 0, 0, ExpiresIn)),
                    % Cookie expiration time must be in format DAY, DD-MMM-YYYY HH:MM:SS GMT
                    TF = timeFormatter::new_UTC(0x09), % GMT
                    ExpiresStr =
                        string::format("expires=%s;",
                            string::concat(TF:formatDate(Expires, "ddd, dd-MMM-yyyy"), " ", TF:formatTime(Expires, "HH:mm:ss"), " GMT"))
                else
                    % Set SessionOnly cookie.  Used for RememberMe=false mode
                    ExpiresStr = ""
                end if,
                Cookie0 = string::format("%s=%s; %s Path=%s", CookieName, Token, ExpiresStr, CookiePath),
                SameSite = if true = SameOrigin then "Lax" else "None" end if,
                Cookie1 = if true = Secure or SameSite = "None" then string::concat(Cookie0, ";Secure") else Cookie0 end if,
                Cookie2 = string::concat(Cookie1, string::format(";SameSite=%", SameSite)),
                Cookie = if true = HttpOnly then string::concat(Cookie2, ";HttpOnly") else Cookie2 end if
            ],
        ResponseHeaders:set(http::header_setCookie, string::concatWithDelimiter(Cookies, ", ")).

/*
    addRefreshCookie(Request, Token, ExpiresIn, Secure, HttpOnly) :-
        ResponseHeaders = Request:responseHeaders,
        if ExpiresIn > 0 then
            Expires = time::now(),
            Expires:addDuration(duration::new(0, 0, 0, ExpiresIn)),
            % Cookie expiration time must be in format DAY, DD-MMM-YYYY HH:MM:SS GMT
            TF = timeFormatter::new_UTC(0x09), % GMT
            ExpiresStr =
                string::format("expires=%s;",
                    string::concat(TF:formatDate(Expires, "ddd, dd-MMM-yyyy"), " ", TF:formatTime(Expires, "HH:mm:ss"), " GMT"))
        else
            ExpiresStr = ""
        end if,
        RefreshCookieName = string::concat("refresh-", authTokenProperties::authCookieName),
        Cookie0 = string::format("%s=%s; %s Path=%s", RefreshCookieName, Token, ExpiresStr, authTokenProperties::authCookiePath),
        Cookie1 = if true = Secure then string::concat(Cookie0, ";Secure") else Cookie0 end if,
        Cookie = if true = HttpOnly then string::concat(Cookie1, ";HttpOnly") else Cookie1 end if,
        ResponseHeaders:set(http::header_setCookie, Cookie).
*/
    deleteAuthCookie(Request, Token) :-
        ResponseHeaders = Request:responseHeaders,
        Expires = time::now(),
        Expires:subtractDuration(duration::new(1, 0, 0, 0)),
        % Cookie expiration time must be in format DAY, DD-MMM-YYYY HH:MM:SS GMT
        TF = timeFormatter::new_UTC(0x09), % GMT
        ExpiresStr = string::concat(TF:formatDate(Expires, "ddd, dd-MMM-yyyy"), " ", TF:formatTime(Expires, "HH:mm:ss"), " GMT"),
        Cookie =
            string::format("%s=%s; expires=%s; Path=%s", authTokenProperties::authCookieName, Token, ExpiresStr, authTokenProperties::authCookiePath),
        ResponseHeaders:set(http::header_setCookie, Cookie).

    tryGetAuthToken(Request) = Token :-
        CookieName = authTokenProperties::authCookieName,
        CookiePlusEq = string::concat(CookieName, "="),
        Headers = Request:headers,
        Len = string::length(CookiePlusEq),
        Cookies = Headers:tryGet("Cookie"),
        CookList = string::split_delimiter(Cookies, ";"),
        UserTokenCookie =
            list::exists(CookList,
                { (Elem) :-
                    string::tryFront(string::trim(Elem), Len, Front, _MayBeToken),
                    Front = CookiePlusEq
                }),
        string::front(string::trim(UserTokenCookie), Len, _Front, Token).

end implement cookie
