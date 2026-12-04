% Copyright PDC

implement logoutHandler inherits endPointHandler
    open core, wwPlatform, http, httpServerApi\, pfc\log

facts
    onLogout : logoutCallback := erroneous.
    authorizer : requestHandler::authorizer := {  :- succeed }.

clauses
    new().

clauses
    setFederationConfig(FC, S20FC) :-
        endPointHandler::setFederationConfig(FC, S20FC),
        redirectUrl := getLogoutRedirectUrl(S20FC).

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
            if SamlResponse = QueryParser:tryGet("SAMLResponse") then
                handleResponsePOST_async(Request, SamlResponse)
            elseif _SamlRequest = QueryParser:tryGet("SAMLRequest") then
                succeed
            else
                log::write(log::error, "Unsupported SAML Action", Body),
                returnServerError_async(Request, "Unsupported SAML Action", Body)
            end if
        elseif "GET" = Request:method then
            if SamlResponse = Request:queryString:tryGet("SAMLResponse") then
                handleResponseREDIRECT_async(Request, SamlResponse)
            end if
        else
            log::write(log::error, "Unsupported HTTP Method:", Request:method),
            returnServerError_async(Request, "Logout Handler. Unsupported HTTP Method",
                string::concatList(["Requested method is ", Request:method, "Supported methods are: OPTIONS, POST, GET"]))
        end if.

predicates
    handleResponsePOST_async : (request Request, string Samlresponse) suspending.
clauses
    handleResponsePOST_async(Request, Response) :-
        Parser = postBindingParser::new(),
        Parser:response := Response,
        if Assertions = Parser:processLogout() then
            if not(isErroneous(onLogout)) then
                onLogout(Request, Assertions)
            end if,
            doRedirect_async(Request, "")
        else
            returnServerError_async(Request, "Error in Logout handler", "Can't process assertions. Please check Identity Provider configuration")
        end if.

predicates
    handleResponseREDIRECT_async : (request Request, string Samlresponse) suspending.
clauses
    handleResponseREDIRECT_async(Request, Response) :-
        Parser = redirectBindingParser::new(),
        Parser:response := Response,
        if Assertions = Parser:processLogout() then
            samlAuth::onLogout(Request, Assertions),
            %if not (isErroneous(onLogout)) then
            %    onLogout(Request, Assertions)
            %end if,
            doRedirect_async(Request, "")
        else
            returnServerError_async(Request, "Error in Logout handler", "Can't process assertions. Please check Identity Provider configuration")
        end if.

clauses
    sendLogoutRequest(Request, Session, Subject) = tuple(ID, Action) :-
        if IDP = retrieveIDP(Request) then
            LogoutRequest = sAML20LogoutRequest::new(saml20Config),
            LogoutRequest:setSession(Session),
            LogoutRequest:setSubjectToLogout(Subject),
            ID = LogoutRequest:requestID,
            Action = transferClient(Request, IDP, LogoutRequest)
        else
            exception::raise_error("No one Identity Provider is configured")
        end if.

predicates
    transferClient : (httpRequest Request, federationConfig\iDPEndPoint IDPEndPoint, saml20LogoutRequest AuthnRequest) -> userStore::clientAction.
clauses
    transferClient(_Request, IDPEndPoint, LogoutRequest) = Action :-
        IdpSSOList =
            list::filter(idpMetadata:seq_choice3,
                { (ELem) :- Elem = \saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3_iDPSSODescriptor(_) }),
        Destination = determineIDPConfig(\federationConfig\repository::redirect, IDPEndPoint:sLO, IdpSSOList),
        if some(URL) = Destination:url then
            if _Pos = string::search(URL, "?wa=wsignout") then
                % This is ADFS ws-fed signout endpoint, just redirect there
                Action = userStore::redirect(URL)
            else
                % Build SAML LogoutRequest and send it to IdP
                LogoutRequest:setDestination(Destination:url),
                XMLRequest = LogoutRequest:getXML(),
                Query = makeRequestBody(Destination, XMLRequest, LogoutRequest:requestID),
                Action = userStore::redirect(string::format("%?%", URL, Query))
            end if
        else
            Action = userStore::noAction,
            exception::raise_error("Destionation URL is not set")
        end if.

class predicates
    getLogoutRedirectUrl : (federationConfig\sAML20Federation Config) -> optional{string}.
clauses
    getLogoutRedirectUrl(Config) = URL :-
        [LogoutEndPoint | _] =
            list::filter(Config:serviceProvider:serviceEndPoint, { (Elem) :- Elem:type = some(federationConfig\repository::logout) }),
        !,
        URL = LogoutEndPoint:redirectUrl.

    getLogoutRedirectUrl(_) = none.

end implement logoutHandler
