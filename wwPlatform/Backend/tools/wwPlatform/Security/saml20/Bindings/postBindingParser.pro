% Copyright PDC

implement postBindingParser
    open core, pfc\web\xmlSupport2\xmlSupport, saml_schema_protocol_2_0, pfc\log

facts
    response : string := "".

facts
    storeLocation : string := "".
    storeName : string := "".
    %sha: optional{string} := core::none.

clauses
    setSigningCertificate(StoreLocation, StoreName, _FindBy, _FindValue, _SHA) :-
        storeLocation := StoreLocation,
        storeName := StoreName.
        %sha := SHA.

clauses
    processAssertions(VerifySignature) = Assertions :-
        ResponseUTF8 = binary::fromBinary(cryptography::base64_decode(response)),
        Response = sanitizeXml(string8::fromUtf8(ResponseUTF8), ":Response>"),
        if XmlDoc = tryLoadXML(Response) then
            ResponseObject = saml_schema_protocol_2_0_fromXmlDom::new():fromXmlDomElem_samlp_responseType(XmlDoc:documentElement),
            checkStatus(ResponseObject:status),
            Assertions = getAssertions(Response, ResponseObject, VerifySignature),
            AssertionDumpList =
                [ A ||
                    Key = Assertions:getKey_nd(),
                    A = string::format("%=%", Key, Assertions:get_default(Key, ["<undefined>"]))
                ],
            log::write(log::debug, "Assertions:", string::concatWithDelimiter(AssertionDumpList, "\n"))
        else
            log::write(log::error, "Can't parse SAML AssertionConsumer Response", "\n\n", Response),
            fail
        end if.

    processLogout() = Assertions :-
        ResponseUTF8 = binary::fromBinary(cryptography::base64_decode(response)),
        Response = sanitizeXml(string8::fromUtf8(ResponseUTF8), ":LogoutResponse>"),
        if XmlDoc = tryLoadXML(Response) then
            X509Store = x509Store::new(storeName, storeLocation),
            if signedXML::verifySignature(Response, X509Store) then
                ResponseObject = saml_schema_protocol_2_0_fromXmlDom::new():fromXmlDomElem_samlp_statusResponseType(XmlDoc:documentElement),
                Assertions = getInResponseAssertion(ResponseObject),
                AssertionDumpList =
                    [ A ||
                        Key = Assertions:getKey_nd(),
                        A = string::format("%=%", Key, Assertions:get_default(Key, ["<undefined>"]))
                    ],
                log::write(log::debug, "Logout Assertions:", string::concatWithDelimiter(AssertionDumpList, "\n"))
                %checkStatus (ResponseObject:status)
            else
                log::write(log::debug, "SAML Logout Response Signature is invalid"),
                fail
            end if
        else
            log::write(log::error, "Can't parse SAML Logout Response", "\n\n", Response),
            fail
        end if.

class predicates
    sanitizeXML : (string In, string EndTag) -> string Out determ.
clauses
    % for some unknown reason the Resonse can end with additional character,
    % for example </samlp:Response>C
    % This throwns an exception during XML parsing
    sanitizeXml(In, EndTag) = In :-
        string::hasSuffix(In, EndTag),
        !.

    sanitizeXml(In, EndTag) = Out :-
        Pos = string::search(In, EndTag),
        Out = string::concat(string::subString(In, 0, Pos), EndTag).

predicates
    validateSignature : (string XmlDocument, \saml_schema_protocol_2_0\saml\assertionType Assertion) determ.

class predicates
    isSigned : (\saml_schema_protocol_2_0\saml\assertionType Assertion) determ.
    checkStatus : (\saml_schema_protocol_2_0\samlp\statusType Status) determ.

clauses
    % FED-02. A catch-all second clause used to follow, so an assertion carrying no <Signature> at all
    % satisfied validateSignature and was accepted. Only assertions that were signed were ever checked,
    % which is the opposite of what a signature control is for: a forger simply omits the element.
    % An unsigned assertion must now fail here, and the caller turns that into "Invalid Signature".
    validateSignature(XmlDocument, Assertions) :-
        isSigned(Assertions),
        !,
        X509Store = x509Store::new(storeName, storeLocation),
        signedXML::verifySignature(XmlDocument, X509Store).

    isSigned(Assertion) :-
        some(_Signature) = Assertion:signature.

    checkStatus(Status) :-
        Status:statusCode = some(StatusCode),
        StatusCode:value = "urn:oasis:names:tc:SAML:2.0:status:Success",
        !.

    checkStatus(Status) :-
        Status:statusCode = some(StatusCode),
        log::writef(log::error, "SAML Responce status: %", StatusCode:value),
        fail.

predicates
    getAssertions : (string SourceDocument, samlp\responseType ResponseObject, optional{boolean} VerifySignature) -> mapM{string, string*}.

class predicates
    getInResponseAssertion : (samlp\statusResponseType ResponseObject) -> mapM{string, string*}.
clauses
    getAssertions(SourceDocument, ResponseObject, VerifySignature) = Assertions :-
        Assertions = mapM_redBlack{string, string*}::new(),
        if some(InresonseTo) = ResponseObject:inResponseTo then
            Assertions:set("inResponseTo", [InresonseTo]),
            log::write(log::debug, "InResponce:", InresonseTo)
        end if,
        % loop through list of assertion group
        foreach Elem = list::getMember_nd(ResponseObject:choice) do
            if repository::samlp_responseType_assertion(AssertionElem) = Elem then
                % FED-02. This used to require an explicit some(true) to verify at all. The config
                % default is none (federationConfig\Federation.pro - autogenerated, so the default
                % cannot be changed there without being lost on the next regeneration), so any
                % deployment that simply omitted <verifySignature> accepted every assertion unchecked.
                % Verification is now the default and must be switched off deliberately.
                if some(false) = VerifySignature then
                    log::write(log::warn, "SAML assertion signature verification is DISABLED by federation config (verifySignature=false)"),
                    parseAssertions(AssertionElem, Assertions)
                elseif validateSignature(SourceDocument, AssertionElem) then
                    parseAssertions(AssertionElem, Assertions)
                else
                    exception::raise_error("Invalid Signature")
                end if
            elseif repository::samlp_responseType_encryptedAssertion(EncryptedAssertion) = Elem then
                EncryptedData = EncryptedAssertion:encryptedData,
                EncryptionAlgorithm = getEncryptionMethod(EncryptedData),
                EncryptionKey = getKeyInfo(EncryptedData),
                CipherData = getCipherValue(EncryptedData),
                DecryptedAssertions = decryptCipherValue(EncryptionAlgorithm, EncryptionKey, CipherData),
                DecryptedAssertionsUTF8 = uncheckedConvert(string8, convert(pointer, DecryptedAssertions)),
                log::write(log::debug, "Decripted Asertions:", DecryptedAssertionsUTF8),
                DecryptedAssertionsUTF16 = string8::fromUtf8(DecryptedAssertionsUTF8),
                if FragmentXML = tryLoadXML(DecryptedAssertionsUTF16) then
                    FragmentVar = varM::new(FragmentXML:firstChild),
                    if repository::samlp_responseType_assertion(AssertionElem) =
                            saml_schema_protocol_2_0_fromXmlDom::new():fromXmlDomChoice_samlp_responseType_assertion(FragmentVar)
                    then
                        % FED-02, same default as the plain-assertion branch above. Encryption is not
                        % authentication: a decrypted assertion still needs its signature checked.
                        if some(false) = VerifySignature then
                            log::write(log::warn,
                                "SAML encrypted-assertion signature verification is DISABLED by federation config (verifySignature=false)"),
                            parseAssertions(AssertionElem, Assertions)
                        elseif validateSignature(DecryptedAssertionsUTF16, AssertionElem) then
                            parseAssertions(AssertionElem, Assertions)
                        else
                            exception::raise_error("Invalid Signature")
                        end if
                    end if
                end if
            end if
        end foreach.

    getInResponseAssertion(ResponseObject) = Assertions :-
        Assertions = mapM_redBlack{string, string*}::new(),
        if some(InresonseTo) = ResponseObject:inResponseTo then
            Assertions:set("inResponseTo", [InresonseTo])
        end if.

class predicates
    parseAssertions : (\saml_schema_protocol_2_0\saml\assertionType Assertion, mapM{string, string*} Assertions).
clauses
    parseAssertions(Assertion, Assertions) :-
        if some(Subject) = Assertion:subject and Subject:choice = repository::saml_subjectType_seq1(SC1, _Confirmation) and
            SC1 = repository::saml_subjectType_seq1_choice1_nameID(NameID)
        then
            Format = if some(NameIDFormat) = NameID:format then NameIDFormat else "urn:oasis:names:tc:SAML:2.0:nameid-format:transient" end if,
            Assertions:set("NameID", [Format, NameID:value])
        end if,
        foreach AttributeOrAuthStatement = list::getMember_nd(Assertion:seq_choice6) do
            if AttributeOrAuthStatement = repository::saml_assertionType_choice6_authnStatement(AuthnStatement) then
                if AuthnStatement:sessionIndex = some(SessionID) then
                    Assertions:set("SessionID", [SessionID])
                end if
            end if,
            if AttributeOrAuthStatement = repository::saml_assertionType_choice6_attributeStatement(AttrStatement) then
                % loop through attributes
                AttributeGroupList = AttrStatement:choice,
                foreach repository::saml_attributeStatementType_attribute(AttributeList) = list::getMember_nd(AttributeGroupList) do
                    foreach Attribute = list::getMember_nd(AttributeList) do
                        AttributeValueList = [ AttributeValue || nillable(_NillState, AttributeValue) = list::getMember_nd(Attribute:attributeValue) ],
                        Assertions:set(Attribute:name, AttributeValueList)
                    end foreach
                end foreach
            end if
        end foreach.

class predicates
    getEncryptionMethod : (\saml_schema_protocol_2_0\xenc\encryptedDataType ED) -> string.
    getEncryptionMethod : (\saml_schema_protocol_2_0\xenc\encryptedKeyType ED) -> string.
    getKeyInfo : (\saml_schema_protocol_2_0\xenc\encryptedDataType ED) -> repository::xdsig_keyInfoType_choice KeyInfo.
    getKeyInfo : (\saml_schema_protocol_2_0\xenc\encryptedKeyType ED) -> repository::xdsig_keyInfoType_choice KeyInfo.
    getCiphervalue : (\saml_schema_protocol_2_0\xenc\encryptedDataType ED) -> binary CipherValue.
    getCiphervalue : (\saml_schema_protocol_2_0\xenc\encryptedKeyType ED) -> binary CipherValue.

clauses
    getEncryptionMethod(ED) = Method :-
        if some(EncMethod) = ED:encryptionMethod then
            Method = EncMethod:algorithm
        else
            exception::raise_error("getEncryptionMethod: method not specified")
        end if.

    getKeyInfo(ED) = Key :-
        some(KeyInfo) = ED:keyInfo,
        % we accept only first option on a choise
        KeyInfo:choice = [Key | _],
        !.

    getKeyInfo(_ED) = _Key :-
        exception::raise_error("Cant get encryption key").

    getCipherValue(ED) = CipherValue :-
        CipherData = ED:cipherData,
        repository::xenc_cipherDataType_cipherValue(CVB64) = CipherData:choice,
        !,
        CipherValue = cryptography::base64_decode(CVB64).

    getCipherValue(_) = _ :-
        exception::raise_error("I don't know what to do with CipherValueRefernce").

predicates
    decryptCipherValue : (string Algorithm, repository::xdsig_keyInfoType_choice KeyInfo, binary CipherValue) -> binary DecryptedValue.

class predicates
    getCertificate : (x509Store Store, repository::xdsig_x509DataType_choice1 CertSpec) -> x509api_native::pcert_Context CertContext.
clauses
    decryptCipherValue(xmlEncConstants::xmlEncRSAOAEPUrl, KeyInfo, CipherValue) = Decrypted :-
        % expect X.509 certificate to use to decrypt cipher
        KeyInfo = repository::xdsig_keyInfoType_x509Data(X509Data),
        X509Store = x509Store::new(storeName, storeLocation),
        [repository::xdsig_x509DataType(X509DataElement) | _] = X509data:seq,
        PcertContext = getCertificate(X509Store, X509DataElement),
        Decrypted = X509Store:decryptRSA(CipherValue, PcertContext),
        !.

    decryptCipherValue(xmlEncConstants::xmlEncRSA15Url, KeyInfo, CipherValue) = Decrypted :-
        % expect X.509 certificate to use to decrypt cipher
        KeyInfo = repository::xdsig_keyInfoType_x509Data(X509Data),
        X509Store = x509Store::new(storeName, storeLocation),
        [repository::xdsig_x509DataType(X509DataElement) | _] = X509data:seq,
        PcertContext = getCertificate(X509Store, X509DataElement),
        Decrypted = X509Store:decryptRSA(CipherValue, PcertContext),
        !.

    decryptCipherValue(xmlEncConstants::xmlEncAES256Url, KeyInfo, CipherValue) = Decrypted :-
        % expected clear or encrypted key
        if KeyInfo = repository::xdsig_keyInfoType_encryptedKey(EncriptedKey) and [FirstKey | _] = EncriptedKey then
            Algorithm = getEncryptionMethod(FirstKey),
            EncryptionKey = getKeyInfo(FirstKey),
            CipherData = getCipherValue(FirstKey),
            DecryptedKey = decryptCipherValue(Algorithm, EncryptionKey, CipherData),
            X509Store = x509Store::new(storeName, storeLocation),
            Decrypted = X509Store:decryptAES(CipherValue, DecryptedKey, crypt_native::calg_aes_256)
        elseif KeyInfo = repository::xdsig_keyInfoType_keyValue(_KeyValue) then
            exception::raise_error("RSA/DSA key values are not supported")
        else
            exception::raise_error("Only encrypted key values are supported")
        end if,
        !.

    decryptCipherValue(Algorithm, _KeyInfo, _CipherValue) = _Decrypted :-
        exception::raise_error("DecriptCipherValue: this algorithm is not implemented ", Algorithm).

    getCertificate(X509Store, repository::xdsig_x509DataType_choice1_x509Certificate(CertB64)) = PcertContext :-
        % load certificate from inline data
        X509CertBin = cryptography::base64_decode(CertB64),
        PcertContext = X509Store:loadCertificate(X509CertBin),
        !.

    getCertificate(X509Store, repository::xdsig_x509DataType_choice1_x509IssuerSerial(SerialSpec)) = PcertContext :-
        _IssuerName = SerialSpec:x509IssuerName,
        SerialNumber = SerialSpec:x509SerialNumber,
        PcertContext = X509Store:findCertificate(x509Store::findBySerialNumber, SerialNumber, false),
        !.

    getCertificate(_X509Store, _) = _PcertContext :-
        exception::raise_error("Not implemented certificate retrieval type").

/*
xdsig_keyInfoType_keyName(string String);
        xdsig_keyInfoType_keyValue(\saml_schema_protocol_2_0\xdsig\keyValueType KeyValueType);
        xdsig_keyInfoType_retrievalMethod(\saml_schema_protocol_2_0\xdsig\retrievalMethodType RetrievalMethodType);
        xdsig_keyInfoType_x509Data(\saml_schema_protocol_2_0\xdsig\x509DataType X509DataType);
        xdsig_keyInfoType_pGPData(\saml_schema_protocol_2_0\xdsig\pGPDataType PGPDataType);
        xdsig_keyInfoType_sPKIData(\saml_schema_protocol_2_0\xdsig\sPKIDataType SPKIDataType);
        xdsig_keyInfoType_mgmtData(string String);
        xdsig_keyInfoType_encryptedKey(\saml_schema_protocol_2_0\xenc\encryptedKeyType* EncryptedKeyType);
        xdsig_keyInfoType_tany(string String).
*/
end implement postBindingParser
