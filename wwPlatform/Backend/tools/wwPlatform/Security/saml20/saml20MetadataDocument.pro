% Copyright PDC

implement saml20MetadataDocument
    open core, saml_schema_metadata_2_0\md

facts
    saml20Config : federationConfig\sAML20Federation := erroneous.
    fConfig : federationConfig\federation := erroneous.
    entityDescriptor : entityDescriptorType := erroneous.

clauses
    new(FC, Config) :-
        fConfig := FC,
        saml20Config := Config,
        EntityDescriptor = entityDescriptorType::new(),
        EntityDescriptor:entityID := getEntityID(),
        EntityDescriptor:iD := some(string::format("id%", saml20utils::guidToHex(guid::create()))),
        Now = time::now(),
        Week = duration::new(7, 0, 0, 0),
        Now:addDuration(Week),
        EntityDescriptor:validUntil := some(saml20utils::formatDateXML(Now)),
        SPSSODescriptor = createSPSSODescriptor(saml20Config:nameIdFormat),
        SPSSODescriptor:authnRequestsSigned := some(true),
        SPSSODescriptor:wantAssertionsSigned := some(true),
        collectEndPoints(SPSSODescriptor),
        collectAttributes(SPSSODescriptor),
        addKeyDescriptors(SPSSODescriptor),
        EntityDescriptor:seq_choice3 := [saml_schema_metadata_2_0\repository::md_entityDescriptorType_choice3_sPSSODescriptor(SPSSODescriptor)],
        entityDescriptor := EntityDescriptor.

predicates
    getEntityID : () -> string.
    getBaseUri : () -> string.

clauses
    getEntityID() = ID :-
        some(ID) = saml20Config:serviceProvider:id,
        !.

    getEntityID() = _ :-
        exception::raise_error("Entity ID must be specified").

    getBaseUri() = Uri :-
        some(Uri) = saml20Config:serviceProvider:server,
        !.

    getBaseUri() = "".

class predicates
    createSPSSODescriptor : (optional{string} NameIdFormat) -> sPSSODescriptorType.
clauses
    createSPSSODescriptor(some("All")) = SPSSODescriptor :-
        !,
        SPSSODescriptor = sPSSODescriptorType::new(),
        SPSSODescriptor:nameIDFormat :=
            [saml20Constants::nameidFormat_Email, saml20Constants::nameidFormat_Entity, saml20Constants::nameidFormat_Kerberos,
                saml20Constants::nameidFormat_Persistent, saml20Constants::nameidFormat_Transient, saml20Constants::nameidFormat_Unspecified,
                saml20Constants::nameidFormat_Windows, saml20Constants::nameidFormat_X509SubjectName].

    createSPSSODescriptor(some(Format)) = SPSSODescriptor :-
        !,
        SPSSODescriptor = sPSSODescriptorType::new(Format).

    createSPSSODescriptor(_) = SPSSODescriptor :-
        SPSSODescriptor = sPSSODescriptorType::new(saml20Constants::protocol).

predicates
    collectEndPoints : (sPSSODescriptorType Descriptor).
    addEndPoint : (sPSSODescriptorType Descriptor, optional{federationConfig\repository::endpointType} Type, optional{string} LocalPath,
        optional{integer} Index, optional{federationConfig\repository::sAMLBinding} Binding).

class predicates
    getLocation : (string BaseURL, string LocalURL) -> string.
    getBinding : (optional{federationConfig\repository::sAMLBinding}) -> string.

clauses
    collectEndPoints(Descriptor) :-
        foreach EndPoint = list::getMember_nd(saml20Config:serviceProvider:serviceEndpoint) do
            addEndPoint(Descriptor, EndPoint:type, EndPoint:localPath, EndPoint:index, EndPoint:binding)
        end foreach.

    addEndPoint(Descriptor, some(federationConfig\repository::signon), some(LocalPath), some(Index), Binding) :-
        !,
        Location = getLocation(getBaseUri(), LocalPath),
        LoginEndPoint = saml_schema_metadata_2_0\md\indexedEndpointType::new(getBinding(Binding), Location, Index),
        Descriptor:assertionConsumerService := [LoginEndPoint | Descriptor:assertionConsumerService],
        if some(MD) = saml20Config:metadata and some(true) = MD:includeArtifactEndpoints then
            ArtifactSignonEndpoint = saml_schema_metadata_2_0\md\indexedEndpointType::new(saml20Constants::binding_HTTP_SOAP, Location, Index),
            Descriptor:artifactResolutionService := [ArtifactSignonEndpoint | Descriptor:artifactResolutionService]
        end if.

    addEndPoint(Descriptor, some(federationConfig\repository::logout), some(LocalPath), some(Index), _Binding) :-
        !,
        Location = getLocation(getBaseUri(), LocalPath),
        LogoutEndpointPost = saml_schema_metadata_2_0\md\endpointType::new(saml20Constants::binding_HTTP_Post, Location),
        LogoutEndpointPost:responseLocation := some(Location),
        LogoutEndpointRedirect = saml_schema_metadata_2_0\md\endpointType::new(saml20Constants::binding_HTTP_Redirect, Location),
        LogoutEndpointRedirect:responseLocation := some(Location),
        Descriptor:singleLogoutService := [LogoutEndpointPost, LogoutEndpointRedirect | Descriptor:singleLogoutService],
        if some(MD) = saml20Config:metadata and some(true) = MD:includeArtifactEndpoints then
            ArtifactLogoutEndpoint = saml_schema_metadata_2_0\md\indexedEndpointType::new(saml20Constants::binding_HTTP_SOAP, Location, Index),
            Descriptor:artifactResolutionService := [ArtifactLogoutEndpoint | Descriptor:artifactResolutionService]
        end if.

    addEndPoint(Descriptor, some(federationConfig\repository::soaplogout), some(LocalPath), _Index, _Binding) :-
        !,
        Location = getLocation(getBaseUri(), LocalPath),
        LogoutEndpoint = saml_schema_metadata_2_0\md\endpointType::new(saml20Constants::binding_HTTP_Soap, Location),
        LogoutEndpoint:responseLocation := some(Location),
        Descriptor:singleLogoutService := [LogoutEndpoint | Descriptor:singleLogoutService].

    addEndPoint(_Descriptor, _, _, _, _).

    getBinding(some(federationConfig\repository::redirect)) = saml20Constants::binding_HTTP_Redirect :-
        !.

    getBinding(some(federationConfig\repository::artifact)) = saml20Constants::binding_HTTP_Artifact :-
        !.

    getBinding(some(federationConfig\repository::soap)) = saml20Constants::binding_HTTP_Soap :-
        !.

    getBinding(_) = saml20Constants::binding_HTTP_Post.

    getLocation(BaseURL, LocalURL) = URL :-
        NormalBase = if string::hasSuffix(BaseURL, "/", Rest1) then Rest1 else BaseURL end if,
        NormalLocal = if string::hasPrefix(LocalURL, "/", Rest2) then Rest2 else LocalURL end if,
        URL = string::concat(NormalBase, "/", NormalLocal).

constants
    nameformat_basic = "urn:oasis:names:tc:SAML:2.0:attrname-format:basic".

predicates
    collectAttributes : (sPSSODescriptorType Descriptor).
clauses
    collectAttributes(Descriptor) :-
        if some(AttributeList) = saml20Config:requestedAttributes and list::length(AttributeList:att) > 0 then
            Index = list::nth(0, Descriptor:assertionConsumerService):index,
            ServiceName = [saml_schema_metadata_2_0\md\localizedNameType::new("da", "SP")],
            AttrConsumingService = saml_schema_metadata_2_0\md\attributeConsumingServiceType::new(Index),
            AttrConsumingService:serviceName := ServiceName,
            AttrConsumingService:isDefault := some(true),
            foreach Att = list::getMember_nd(AttributeList:att) do
                if some(Name) = Att:name then
                    RequestedAtribute = saml_schema_metadata_2_0\md\requestedAttributeType::new(Name),
                    RequestedAtribute:nameFormat := some(nameformat_basic),
                    RequestedAtribute:isRequired := Att:isRequired,
                    AttrConsumingService:requestedAttribute := [RequestedAtribute | AttrConsumingService:requestedAttribute]
                end if
            end foreach,
            Descriptor:attributeConsumingService := [AttrConsumingService]
        end if.

predicates
    addKeyDescriptors : (sPSSODescriptorType Descriptor).
clauses
    addKeyDescriptors(Decsriptor) :-
        if tuple(_Store, _PCertContext, CertificateData) = getCertificate() then
            CertificateDataB64 = cryptography::base64_encode(CertificateData),
            X509Data = saml_schema_metadata_2_0\xdsig\x509DataType::new(),
            X509Data:seq :=
                [
                    saml_schema_metadata_2_0\repository::xdsig_x509DataType(
                        saml_schema_metadata_2_0\repository::xdsig_x509DataType_choice1_x509Certificate(CertificateDataB64))
                ],
            SigningKey = saml_schema_metadata_2_0\md\keyDescriptorType::new(),
            SigningKey:use := some(saml_schema_metadata_2_0\repository::signing),
            SigningKeyInfo = saml_schema_metadata_2_0\xdsig\keyInfoType::new(),
            SigningKeyInfo:choice := [saml_schema_metadata_2_0\repository::xdsig_keyInfoType_x509Data(X509Data)],
            SigningKey:keyInfo := SigningKeyInfo,
            EncryptionKey = saml_schema_metadata_2_0\md\keyDescriptorType::new(),
            EncryptionKey:use := some(saml_schema_metadata_2_0\repository::encryption),
            EncryptionKeyInfo = saml_schema_metadata_2_0\xdsig\keyInfoType::new(),
            EncryptionKeyInfo:choice := [saml_schema_metadata_2_0\repository::xdsig_keyInfoType_x509Data(X509Data)],
            EncryptionKey:keyInfo := EncryptionKeyInfo,
            Decsriptor:keyDescriptor := [SigningKey, EncryptionKey]
        end if.

predicates
    getCertificate : () -> tuple{x509Store Store, x509api_native::pcert_Context PCertContext, binary Certificate} determ.
clauses
    getCertificate() = tuple(Store, PCertContext, CertificateData) :-
        some(StoreLocation) = fConfig:signingCertificate:storeLocation,
        some(StoreName) = fConfig:signingCertificate:storeName,
        some(FindByStr) = fConfig:signingCertificate:x509findType,
        FindBy = x509Store::findTypeFromString(FindByStr),
        FindValue = fConfig:signingCertificate:findValue,
        Store = x509Store::new(StoreName, StoreLocation),
        PCertContext = Store:findCertificate(FindBy, FindValue, true),
        PCertContext <> null,
        CertificateData = getCertEncoded(PCertContext).

/**********************************************************************
    Create XML document and sign it
**********************************************************************/
clauses
    getXML() = XML :-
        XmlED0 = saml_schema_metadata_2_0\saml_schema_metadata_2_0_toXmlDom::new_md_entityDescriptorType(entityDescriptor):xml,
        C14N = xmlC14n::loadXML(XmlED0),
        CanonicalXMLED = C14N:transform(),
        %CanonicalXMLED = canonicalizeEntityDescriptor(XMLED0),
        if tuple(Store, PCertContext, _CertificateData) = getCertificate() then
            FragmentID = if some(ID) = entityDescriptor:id then ID else "" end if,
            XML = signedXML::signXML(CanonicalXMLED, FragmentID, Store, PCertContext, none)
        else
            XML = CanonicalXMLED
        end if.

/*  I have saved this old code for manual canonicalization for a while ...
    OE: 16-Oct-2015

predicates
    canonicalizeEntityDescriptor : (string Input) -> string CanonicalXml.

clauses
    canonicalizeEntityDescriptor(Input) = CanonicalXml :-
        % remove XML header
        C1 = string::replaceAll(Input, "<?xml version=\"1.0\"?>", ""),
        % trim
        C2 = string::trim(C1),
        % remove all namespaces declaration except of ns1
        C3 = string::replaceAll(C2, " xmlns:ns2=\"http://www.w3.org/2001/XMLSchema-instance\"",""),
        C4 = string::replaceAll(C3, " xmlns:ns3=\"http://www.w3.org/2000/09/xmldsig#\"",""),
        C5 = string::replaceAll(C4, "ns3:",""),
        % expand self-closed tags
        RegExSelfClosing = "<ns1:(\\w+)([^>]*)\\/>",
        RegExExpandSelfClosing = "<ns1:$1$2></ns1:$1>",
        C6 = regEx::replace(C5, RegExSelfClosing, RegExExpandSelfClosing),
        % Add namespace declaration to KeyInfos
        CanonicalXml = string::replaceAll(C6, "<KeyInfo>","<KeyInfo xmlns=\"http://www.w3.org/2000/09/xmldsig#\">").
*/
class predicates
    getCertEncoded : (x509api_native::pcert_Context PCert) -> binary CertEncoded.
clauses
    getCertEncoded(PCertContext) = CertEncoded :-
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(_DWCertEncodingType, PBCertEncoded, CbCertEncoded, _PCertInfo, _HStore),
        CertEncoded = binary::createAtomicFromPointer(PBCertEncoded, uncheckedConvert(byteCount, CbCertEncoded)).

end implement saml20MetadataDocument
