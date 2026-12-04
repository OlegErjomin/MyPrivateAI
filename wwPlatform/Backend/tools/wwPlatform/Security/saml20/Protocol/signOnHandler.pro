% Copyright PDC

implement signOnHandler inherits endPointHandler
    open core, http, httpServerApi\, pfc\log

facts
    onSignOn : signOnCallback := erroneous.
    requestQueryStrings : mapM{string, webQueryString} := mapM_redBlack{string, webQueryString}::new(). %(string AuthRequestID, webQueryString QueryString) nondeterm.
    authorizer : requestHandler::authorizer := {  :- succeed }.

clauses
    new().

predicates
    handleResponse_async : (request Request, string Samlresponse) suspending.
clauses
    handleResponse_async(Request, Response) :-
        Parser = postBindingParser::new(),
        if some(StoreLocation) = fConfig:signingCertificate:storeLocation and some(StoreName) = fConfig:signingCertificate:storeName and
            some(FindByStr) = fConfig:signingCertificate:x509findType
        then
            FindBy = x509Store::findTypeFromString(FindByStr),
            FindValue = fConfig:signingCertificate:findValue,
            SHA = fConfig:sha,
            Parser:setSigningCertificate(StoreLocation, StoreName, FindBy, FindValue, SHA)
        end if,
        Parser:response := Response,
        if Assertions = Parser:processAssertions(fConfig:verifySignature) then
            wwPlatform\samlAuth::onSignOn(Request, Assertions, idpMetadata:entityID),
            if [RequestID | _] = Assertions:tryGet("inResponseTo") and QueryString = requestQueryStrings:tryGet(RequestID) then
                if Value = QueryString:tryGet("ws") then
                    OtherArgs =
                        [ string::format("%=%", Key, Value) ||
                            Key = QueryString:getKey_nd(),
                            not(Key = "ws"),
                            Value = QueryString:tryGet(Key)
                        ],
                    if list::length(OtherArgs) > 0 then
                        Query = string::format("/#%/?%", Value, string::concatWithDelimiter(OtherArgs, "&"))
                    else
                        Query = string::format("/#%", Value)
                    end if
                else
                    QList =
                        [ string::format("%=%", Key, Value) ||
                            Key = QueryString:getKey_nd(),
                            Value = QueryString:tryGet(Key)
                        ],
                    Query = string::format("/?%", string::concatWithDelimiter(QList, "&"))
                end if
            else
                Query = ""
            end if,
            doRedirect_async(Request, Query)
        else
            returnServerError_async(Request, "Error in SignOn handler", "Can't process assertions. Please check Identity Provider configuration")
        end if.

% https://oemac.pdc.spb.su/test/pdcdashboard/#tabs/0/workspaces/746
clauses
    setFederationConfig(FC, S20FC) :-
        endPointHandler::setFederationConfig(FC, S20FC),
        redirectUrl := getSignonRedirectUrl(S20FC).

clauses
    sendAuthnRequest(Request) :-
        if IDP = retrieveIDP(Request) then
            AthnRequest = sAML20AuthnRequest::new(saml20Config),
            if not(Request:queryString:isEmpty()) then
                requestQueryStrings:set(AthnRequest:requestID, Request:queryString)
            end if,
            log::writef(log::debug, "Request prepared %", AthnRequest),
            transferClient(Request, IDP, AthnRequest)
        else
            exception::raise_error("No one Identity Provider is configured")
        end if.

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
                handleResponse_async(Request, SamlResponse)
            else
                returnServerError_async(Request, "Unsupported SAML Response", Body)
            end if
        elseif "GET" = Request:method then
            succeed
/*
            if _ = Request:queryString:tryGet(artifactBindingConstants::artifactQueryStringName) then
                Continuation:success(unit)
            elseif _SamlResponse = Request:queryString:tryGet("SAMLResponse") then
                Continuation:success(unit)
            elseif _ = Request:queryString:tryGet("r")
                /*  Saml20Federation.EnableCommonDomains  */
            then
                % ToDo Why this test when nothing it done in both cases
                Continuation:success(unit)
            else
                Continuation:success(unit)
            end if
            */
        else
            log::write(log::error, "Unsupported HTTP Method:", Request:method),
            returnServerError_async(Request, "Signon Handler. Unsupported HTTP Method",
                string::concatList(["Requested method is ", Request:method, "Supported methods are: OPTIONS, POST, GET"]))
        end if.

predicates
    transferClient : (httpRequest Request, federationConfig\iDPEndPoint IDPEndPoint, saml20AuthnRequest AuthnRequest).
clauses
    transferClient(Request, IDPEndPoint, AuthnRequest) :-
        %iDPEndPointElement::
        IdpSSOList =
            list::filter(idpMetadata:seq_choice3,
                { (ELem) :- Elem = \saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3_iDPSSODescriptor(_) }),
        Destination = determineIDPConfig(\federationConfig\repository::redirect, IDPEndPoint:sSO, IdpSSOList),
        AuthnRequest:setDestination(Destination:url),
        AuthnRequest:setIsPassive(
            if IsPassive = Request:queryString:tryGet("isPassive") then
                some(toBoolean(IsPassive = string::toLowerCase("true")))
            else
                none
            end if),
        AuthnRequest:setForceAuthn(IDPEndPoint:forceAuthn),
        if some(Binding) = Destination:binding then
            if Binding = federationConfig\repository::pOST then
                AuthnRequest:setProtocolBinding(some(saml20Constants::binding_HTTP_Post))
            end if
        end if,
        if some(SSOEndPoint) = IDPEndPoint:sSO then
            AuthnRequest:setProtocolBinding(SSOEndPoint:forceProtocolBinding)
        end if,
        XMLRequest = AuthnRequest:getXML(),
        log::writef(log::debug, "Do transfer to client with: % %", Destination:binding, Destination:url),
        sendRequest(Request, Destination, XMLRequest, AuthnRequest:requestID).

class predicates
    getSignonRedirectUrl : (federationConfig\sAML20Federation Config) -> optional{string}.
clauses
    getSignonRedirectUrl(Config) = URL :-
        [SignOnEndPoint | _] =
            list::filter(Config:serviceProvider:serviceEndPoint, { (Elem) :- Elem:type = some(federationConfig\repository::signon) }),
        !,
        URL = SignOnEndPoint:redirectUrl.

    getSignOnRedirectUrl(_) = none.

end implement signOnHandler
