% Copyright PDC

implement signedXML
    open core, binary, pfc\web\xmlSupport2\xmlSupport, saml_schema_metadata_2_0, pfc\log

clauses
    signXML(SourceDocument, ID, CertStore, PCertContext, SHA) = SignedDocument :-
        CertificateData = getCertEncoded(PCertContext),
        CertificateDataB64 = cryptography::base64_encode(CertificateData),
        CanonicalizationMethod = saml_schema_metadata_2_0\xdsig\canonicalizationMethodType::new(xmlEncConstants::xmlDsigExcC14NTransformUrl),
        Reference = saml_schema_metadata_2_0\xdsig\referenceType::new(),
        if ID >< "" then
            Reference:uRI := some(string::concat("#", ID))
            % specific fragment
        else
            Reference:uRI := some("")
            % entire document
        end if,
        CALG = x509Store::getSigningAlgorithm(PCertContext, SHA),
        if crypt_native::calg_sha_256 = CALG then
            SignatureMethod = saml_schema_metadata_2_0\xdsig\signatureMethodType::new(xmlEncConstants::xmlDsigRSASHA256Url),
            Reference:digestMethod := saml_schema_metadata_2_0\xdsig\digestMethodType::new(xmlEncConstants::xmlEncSHA256Url)
        else
            SignatureMethod = saml_schema_metadata_2_0\xdsig\signatureMethodType::new(xmlEncConstants::xmlDsigRSASHA1Url),
            Reference:digestMethod := saml_schema_metadata_2_0\xdsig\digestMethodType::new(xmlEncConstants::xmlDsigSHA1Url)
        end if,
        DocHash = hashDocument(string8::toUtf8(SourceDocument), CALG),
        Reference:digestValue := cryptography::base64_encode(DocHash),
        Reference:transforms :=
            some(
                saml_schema_metadata_2_0\xdsig\transformsType::new(
                    [
                        saml_schema_metadata_2_0\xdsig\transformType::new(xmlEncConstants::xmlDsigEnvelopedSignatureTransformUrl),
                        saml_schema_metadata_2_0\xdsig\transformType::new(xmlEncConstants::xmlDsigExcC14NTransformUrl)
                    ])),
        SignedInfo = saml_schema_metadata_2_0\xdsig\signedInfoType::new(CanonicalizationMethod, SignatureMethod, [Reference]),
        SignedInfoCanonical =
            normalizeCanonical(saml_schema_metadata_2_0\saml_schema_metadata_2_0_toXmlDom::new_xdsig_signedInfoType(SignedInfo):xml,
                "SignedInfo", "http://www.w3.org/2000/09/xmldsig#"),
        SignatureValueCanonical = CertStore:hashAndSignMessage(string8::toUtf8(SignedInfoCanonical), PCertContext, SHA),
        SignatureValueCanonicalB64 = cryptography::base64_encode(SignatureValueCanonical),
        % we want to make it manually to keep C14N canonicalization
        Signature = mkSignatureElement(SignedInfoCanonical, SignatureValueCanonicalB64, CertificateDataB64),
        % insert signature element as first child in the root element
        if Pos = string::search(SourceDocument, "><") then
            string::front(SourceDocument, Pos + 1, Front, Rest),
            SignedDocument = string::concatList(["<?xml version=\"1.0\" encoding=\"utf-8\"?>", string::charToString('\n'), Front, Signature, Rest])
        else
            SignedDocument = SourceDocument
        end if.

class predicates
    getCertEncoded : (x509api_native::pcert_Context PCert) -> binary CertEncoded.
clauses
    getCertEncoded(PCertContext) = CertEncoded :-
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(_DWCertEncodingType, PBCertEncoded, CbCertEncoded, _PCertInfo, _HStore),
        CertEncoded = binary::createAtomicFromPointer(PBCertEncoded, uncheckedConvert(byteCount, CbCertEncoded)).

class predicates
    normalizeCanonical : (string Input, string RootTag, string RootNS) -> string CanonicXml.
clauses
    /* it must look like
<SignedInfo xmlns="http://www.w3.org/2000/09/xmldsig#">
   <CanonicalizationMethod Algorithm="http://www.w3.org/2001/10/xml-exc-c14n#"></CanonicalizationMethod>
   <SignatureMethod Algorithm="http://www.w3.org/2000/09/xmldsig#rsa-sha1"></SignatureMethod>
   <Reference URI="#ida7cc08f24270427aba98ad23eb26c87e">
   <Transforms>
    <Transform Algorithm="http://www.w3.org/2000/09/xmldsig#enveloped-signature"></Transform>
    <Transform Algorithm="http://www.w3.org/2001/10/xml-exc-c14n#"></Transform>
   </Transforms>
   <DigestMethod Algorithm="http://www.w3.org/2000/09/xmldsig#sha1"></DigestMethod>
   <DigestValue>ydfOjvDFPv4tojQxX7wZSX1N5I4=</DigestValue>
   </Reference>
</SignedInfo>
*/
    normalizeCanonical(Input, RootTag, RootNs) = Canonical :-
        % remove XML header
        C1 = string::replaceAll(Input, "<?xml version=\"1.0\"?>", ""),
        % trim
        C2 = string::trim(C1),
        % remove all ns1:
        C3 = string::replaceAll(C2, "ns1:", ""),
        % add namespace to first tag
        RegExRootTag = string::format("<%[^>]*>", RootTag),
        CanonicalRootTag = string::format("<% xmlns=\"%\">", RootTag, RootNs),
        C4 = regEx::replace(C3, RegExRootTag, CanonicalRootTag),
        % expand self-closed tags
        RegExSelfClosing = "<(\\w+)([^>]*)\\/>",
        RegExExpandSelfClosing = "<$1$2></$1>",
        C5 = regEx::replace(C4, RegExSelfClosing, RegExExpandSelfClosing),
        % nrmalize closing bracket
        Canonical = string::replaceAll(C5, " >", ">").

class predicates
    mkSignatureElement : (string SignedInfo, string SignatureValue, string CertificateB64) -> string SignatureElement.
clauses
    mkSignatureElement(SignedInfo, SignatureValue, Certificate) = Signature :-
        Signature =
            string::concatList(
                [
                    "<Signature xmlns=\"http://www.w3.org/2000/09/xmldsig#\">",
                    SignedInfo,
                    "<SignatureValue>",
                    SignatureValue,
                    "</SignatureValue>",
                    "<KeyInfo><X509Data><X509Certificate>",
                    Certificate,
                    "</X509Certificate></X509Data></KeyInfo>" "</Signature>"
                ]).

/******************************************************************************
     Signature and digest verification
******************************************************************************/
class predicates
    getNodeWithTagName : (iXMLDOMNode Node, string TagName) -> iXMLDOMNode Node determ.
    getNodeWithTagNameFromChildList : (iXMLDOMNode Node, integer Index, string TagName) -> iXMLDOMNode Node determ.
    getNodeWithID : (iXMLDOMNode, string ID) -> iXMLDOMNode Node determ.
    getNodeWithIDFromChildList : (iXMLDOMNode, integer Index, string ID) -> iXMLDOMNode Node determ.
    hasIDAttribute : (iXMLDOMNode, integer Index, string ID) determ.

clauses
    verifySignature(XmlDocument, X509Store) :-
        Doc = tryLoadXml(XmlDocument),
        if SignatureNode = getNodeWithTagName(Doc, "Signature") then
            Signature = saml_schema_metadata_2_0\saml_schema_metadata_2_0_fromXmlDom::new():fromXmlDomElem_xdsig_signatureType(SignatureNode),
            [Ref | _] = Signature:signedInfo:reference,
            Ref:uri = some(RefID0),
            string::hasPrefix(RefID0, "#", RefID),
            % get referenced fragment
            SignedFragmentWithSignature = getNodeWithID(Doc, RefID):xml,
            NodeName = SignatureNode:nodeName,
            RegEx = string::format("<%(.)+</%>", NodeName, NodeName),
            SignedFragment = regEx::replace(SignedFragmentWithSignature, RegEx, ""),
            % check signed fragment digest
            C14N = xmlC14N::loadXML(SignedFragment),
            CanonicalSignedFragment = C14N:transform(),
            CanonicalSignedFragmentUTF8 = string8::toUtf8(CanonicalSignedFragment),
            AlgorithmOID = Signature:signedInfo:signatureMethod:algorithm,
            if AlgorithmOID = xmlEncConstants::xmlDsigRSASHA256Url then
                Digest = hashDocument(CanonicalSignedFragmentUTF8, crypt_native::calg_sha_256)
            else
                Digest = hashDocument(CanonicalSignedFragmentUTF8, crypt_native::calg_sha1)
            end if,
            DigestB64 = cryptography::base64_encode(Digest),
            if DigestB64 = Ref:digestValue then
                % check signature
                % load certificate
                X509CertBinM = varM{binary}::new(binary::createAtomic(0)),
                foreach KeyInfoElement = list::getMember_nd(Signature:keyInfo:choice) do
                    if KeyInfoElement = repository::xdsig_keyInfoType_keyValue(_RSA_DSA_Keys) then
                        exception::raise_error("RSA/DSA signing not yet implemented")
                    end if,
                    if KeyInfoElement = repository::xdsig_keyInfoType_x509Data(X509data) then
                        foreach repository::xdsig_x509DataType(X509DataElement) = list::getMember_nd(X509data:seq) do
                            if X509DataElement = repository::xdsig_x509DataType_choice1_x509Certificate(CertB64) then
                                X509CertBinM:value := cryptography::base64_decode(CertB64)
                            else
                                exception::raise_error("Only X509Certificate loading is implemented at the momemnt")
                            end if
                        end foreach
                    end if
                end foreach,
                PcertContext = X509Store:loadCertificate(X509CertBinM:value),
                SignedInfoXML = saml_schema_metadata_2_0\saml_schema_metadata_2_0_toXmlDom::new_xdsig_signedInfoType(Signature:signedInfo):xml,
                C14NS = xmlC14n::loadXML(SignedInfoXML),
                SIC0 = C14NS:transform(),

                SignedInfoCanonical = normalizeCanonical(SIC0,"SignedInfo","http://www.w3.org/2000/09/xmldsig#"),
                SignedInfoCanonicalUTF8 = string8::toUtf8(SignedInfoCanonical),
                /*  Canonical form of signed info
                <SignedInfo xmlns="http://www.w3.org/2000/09/xmldsig#">
                <CanonicalizationMethod Algorithm="http://www.w3.org/2001/10/xml-exc-c14n#"></CanonicalizationMethod>
                <SignatureMethod Algorithm="http://www.w3.org/2000/09/xmldsig#rsa-sha1"></SignatureMethod>
                <Reference URI="#_aaa2298c-2740-4e69-be23-dab1c57234b8">
                <Transforms>
                <Transform Algorithm="http://www.w3.org/2000/09/xmldsig#enveloped-signature"></Transform>
                <Transform Algorithm="http://www.w3.org/2001/10/xml-exc-c14n#"></Transform>
                </Transforms>
                <DigestMethod Algorithm="http://www.w3.org/2000/09/xmldsig#sha1"></DigestMethod>
                <DigestValue>+MzLf0eCvX/6CulYOUr31mV9F34=</DigestValue>
                </Reference>
                </SignedInfo>
                */
                SignatureValue = Signature:signatureValue:value,
                SignatureBin = cryptography::base64_decode(SignatureValue),
                if xmlEncConstants::xmlDsigRSASHA256Url = Signature:signedInfo:signatureMethod:algorithm then
                    SHA = some("SHA-256")
                else
                    SHA = some("SHA-1")
                end if,
                if X509Store:verifySignature(SignatureBin, SignedInfoCanonicalUTF8, PcertContext, SHA) then
                    succeed
                else
                    Error = exception::getLastErrorDescription(exception::getLastError()),
                    log::writef(log::warn, "Signature is invalid %", Error),
                    fail
                end if
            else
                log::write(log::warn, "Referenced Fragment digest doesn't match"),
                fail
            end if
        else
            log::write(log::warn, "There is no signature element in the document"),
            fail
        end if.

    % Get node with specific tagname, regardless of the namespace
    % MSXML has a problem with selecting node in default namespace
    % using XPath queries
    getNodeWithTagName(Node, TagName) = Node :-
        (Node:nodeType = msxml_dom_api_types::node_document or Node:nodeType = msxml_dom_api_types::node_element),
        Node:baseName = TagName,
        !.

    getNodeWithTagName(Node, TagName) = SelectedNode :-
        true = Node:hasChildNodes(),
        SelectedNode = getNodeWithTagNameFromChildList(Node, 0, TagName).

    getNodeWithTagNameFromChildList(Node, Idx, TagName) = SelectedNode :-
        Idx < Node:childNodes:length,
        ChildNode = Node:childNodes:get_Item(Idx),
        ChildNode:nodeType = msxml_dom_api_types::node_element,
        SelectedNode = getNodeWithTagName(ChildNode, TagName),
        !.

    getNodeWithTagNameFromChildList(Node, Idx, TagName) = SelectedNode :-
        Idx < Node:childNodes:length - 1,
        SelectedNode = getNodeWithTagNameFromChildList(Node, Idx + 1, TagName).

    % Get node with specific ID attribute
    getNodeWithID(Node, ID) = Node :-
        Node:nodeType = msxml_dom_api_types::node_element,
        hasIDAttribute(Node, 0, ID),
        !.

    getNodeWithID(Node, ID) = SelectedNode :-
        true = Node:hasChildNodes(),
        SelectedNode = getNodeWithIDFromChildList(Node, 0, ID).

    getNodeWithIDFromChildList(Node, Idx, ID) = SelectedNode :-
        Idx < Node:childNodes:length,
        ChildNode = Node:childNodes:get_Item(Idx),
        SelectedNode = getNodeWithID(ChildNode, ID),
        !.

    getNodeWithIDFromChildList(Node, Idx, ID) = SelectedNode :-
        Idx < Node:childNodes:length - 1,
        SelectedNode = getNodeWithIDFromChildList(Node, Idx + 1, ID).

    hasIDAttribute(Node, Idx, _ID) :-
        Idx = Node:attributes:length,
        !,
        fail.
    hasIDAttribute(Node, Idx, ID) :-
        log::writef(log::debug, "Ids=%, Node length=%", Idx, Node:attributes:length),
        try
            Idx < Node:attributes:length,
            Attr = Node:attributes:get_Item(Idx),
            string::toLowerCase(Attr:nodeName) = "id",
            Attr:nodeValue = comDomains::string(ID),
            !
        catch _ do
            fail
        end try.
    hasIDAttribute(Node, Idx, ID) :-
        hasIDAttribute(Node, Idx + 1, ID).

class predicates
    hashDocument : (string8 Document, crypt_native::alg_id AlgID) -> binary Hash.
clauses
    hashDocument(Document, CALG) = DocHash :-
        if crypt_native::calg_sha_256 = CALG then
            Provider = crypt_api::cryptAcquireContext(nullString, nullString, crypt_native::prov_rsa_aes, crypt_native::crypt_verifycontext),
            try
                Buffer = convert(pointer, Document),
                Len = string8::length(Document) * sizeOfDomain(char8),
                Hash = crypt_api::cryptCreateHash(Provider, crypt_native::calg_sha_256, nullHandle),
                try
                    crypt_api::cryptHashData(Hash, Buffer, Len),
                    DocHash = crypt_api::getHashValue(Hash)
                finally
                    crypt_api::cryptDestroyHash(Hash)
                end try
            finally
                crypt_api::cryptReleaseContext(Provider)
            end try
        else
            DocHash = cryptography::sha1(mkBinary(Document))
        end if.

end implement signedXML
