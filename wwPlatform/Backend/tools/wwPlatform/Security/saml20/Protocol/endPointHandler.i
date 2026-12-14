% Copyright PDC

interface endPointHandler
    % supports requestQueue
    open core, httpServerApi

properties
    fConfig : federationConfig\federation.
    saml20Config : federationConfig\sAML20Federation.
    idpMetadata : \saml_schema_metadata_2_0\md\entityDescriptorType.

predicates
    setFederationConfig : (federationConfig\federation, federationConfig\saml20Federation).
    setIdpMetadata : (\saml_schema_metadata_2_0\md\entityDescriptorType Metadata).

properties
    redirectUrl : optional{string}.

predicates
    doRedirect_async : (request HttpRequest, string Query) suspending.

predicates
    returnNotFound_async : (request Request, string Message) suspending.
    returnServerError_async : (request Request, string Header, string Message) suspending.
    returnOK_async : (request Request) suspending.

predicates
    retrieveIDP : (httpRequest Request) -> federationConfig\iDPEndPoint IDP determ.
    determineIDPConfig : (\federationConfig\repository::samlBinding B, optional{federationConfig\iDPEndPointElement} Configured,
        \saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3* IdpSSOList) -> federationConfig\iDPEndPointElement Destination.

predicates
    sendRequest : (httpRequest Request, federationConfig\iDPEndPointElement Destination, string XMLRequest, string FragmentID).
    sendNewRequest : (federationConfig\iDPEndPointElement Destination, string XMLRequest, string FragmentID).
    makeRequestBody : (federationConfig\iDPEndPointElement Destination, string XMLRequest, string FragmentID) -> string Body.
    setDefaultResponseHeaders : (http::headers Headers).

end interface endPointHandler
