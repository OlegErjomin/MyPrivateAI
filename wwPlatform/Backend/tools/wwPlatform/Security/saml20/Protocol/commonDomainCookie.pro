% Copyright PDC

implement commonDomainCookie
    open http

facts
    isSet : boolean := false.
    knownIDP : setM{string} := setM_redBlack::new().

clauses
    newFromQuery(Request) :-
        if Cookies = Request:queryString:tryGet(cdcCookieName) then
            parseCookies(Cookies)
        end if.

    newFromCookies(Request) :-
        if Cookies = Request:headers:tryGet(http::header_cookie) then
            parseCookies(Cookies)
        end if.

predicates
    parseCookies : (string RawValue).
clauses
    parseCookies(RawValue) :-
        foreach B64Chunk = list::getMember_nd(string::split(RawValue, " ")) do
            %IDP = cryptography::base64_decode_string(B64Chunck),
            IDP = binary::fromBinary_utf8(cryptography::base64_decode(B64Chunk)),
            if not(knownIDP:contains(IDP)) then
                knownIDP:insert(IDP)
            end if
        end foreach,
        isSet := toBoolean(knownIDP:isEmpty()).

clauses
    getPrefferedIDP() = knownIDP:tryGetFirst() otherwise "".

end implement commonDomainCookie
