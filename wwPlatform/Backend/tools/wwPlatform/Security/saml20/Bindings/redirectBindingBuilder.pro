% Copyright PDC
%
%TODO -- implement signing

implement redirectBindingBuilder
    open core, wwPlatform

facts
    request : string := "".
    response : string := "".
    relayState : string := "".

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
    toQuery() = Result :-
        OutStream = outputStream_string::new(),
        addMessageParameter(OutStream),
        addRelayState(OutStream),
        addSignature(OutStream),
        OutStream:flush(),
        Result = OutStream:getString().

%constants
%    szOID_RSA_SHA256RSA = "1.2.840.113549.1.1.11".
%    szOID_RSA_SHA1RSA = "1.2.840.113549.1.1.5".
predicates
    addMessageParameter : (outputStream_string S).
    addRelayState : (outputStream_string S).
    isRequestAndResponseEmpty : () determ.

predicates
    addSignature : (outputStream_string S).
%class predicates
%    getXMLDsigNS : (x509api_native::crypt_AlgorithmIdentifier AlgID) -> string.
clauses
    addSignature(Stream) :-
        Store = x509Store::new(storeName, storeLocation),
        PCertContext = Store:findCertificate(certFindBy, certFindValue, true),
        AlgID = x509Store::getSigningAlgorithm(PCertContext, sha),
        XmlDdsigNS = if AlgID = crypt_native::calg_sha_256 then xmlEncConstants::xmlDsigRSASHA256Url else xmlEncConstants::xmlDsigRSASHA1Url end if,
        Stream:writef("&%=%", bindingConstants::sigAlg, httpUtility::urlEncode(XmlDdsigNS)),
        MessageToSign = Stream:getString(),
        MessageUtf8 = string8::toUtf8(MessageToSign),
        SignedMessage = Store:hashAndSignMessage(MessageUtf8, PCertContext, sha),
        SignedMessage_B64 = cryptography::base64_encode(SignedMessage),
        Stream:writef("&%=%", bindingConstants::signature, httpUtility::urlEncode(SignedMessage_B64)).

    % Get XML digital signature identigier,
    % Only RSA or DSA are allowed
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigRSASHA1Url :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.3.14.3.2.29", _),
%        !.
%
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigRSASHA256Url :-
%        string::hasPrefix(string8::mapToString(ObjID), szOID_RSA_SHA256RSA, _),
%        !.
%
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigRSASHA1Url :-
%        string::hasPrefix(string8::mapToString(ObjID), szOID_RSA_SHA1RSA, _),
%        !.
%
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigRSASHA1Url :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.2.840.113549.", _),
%        !.
%
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigDSAUrl :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.3.14.3.2.27", _),
%        !.
%
%    getXMLDsigNS(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) = xmlEncConstants::xmlDsigDSAUrl :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.2.840.10045.", _),
%        !.
%
%    getXMLDsigNS(_) = _ :-
%        exception::raise_error("Signing key must be an instance of either RSACryptoServiceProvider or DSA.").
    addRelayState(Stream) :-
        if not(string::isWhiteSpace(relayState)) then
            Stream:writef("&%=%", bindingConstants::relayState, relayState)
        end if.

clauses
    addMessageParameter(Stream) :-
        if isRequestAndResponseEmpty() then
        end if,
        if not(string::isWhiteSpace(request)) then
            Stream:writef("%=", bindingConstants::samlRequest),
            Value = request
        elseif not(string::isWhiteSpace(response)) then
            Stream:writef("%=", bindingConstants::samlResponse),
            Value = response
        else
            exception::raise_error("Request or Response property MUST be set.")
        end if,
        ValueUTF8 = string8::toUtf8(Value),
        ValueBinLen = string8::length(ValueUTF8) * sizeOfDomain(char8),
        ValueUTF8_Bin = binary::createAtomicFromPointer(uncheckedConvert(pointer, ValueUTF8), ValueBinLen),
        ValueCompressed = saml20utils::deflate(ValueUTF8_Bin),
        ValueB64_1 = cryptography::base64_encode(ValueCompressed),
        ValueB64_2 = httpUtility::urlEncode(ValueB64_1),
        Stream:write(ValueB64_2).

    isRequestAndResponseEmpty() :-
        string::isWhiteSpace(request),
        string::isWhiteSpace(response).

end implement redirectBindingBuilder
