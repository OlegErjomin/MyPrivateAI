% Copyright PDC

implement saml20ServiceProvider
    open core, wwPlatform, pfc\web\xmlSupport2\xmlSupport, pfc\log, httpServerApi

facts
    fConfig : federationConfig\federation := erroneous.
    saml20Config : federationConfig\sAML20Federation := erroneous.
    idpEntityDescriptor : \saml_schema_metadata_2_0\md\entityDescriptorType := erroneous.
    baseUrl : string := erroneous.
    requestQueueSAML : requestQueue := erroneous.
    urlGroupSAML : urlGroup := erroneous.

clauses
    new(FederationConfigPathName) :-
        if Doc = tryLoad(FederationConfigPathName) then
            FedNode = Doc:selectSingleNode("/configuration/Federation"),
            FedNodeVar = varM::new(FedNode),
            fConfig := federationConfig\federationConfig_fromXmlDom::new():fromXmlDom_federation(FedNodeVar),
            Saml20FedNode = Doc:selectSingleNode("/configuration/SAML20Federation"),
            Saml20FedNodeVar = varM::new(Saml20FedNode),
            saml20Config := federationConfig\federationConfig_fromXmlDom::new():fromXmlDom_saml20federation(Saml20FedNodeVar),
            % Federation congig may override base URL
            if some(SPUrl) = saml20Config:serviceProvider:server then
                baseUrl := SPUrl,
                if string::lastChar(baseUrl, Front, Last) and Last = '/' then
                    baseUrl := Front
                end if
            end if,
            % cut last '/' if any
            if some(IdpMetadataPath) = saml20Config:iDPEndPoints:metadata then
                loadIdpMetadata(IdpMetadataPath)
            end if,
            checkConfiguration(),
            succeed
        else
            exception::raise_errorf("Can't load Federation Configuration from the file: %", FederationConfigPathName)
        end if.

predicates
    loadIdpMetadata : (string FileName).
clauses
    loadIdpMetadata(FileName) :-
        if Doc = tryLoad(FileName) then
            DocNode = varM::new(convert(iXMLDOMNode, Doc:documentElement)),
            idpEntityDescriptor :=
                \saml_schema_metadata_2_0\saml_schema_metadata_2_0_fromXmlDom::new():fromXmlDomElem_md_entitiesDescriptorType_choice3_entityDescriptor(
                    DocNode)
        else
            exception::raise_errorf("Can't load metadata from the file: %", FileName)
        end if.
        %
        % Unfortunately, Visual Prolog doesn't allow create object by
        % class name (reflection).
        % Thus, we will use predefined classes for endPoints handlers
        %    endPointType =
        %        signon();     --> signOnHandler
        %        logout();     --> logOutHandler
        %        soaplogout(); --> soapLogOutHandler
        %        metadata().   --> metadataHandler
        %

predicates
    checkConfiguration : ().
clauses
    checkConfiguration() :-
        some(StoreName) = fConfig:signingCertificate:storeName,
        some(StoreLocation) = fConfig:signingCertificate:storeLocation,
        log::writef(log::debug, "Open Certificate Store % %", StoreName, StoreLocation),
        Store = x509Store::new(StoreName, StoreLocation),
        some(FindByStr) = fConfig:signingCertificate:x509findType,
        FindBy = x509Store::findTypeFromString(FindByStr),
        FindValue = fConfig:signingCertificate:findValue,
        log::writef(log::debug, "Check Certificate % %", FindBy, FindValue),
        PCertContext = Store:findCertificate(FindBy, FindValue, true),
        log::writef(log::debug, "Certificate Handle %", PCertContext),
        if PCertContext = null then
            exception::raise_definiteUser("Wrong Certificate specification. Certificate Context is NULL")
        end if,
        if some(Server) = saml20Config:serviceProvider:server then
            log::write(log::debug, "Check service provider configuration"),
            Host = webQueryString::parseHost_string(Server, Protocol),
            ParsedServer = string::format("%://%", Protocol, Host),
            log::writef(log::debug, "Server: %", ParsedServer),
            if not("https" = string::toLowerCase(Protocol)) then
                exception::raise_definiteUser("SP protocol must be HTTPS")
            end if,
            Server1 = if string::hasSuffix(Server, "/", Front) then Front else Server end if,
            if not(string::equalIgnoreCase(Server1, ParsedServer)) then
                exception::raise_definiteUser(string::format("Server attribute must be ROOT of the server, but it is %", Server))
            end if
        end if,
        EndPointTypes = setM_redBlack::new(),
        foreach ServiceEndPoint = list::getMember_nd(saml20Config:serviceProvider:serviceEndpoint) do
            if ServiceEndPoint:type = some(EndPointType) then
                EndPointTypes:insert(EndPointType)
            end if
        end foreach,
        if not((EndPointTypes:contains(federationConfig\repository::logout) and EndPointTypes:contains(federationConfig\repository::signon))) then
            exception::raise_definiteUser("Both signon and logout endpoints must be defined")
        end if,
        !.
    checkConfiguration() :-
        exception::raise_definiteUser("Wrong SAML configuration").

clauses
    start(Session, BaseUrl) :-
        % If Base Url is not set in Federation Config,
        % we will use our backend server's URL
        if isErroneous(baseUrl) then
            baseUrl := BaseUrl
        end if,
        % cut last '/' if any
        if string::lastChar(baseUrl, Front, Last) and Last = '/' then
            baseUrl := Front
        end if,
        retractAll(endPoints(_, _, _)),
        requestQueueSAML := httpServerApi\requestQueue::new(),
        urlGroupSAML := httpServerApi\urlGroup::new(Session),
        urlGroupSAML:binding := requestQueueSAML,
        httpUtility::uri(_Scheme, _Server, Url_Path, _Query) = httpUtility::uriParse(baseUrl),
        foreach ServiceEndPoint = list::getMember_nd(saml20Config:serviceProvider:serviceEndpoint) do
            if ServiceEndPoint:type = some(EndPointType) and ServiceEndPoint:localpath = some(LocalPath) then
                EndPointUrl = mkEndpointUrl(LocalPath),
                EndPointSubUrl =
                    string::format("%s%s",
                        cutTailSlash(
                            if '/' <> string::tryFrontChar(Url_Path) then
                                string::concat("/", Url_Path)
                            else
                                Url_Path
                            end if),
                        addTailSlash(LocalPath)),
                if not(endPoints(_, EndPointSubUrl, _)) then
                    log::write(log::info, "\n", EndPointType, " ", EndPointUrl),
                    urlGroupSAML:addUrl(EndPointUrl),
                    createEndPoint(EndPointSubUrl, EndPointType)
                end if
            end if
        end foreach,
        requestQueueSAML:receive(async\executionContext_pool::defaultPool).

facts
    endPoints : (federationConfig\repository::endPointType, string Url, httpServerApi\requestHandler Handler).

predicates
    cutTailSlash : (string) -> string.
    addTailSlash : (string) -> string.

clauses
    cutTailSlash(In) = if string::hasSuffix(In, "/", Front) then Front else In end if.
    addTailSlash(In) = if string::hasSuffix(In, "/", _Front) then In else string::concat(In, "/") end if.

predicates
    mkEndpointUrl : (string LocalPath) -> string URL.
    createEndPoint : (string Url, federationConfig\repository::endPointType EndPointType).

clauses
    createEndPoint(Url, federationConfig\repository::signon) :-
        SignOnHandler = signonHandler::new(),
        SignOnHandler:setFederationConfig(fConfig, saml20Config),
        SignOnHandler:setIdpMetadata(idpEntityDescriptor),
        requestQueueSAML:addRequestHandler(Url, SignOnHandler),
        assert(endPoints(federationConfig\repository::signon, Url, SignOnHandler)).

    createEndPoint(Url, federationConfig\repository::logout) :-
        LogOutHandler = logoutHandler::new(),
        LogOutHandler:setFederationConfig(fConfig, saml20Config),
        LogOutHandler:setIdpMetadata(idpEntityDescriptor),
        requestQueueSAML:addRequestHandler(Url, LogOutHandler),
        assert(endPoints(federationConfig\repository::logout, Url, LogoutHandler)).

    createEndPoint(Url, federationConfig\repository::soaplogout) :-
        LogOutHandler = logoutHandler::new(),
        LogOutHandler:setFederationConfig(fConfig, saml20Config),
        LogOutHandler:setIdpMetadata(idpEntityDescriptor),
        requestQueueSAML:addRequestHandler(Url, LogOutHandler),
        assert(endPoints(federationConfig\repository::soaplogout, Url, LogoutHandler)).

    createEndPoint(Url, federationConfig\repository::metadata) :-
        MetadataHandler = metadataHandler::new(),
        MetadataHandler:setFederationConfig(fConfig, saml20Config),
        requestQueueSAML:addRequestHandler(Url, MetadataHandler),
        assert(endPoints(federationConfig\repository::metadata, Url, MetadataHandler)).

    mkEndpointURL(LocalPath) = URL :-
        Path1 = if '/' <> string::tryLastChar(LocalPath) then string::concat(LocalPath, "/") else LocalPath end if,
        Path2 = if '/' <> string::tryFrontChar(Path1) then string::concat("/", Path1) else Path1 end if,
        httpUtility::uri(Scheme, Server, Path, _Query) = httpUtility::uriParse(baseUrl),
        BasePath = cutTailSlash(Path),
        FullPath = string::replaceAll(string::concatList(["/", BasePath, Path2]), "//", "/"),
        URL = string::concatList([Scheme, Server, FullPath]).

clauses
    getEndPointHandler(EndpointType) = Handler :-
        endPoints(EndpointType, _, Handler),
        !.

    getEndPointHandler(EndpointType) = _Handler :-
        exception::raise_errorf("No handler of this type is registered: %", EndpointType).

clauses
    shutdown() :-
        requestQueueSAML:dispose(),
        urlGroupSAML:dispose().

end implement saml20ServiceProvider
