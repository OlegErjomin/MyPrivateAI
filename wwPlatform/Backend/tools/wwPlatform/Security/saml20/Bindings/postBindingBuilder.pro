% Copyright PDC

implement postBindingBuilder
    open core

facts
    request : string := "".
    response : string := "".
    relayState : string := "".
    referenceID : string := "".
    actionURL : string := "".

facts
    storeLocation : string := "".
    storeName : string := "".
    certFindBy : x509store::findType := x509store::findByThumbprint.
    certFindValue : string := "".
    sha : optional{string} := core::none.

clauses
    setSigningCertificate(StoreLocation, StoreName, FindBy, FindValue, SHA) :-
        storeLocation := StoreLocation,
        storeName := StoreName,
        certFindBy := FindBy,
        certFindValue := FindValue,
        sha := SHA.

clauses
    getRequestBody() = RequestBody :-
        if not(string::isWhiteSpace(request)) then
            Message = request,
            FormFieldName = bindingConstants::samlRequest
        elseif not(string::isWhiteSpace(response)) then
            Message = response,
            FormFieldName = bindingConstants::samlResponse
        else
            exception::raise_error("Request or Response property MUST be set.")
        end if,
        CanonicalRequest = canonicalizeXML(Message),
        SignedXML =
            if tuple(CertStore, PCertContext) = getCertificate() then
                stripXmlHeader(signedXML::signXML(CanonicalRequest, referenceID, CertStore, PCertContext, sha))
            else
                CanonicalRequest
            end if,
        % envelope in the Form/action
        RequestBody = mkPostForm(SignedXML, FormFieldName).

predicates
    getCertificate : () -> tuple{x509Store Store, x509api_native::pcert_Context PCertContext} determ.
clauses
    getCertificate() = tuple(Store, PCertContext) :-
        Store = x509Store::new(storeName, storeLocation),
        PCertContext = Store:findCertificate(certFindBy, certFindValue, true),
        PCertContext <> null.

class predicates
    stripXmlHeader : (string) -> string.
    canonicalizeXML : (string Input) -> string Output.

clauses
    canonicalizeXML(Input) = C14N:transform() :-
        C14N = xmlC14n::loadXML(Input).

    stripXmlHeader(Input) = string::trim(regex::replace(Input, "<\\?xml.*?\\?>", "")).

predicates
    mkPostForm : (string Message, string FormField) -> string Form.
clauses
    mkPostForm(Message, FormField) = Form :-
        MessageUTF8 = string8::toUtf8(Message),
        M64 = cryptography::base64_encode(binary::mkBinary(MessageUTF8)),
        Form =
            string::concatList(
                [
                    "<html><head><title>PDC SAML Working...</title></head><body>",
                    "<form method=\"POST\" name=\"hiddenform\" action=\"",
                    actionURL,
                    "\">",
                    "<input type=\"hidden\" name=\"",
                    FormField,
                    "\" value=\"",
                    M64,
                    "\" />",
                    "<noscript>",
                    "<p>Script is disabled. Click Submit to continue.</p>",
                    "<input type=\"submit\" value=\"Submit\" />",
                    "</noscript>" "</form>",
                    "<script language=\"javascript\">window.setTimeout('document.forms[0].submit()', 0);</script>",
                    "</body></html>"
                ]).

end implement postBindingBuilder
