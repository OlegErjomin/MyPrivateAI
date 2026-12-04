% Copyright (c) PDC A/S

namespace wwPlatform

implement openIDAuthHandler
    open core, http, httpServerApi\, pfc\log

facts
    authorizer : requestHandler::authorizer := {  :- succeed }.

clauses
    handleRequest(Request) :-
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(header_contentType, "text/plain"),
        % default
        setDefaultResponseHeaders(ResponseHeaders),
        if "OPTIONS" = Request:method then
            Request:response_string_async(nullString)
        elseif "GET" = Request:method then
            QueryString = Request:queryString,
            if Provider = QueryString:tryGet("provider") then
                openIDConnect::sendAuthorizeRequest(Request, Provider)
            else
                returnServerError_async(Request, "OAuth Handler", "OpenID provider is not specified")
            end if,
            Request:response_string_async(nullString)
        else
            log::write(log::error, "Unsupported HTTP Method:", Request:method),
            returnServerError_async(Request, "OAuth Handler. Unsupported HTTP Method",
                string::concatList(["Requested method is ", Request:method, "Supported methods are: OPTIONS, GET"]))
        end if.

predicates
    setDefaultResponseHeaders : (http::headers Headers).
clauses
    setDefaultResponseHeaders(Headers) :-
        Headers:set(header_accessControlAllowOrigin, "*"),
        Headers:set(header_accessControlAllowMethods, "GET, POST"),
        Headers:set(header_accessControlAllowHeaders, "origin, content-type").

predicates
    returnServerError_async : (request Request, string Header, string Message) suspending.
clauses
    returnServerError_async(Request, Header, Message) :-
        Request:status := status_404_notFound,
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(http::header_contentType, "text/html"),
        Template =
            string::concatList(
                [
                    "<html><head><meta charset=\"UTF-8\"><title>Error</title></head><body style=\"font-family: 'Helvetica'\">",
                    "<h2>",
                    "{{Header}}",
                    "</h2>",
                    "<p>",
                    "{{Message}}",
                    "</p>",
                    "<p>See application log for more details</p>" "</body></html>"
                ]),
        HTML = mustache::instantiate(Template, [tuple("Header", Header), tuple("Message", Message)], ""),
        Request:response_string_async(HTML).

end implement openIDAuthHandler
