% Copyright (c) PDC A/S

namespace wwPlatform

implement openIDResponseHandler
    open core, http, httpServerApi\, pfc\log

facts
    onSignOn : signOnCallback := erroneous.
    onResponse : oAuthResponseCallback := erroneous.
    provider : string := erroneous.
    authorizer : requestHandler::authorizer := {  :- succeed }.

facts
    authSendFrom : openIDConnect::authSendFrom := openIDConnect::backend.
    clientPath : string := erroneous.

clauses
    new().

clauses
    handleRequest(Request) :-
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(header_contentType, "text/plain"),
        % default
        setDefaultResponseHeaders(ResponseHeaders),
        if "OPTIONS" = Request:method then
            Request:response_string_async(nullString)
        elseif "POST" = Request:method then
            Body = Request:readBody_async(),
            Scanner = scannerSupport_string::new_string(Body),
            QueryParser = webQueryString::new(),
            QueryParser:parse(Scanner),
            processOAuthResponse_async(Request, QueryParser)
        elseif "GET" = Request:method then
            QueryString = Request:queryString,
            processOauthResponse_async(Request, QueryString)
        else
            log::write(log::error, "Unsupported HTTP Method:", Request:method),
            returnServerError_async(Request, "Signon Handler. Unsupported HTTP Method",
                string::concatList(["Requested method is ", Request:method, "Supported methods are: OPTIONS, POST, GET"]))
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
        if not(isErroneous(clientPath)) and file::existExactFile(filename::createPath(clientPath, "assets/error.html")) then
            Template = file::readString(filename::createPath(clientPath, "assets/error.html"))
        else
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
                    ])
        end if,
        HTML = mustache::instantiate(Template, [tuple("Header", Header), tuple("Message", Message)], ""),
        Request:response_string_async(HTML).

predicates
    processOauthResponse_async : (request Request, webQueryString Response) suspending.
clauses
    processOauthResponse_async(Request, Response) :-
        try
            RedirectTo = onResponse(Request, provider, Response),
            redirect::doRedirect_async(Request, RedirectTo)
        catch TraceId do
            if authSendFrom = openIdConnect::backend then
                if exception::isDefiniteUserError(TraceId) then
                    ErrorList =
                        [ Error ||
                            exception::descriptor(_PP, _E, _Kind, ExtraInfo, _GMT, _TheradId) = exception::getDescriptor_nd(TraceId),
                            Values = [ Value || namedValue(_N, string(Value)) = list::getMember_nd(ExtraInfo) ],
                            Error = string::concatWithDelimiter(Values, "<br/>\n")
                        ],
                    ErrorMessage = string::concatWithDelimiter(ErrorList, "<br/>\n"), % exceptionDump::dumpToString_info(TraceInfo),
                    returnServerError_async(Request, "Error during SignOn", ErrorMessage)
                else
                    exception::continue_unknown(TraceId, "Error during authentication")
                end if
            else
                % if it isn't backend we do as before
                ErrorList =
                    [ Error ||
                        exception::descriptor(_PP, _E, _Kind, ExtraInfo, _GMT, _TheradId) = exception::getDescriptor_nd(TraceId),
                        Values = [ Value || namedValue(_N, string(Value)) = list::getMember_nd(ExtraInfo) ],
                        Error = string::concatWithDelimiter(Values, "<br/>\n")
                    ],
                ErrorObj = jsonObject::new(),
                ErrorObj:set_string("severity", "high"),
                ErrorObj:set_string("title", "Error during SignOn"),
                ErrorObj:set_array("message", [ json::s(Error) || Error in ErrorList ]),
                ErrorStr = json::asString(json::o(ErrorObj)),
                ErrorB64 = cryptography::base64_encode(binary::mkBinary_utf8(ErrorStr)),
                redirect::doRedirect_async(Request, string::format("./#error/%s", ErrorB64))
            end if
        end try.

end implement openIDResponseHandler
