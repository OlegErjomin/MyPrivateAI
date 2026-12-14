% Copyright PDC

implement metadataHandler inherits endPointHandler
    open core, httpServerApi\, http, pfc\log

facts
    authorizer : requestHandler::authorizer := {  :- succeed }.

clauses
    new().

clauses
    handleRequest(Request) :-
        ResponseHeaders = Request:responseHeaders,
        ResponseHeaders:set(header_contentType, "text/xml"),
        % default
        setDefaultResponseHeaders(ResponseHeaders),
        if "OPTIONS" = Request:method then
            Request:response_string_async(nullString)
        elseif "GET" = Request:method then
            MetadataDocument = createMetadataDocument(),
            Request:response_string_async(MetadataDocument)
        else
            log::write(log::error, "Unsupported HTTP Method:", Request:method),
            returnServerError_async(Request, "Metadata Handler. Unsupported HTTP Method",
                string::concatList(["Requested method is ", Request:method, "Supported methods are: OPTIONS, GET"]))
        end if.

predicates
    createMetadataDocument : () -> string MetadataDocumentXML.
clauses
    % Creates the XML document based on federation configuration
    createMetadataDocument() = MetadataDocumentXML :-
        MetadataDocument = saml20MetadataDocument::new(fConfig, saml20Config),
        MetadataDocumentXML = MetadataDocument:getXML().

end implement metadataHandler
