% Copyright PDC

implement endPointHandler
    open core, http, pfc\log\, wwPlatform

facts
    fConfig : federationConfig\federation := erroneous.
    saml20Config : federationConfig\sAML20Federation := erroneous.
    idpMetadata : \saml_schema_metadata_2_0\md\entityDescriptorType := erroneous.

facts
    redirectUrl : optional{string} := none.

clauses
    doRedirect_async(Request, Query) :-
        some(URL) = redirectUrl,
        !,
        redirect::doRedirect_async(Request, string::format("%s?%s", Url, Query)).
    doRedirect_async(Request, _) :-
        returnServerError_async(Request, "Configuration Error", "No redirect URL is set").

clauses
    returnNotFound_async(Request, Message) :-
        Request:status := status_404_notFound,
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(http::header_contentType, "text/html"),
        log::write(log::warn, "Requested resource not found"),
        HTML =
            string::concatList(
                [
                    "<html><head><title>Error</title></head><body>",
                    "<h2>404: Requested Resource not found</h2>",
                    "<p>",
                    Message,
                    "</p>",
                    "</body></html>"
                ]),
        Request:response_string_async(HTML).

clauses
    returnServerError_async(Request, Header, Message) :-
        Request:status := status_404_notFound,
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(http::header_contentType, "text/html"),
        log::write(log::warn, Message),
        HTML =
            string::concatList(
                [
                    "<html><head><title>Error</title></head><body>",
                    "<h2>",
                    Header,
                    "</h2>",
                    "<p>",
                    Message,
                    "</p>",
                    "<p>See application log for more details</p>" "</body></html>"
                ]),
        Request:response_string_async(HTML).

clauses
    returnOK_async(Request) :-
        Request:response_string_async(reason_200_ok),
        Request:status := status_200_ok.

clauses
    setFederationConfig(FC, S20FC) :-
        fConfig := FC,
        saml20Config := S20FC.
        %redirectUrl := getSignonRedirectUrl(S20FC).

    setIdpMetadata(Metadata) :-
        idpMetadata := Metadata.

/***********************************************************************************************************
   Code shared by all end points
***********************************************************************************************************/
clauses
    retrieveIDP(Request) = IDP :-
        % if Common Domain Cookie is set, use it
        if _ = Request:queryString:tryGet(commonDomainCookie::cdcCookieName) then
            CDC = commonDomainCookie::newFromQuery(Request),
            CDC:isSet = true,
            PrefferedID = CDC:getPrefferedIDP()
        else
            PrefferedID = ""
        end if,
        if string::length(PrefferedID) > 0 then
            [IDP | _] = list::filter(saml20Config:iDPEndPoints:add, { (Elem) :- Elem:id = some(PrefferedID) })
        elseif list::length(saml20Config:iDPEndPoints:add) = 1 then
            % if obly one endpint is configured just use it
            [IDP | _] = saml20Config:iDPEndPoints:add
        else
            [IDP | _] = list::filter(saml20Config:iDPEndPoints:add, { (Elem) :- Elem:default = some(true) })
        end if.

clauses
    % Select IDP End Point
    %
    determineIDPConfig(DefaultBinding, Configured, IdpSSOList) = Destination :-
        Destination = federationConfig\iDPEndPointElement::new(),
        Destination:binding := some(DefaultBinding),
        % Determine binding
        if some(ConfiguredEndPoint) = Configured then
            Destination:binding :=
                ConfiguredEndPoint
                :binding
                % verify that metadata allows default binding
        elseif list::exists(IdpSSOList,
                { (Elem) :-
                    Elem = \saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3_iDPSSODescriptor(IdpSSODescriptor),
                    SSOServices = IdpSSODescriptor:singleSignOnService,
                    [H | _] = SSOServices,
                    binding_Uri(DefaultBinding, H:binding)
                })
        then
        else
            Destination:binding :=
                if Destination:binding = some(\federationConfig\repository::pOST()) then
                    some(\federationConfig\repository::rEDIRECT())
                else
                    some(\federationConfig\repository::pOST())
                end if
        end if,
        % Determine URL
        if some(ConfiguredEndPoint2) = Configured and some(Url) = ConfiguredEndPoint2:url then
            Destination:url := some(Url)
        elseif [IdpSSOLocation | _] =
                [ Location ||
                    Elem = list::getMember_nd(IdpSSOList),
                    Elem = \saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3_iDPSSODescriptor(IdpSSODescriptor),
                    SSOServices = IdpSSODescriptor:singleSignOnService,
                    [H | _] = SSOServices,
                    some(DB) = Destination:binding,
                    binding_Uri(DB, H:binding),
                    Location = H:location
                ]
        then
            Destination:url := some(IdpSSOLocation)
        else
            Destination:url := none
        end if.

class predicates
    binding_Uri : (\federationConfig\repository::samlBinding, string BindingUri) determ.
clauses
    binding_Uri(\federationConfig\repository::pOST(), saml20Constants::binding_HTTP_Post).
    binding_Uri(\federationConfig\repository::rEDIRECT(), saml20Constants::binding_HTTP_Redirect).
    binding_Uri(\federationConfig\repository::aRTIFACT(), saml20Constants::binding_HTTP_Artifact).
    binding_Uri(\federationConfig\repository::sOAP(), saml20Constants::binding_HTTP_SOAP).
    binding_Uri(\federationConfig\repository::nOT_SET(), "").

clauses
    sendRequest(Request, Destination, XMLRequest, FragmentID) :-
        Query = makeRequestBody(Destination, XMLRequest, FragmentID),
        if some(Binding) = Destination:binding then
            if Binding = federationConfig\repository::rEDIRECT then
                if some(URL) = Destination:url then
                    Location = string::format("%?%", URL, Query),
                    Request:status := http::status_302_found,
                    ResponseHeaders = Request:responseHeaders,
                    ResponseHeaders:set(http::header_contentType, "text/plain"),
                    % default
                    ResponseHeaders:set(http::header_accessControlAllowOrigin, "*"),
                    ResponseHeaders:set(http::header_accessControlAllowMethods, "GET, POST"),
                    ResponseHeaders:set(http::header_accessControlAllowHeaders, "origin, content-type"),
                    ResponseHeaders:set(http::header_location, Location),
                    log::writef(log::debug, "Redirect to : %", Location)
                else
                    exception::raise_error("Redirect URL is not set")
                end if
            elseif Binding = federationConfig\repository::pOST then
                Request:status := http::status_200_ok,
                ResponseHeaders = Request:responseHeaders,
                ResponseHeaders:set(http::header_contentType, "text/html"),
                % default
                ResponseHeaders:set(http::header_accessControlAllowOrigin, "*"),
                ResponseHeaders:set(http::header_accessControlAllowMethods, "GET, POST"),
                ResponseHeaders:set(http::header_accessControlAllowHeaders, "origin, content-type"),
                _F =
                    async\async::submit_unit(
                        {  :-
                            Request:response_string_async(Query),
                            log::writef(log::debug, "POST Request: %", Query)
                        })
            elseif Binding = federationConfig\repository::aRTIFACT then
            end if
        else
            exception::raise_error("The Binding is not set")
        end if.

    sendNewRequest(Destination, XMLRequest, FragmentID) :-
        Query = makeRequestBody(Destination, XMLRequest, FragmentID),
        Method = getRequestMethod(Destination:binding),
        if some(URL) = Destination:url then
            Location = string::format("%?%", URL, Query),
            Request = msxml_HTTP_api::newXmlhttp60(),
            Request:open_predicate(Method, Location, comDomains::boolean(false), comDomains::string(""), comDomains::string("")),
            Request:setRequestHeader("Content-Type", "text/plain; charset=utf-8"),
            try
                Request:send(comDomains::string("")),
                _Responce = Request:responseText
            catch TraceId do
                exception::raise_error(TraceId)
            end try
        else
            exception::raise_error("Destination URL is not set")
        end if.

clauses
    setDefaultResponseHeaders(Headers) :-
        Headers:set(header_accessControlAllowOrigin, "*"),
        Headers:set(header_accessControlAllowMethods, "GET, POST"),
        Headers:set(header_accessControlAllowHeaders, "origin, content-type").

clauses
    makeRequestBody(Destination, XMLRequest, FragmentID) = QVar:value :-
        QVar = varM{string}::new(""),
        if some(Binding) = Destination:binding then
            if Binding = federationConfig\repository::rEDIRECT then
                RBuilder = redirectBindingBuilder::new(),
                RBuilder:request := XMLRequest,
                if some(StoreLocation) = fConfig:signingCertificate:storeLocation and some(StoreName) = fConfig:signingCertificate:storeName and
                    some(FindByStr) = fConfig:signingCertificate:x509findType
                then
                    FindBy = x509Store::findTypeFromString(FindByStr),
                    FindValue = fConfig:signingCertificate:findValue,
                    SHA = fConfig:sha,
                    RBuilder:setSigningCertificate(StoreLocation, StoreName, FindBy, FindValue, SHA),
                    QVar:value := RBuilder:toQuery()
                else
                    exception::raise_error("Certificate is not set")
                end if
            elseif Binding = federationConfig\repository::pOST then
                ActionURL = if some(URL) = Destination:url then URL else "" end if,
                PBuilder = postBindingBuilder::new(),
                PBuilder:request := XMLRequest,
                PBuilder:actionURL := ActionURL,
                PBuilder:referenceID := FragmentID,
                if some(StoreLocation) = fConfig:signingCertificate:storeLocation and some(StoreName) = fConfig:signingCertificate:storeName and
                    some(FindByStr) = fConfig:signingCertificate:x509findType
                then
                    FindBy = x509Store::findTypeFromString(FindByStr),
                    FindValue = fConfig:signingCertificate:findValue,
                    SHA = fConfig:sha,
                    PBuilder:setSigningCertificate(StoreLocation, StoreName, FindBy, FindValue, SHA),
                    QVar:value := PBuilder:getRequestBody()
                else
                    exception::raise_error("Certificate is not set")
                end if
            elseif Binding = federationConfig\repository::aRTIFACT then
            end if
        else
            exception::raise_error("The Binding is not set")
        end if.

class predicates
    getRequestMethod : (optional{federationConfig\repository::samlBinding} Binding) -> string.
clauses
    getRequestMethod(some(federationConfig\repository::rEDIRECT)) = "GET" :-
        !.
    getRequestMethod(_) = "GET".

end implement endPointHandler
