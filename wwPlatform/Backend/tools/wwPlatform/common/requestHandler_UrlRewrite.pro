% Copyright (c) PDC A/S

namespace wwPlatform

implement requestHandler_UrlRewrite
    open core, httpServerApi\

facts
    authorizer : authorizer := succeed_susp.

clauses
    handleRequest(Request) :-
        ResponseHeaders = Request:responseHeaders,
        Host = Request:host,
        Url = Request:url_raw,
        UrlRedirect = if '/' <> string::tryFrontChar(Url) then string::concat("/", Url) else Url end if,
        HostRedirect = string::replaceAll(Host, ":80", ":443"),
        MappedUrl = string::concat("https://", HostRedirect, UrlRedirect),
        Request:status := http::status_302_found,
        ResponseHeaders:set(http::header_location, MappedUrl),
        Request:response_empty_async().

end implement requestHandler_UrlRewrite
