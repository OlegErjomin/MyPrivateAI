% Copyright PDC

implement x509Store
    open core, wwPlatform, pfc\log

facts
    storeName : string := "".
    storeLocation : string := "".

facts
    storeHandle : handle := nullHandle.

clauses
    new(StoreName, StoreLocation) :-
        storeName := StoreName,
        storeLocation := StoreLocation,
        openStore().

    finalize() :-
        if not(storeHandle = nullHandle) then
            _ = x509api_native::certCloseStore(storeHandle, 0)
        end if.

clauses
    openStore() :-
        Location = locationFromString(storeLocation),
        Flags = Location ++ x509api_native::cert_store_readonly_flag ++ x509api_native::cert_store_open_existing_flag,
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        %SystemStoreProvider = string::charToString(string::getCharFromValue(10)),
        %Str8 = string8::toASCII(storeName),
        storeHandle :=
            x509api_native::certOpenStore(string8::toASCII("System"), MyCertEncodingType, nullHandle, Flags, uncheckedConvert(pointer, storeName)).

    openStore(StoreName, StoreLocation) :-
        storeName := StoreName,
        storeLocation := StoreLocation,
        openStore().

class predicates
    locationFromString : (string) -> unsigned.
clauses
    locationFromString("LocalMachine") = x509api_native::cert_system_store_local_machine :-
        !.
    locationFromString(_) = 0.

clauses
    findCertificate(FindBy, Value, _ValidOnly) = PFINDContext :-
        % all encodings supported by Windows
        ValueClean0 = string::trim(string::replaceAll(Value, " ", "")),
        ValueClean = string::replaceAll(ValueClean0, "\u200E", ""),
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        FindType = findTypeToNativeFlag(FindBy),
        PBlob = memory::allocHeap(sizeOfDomain(x509api_native::crypt_BLOB)),
        if FindBy = findByThumbprint then
            ThumbprintBin = convertHexStringToBinary(ValueClean),
            DataPtr = convert(pointer, ThumbprintBin),
            % convertStringToByteArray(ValueClean),
            DataLen = binary::getSize(ThumbprintBin),
            %string::length(ValueClean) div 2,
            memory::setPointer(memory::pointerAdd(PBlob, sizeOfDomain(unsigned)), DataPtr),
            memory::setByteCount(PBlob, DataLen),
            log::writef(log::debug, "Try to find certificate %", ThumbprintBin),
            PFINDContext =
                x509api_native::certFindCertificateInStore(storeHandle, MyCertEncodingType, 0,
                    % no find flags
                    FindType, PBlob, null),
            log::writef(log::debug, "Certificate %", PFINDContext)
        elseif FindBy = findBySerialNumber then
            BigInt = bigInteger::new(Value),
            SerialBytes = BigInt:getBytes(),
            PFirstContext =
                x509api_native::certFindCertificateInStore(storeHandle, MyCertEncodingType, 0, x509api_native::cert_find_any,
                    convert(pointer, SerialBytes), null),
            PFINDContext = tryMatchSerialNumber(SerialBytes, PFirstContext)
        else
            exception::raise_error("x509store::findcertificate. Only Thumbrint and Serial Numbers can be used as search argument")
        end if.

predicates
    tryMatchSerialNumber : (binary SerialBytes, x509api_native::pcert_Context Context) -> x509api_native::pcert_Context Found.
clauses
    tryMatchSerialNumber(_SerialBytes, null) = null :-
        !.

    tryMatchSerialNumber(SerialBytes, PContext) = PContext :-
        x509api_native::cert_Context(_EncodingType, _PBEncoded, _CbEncoded, PCertInfo, _StoreHandle) =
            uncheckedConvert(x509api_native::cert_Context, PContext),
        x509api_native::cert_Info(_, SerialNumberBLOB, _, _IssuerNameBLOB, _, _, _, _, _, _, _, _) =
            uncheckedConvert(x509api_native::cert_Info, PCertInfo),
        SerialNumberBLOB = x509api_native::crypt_BLOB(CbData, PData),
        CertSerial = binary::createAtomicFromPointer(PData, CbData),
        CertSerial = SerialBytes,
        !.

    tryMatchSerialNumber(SerialBytes, PContext) = FoundContext :-
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        NextContext =
            x509api_native::certFindCertificateInStore(storeHandle, MyCertEncodingType, 0, x509api_native::cert_find_any,
                convert(pointer, SerialBytes), PContext),
        FoundContext = tryMatchSerialNumber(SerialBytes, NextContext).

class predicates
    convertHexStringToBinary : (string) -> binary.
    toCharPairs : (string Input, string* Buff) -> string* CharPairs.

clauses
    convertHexStringToBinary(HexStr) = Bin :-
        CharPairsList = toCharPairs(HexStr, []),
        BinStr0 = string::concatWithDelimiter(CharPairsList, ","),
        BinStr = string::format("$[%]", BinStr0),
        Bin = toTerm(BinStr).

    toCharPairs(In, Buff) = Buff :-
        0 = string::length(In),
        !.

    toCharPairs(In, Buff) = Out :-
        1 = string::length(In),
        !,
        Out = list::append(Buff, [In]).

    toCharPairs(In, Buff) = Out :-
        string::front(In, 2, Pair, Rest),
        Next = list::append(Buff, [Pair]),
        Out = toCharPairs(Rest, Next).

clauses
    signMessage(Message, PCertContext) = SignedData :-
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        HanshAlhorithmIdentifier = getSigningAlgorithmIdentifier(PCertContext),
        % Initialize the signing structure
        SignParameters =
            x509api_native::crypt_SignMessageParameters(sizeOfDomain(x509api_native::crypt_SignMessageParameters), MyCertEncodingType, PCertContext,
                HanshAlhorithmIdentifier, null, 1, memory::mk_pPointer(PCertContext), 0, null, 0, null, 0, null, 0, 0),
        % Init Buffers
        %
        % Calculate the size of message. To include the
        % terminating null character, the length is one more byte
        % than the length returned by the strlen function.
        CbMessage = (string8::length(Message) + 1) * sizeOfDomain(char8),
        MessageArray = memory::allocHeap(sizeOfDomain(pointer)),
        memory::setPointer(MessageArray, uncheckedConvert(pointer, Message)),
        MessageSizeArray = memory::allocHeap(sizeOfDomain(unsigned)),
        memory::setUnsigned(MessageSizeArray, CbMessage),
        PCbSignedMessageBlob = memory::allocHeap(sizeOfDomain(unsigned)),
        % First, get the size of the signed BLOB.
        if b_true =
                x509api_native::cryptSignMessage(uncheckedConvert(pointer, SignParameters), b_false, 1, MessageArray, MessageSizeArray, null,
                    PCbSignedMessageBlob)
        then
            % Allocate memory for the signed BLOB.
            CbSignedMessageBlob = uncheckedConvert(byteCount, memory::getUnsigned(PCbSignedMessageBlob)),
            PSignedMessageBlob = memory::allocHeap(CbSignedMessageBlob),
            if b_true =
                    x509api_native::cryptSignMessage(uncheckedConvert(pointer, SignParameters), b_false, 1, MessageArray, MessageSizeArray,
                        PSignedMessageBlob, PCbSignedMessageBlob)
            then
                SignedData = binary::createAtomicFromPointer(PSignedMessageBlob, CbSignedMessageBlob)
            else
                exception::raise_nativeCallException("Error getting signed BLOB", exception::getLastError(), [])
            end if
        else
            exception::raise_nativeCallException("Getting signed BLOB size failed", exception::getLastError(), [])
        end if.

clauses
    signData(Data, PCertContext) = SignedData :-
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        HanshAlhorithmIdentifier = getSigningAlgorithmIdentifier(PCertContext),
        % Initialize the signing structure
        SignParameters =
            x509api_native::crypt_SignMessageParameters(sizeOfDomain(x509api_native::crypt_SignMessageParameters), MyCertEncodingType, PCertContext,
                HanshAlhorithmIdentifier, null, 1, memory::mk_pPointer(PCertContext), 0, null, 0, null, 0, null, 0, 0),
        % Init Buffers
        %
        % Calculate the size of message. To include the
        % terminating null character, the length is one more byte
        % than the length returned by the strlen function.
        CbMessage = binary::getSize(Data),
        MessageArray = memory::allocHeap(sizeOfDomain(pointer)),
        memory::setPointer(MessageArray, convert(pointer, Data)),
        MessageSizeArray = memory::allocHeap(sizeOfDomain(unsigned)),
        memory::setByteCount(MessageSizeArray, CbMessage),
        PCbSignedMessageBlob = memory::allocHeap(sizeOfDomain(unsigned)),
        % First, get the size of the signed BLOB.
        if b_true =
                x509api_native::cryptSignMessage(uncheckedConvert(pointer, SignParameters), b_false, 1, MessageArray, MessageSizeArray, null,
                    PCbSignedMessageBlob)
        then
            % Allocate memory for the signed BLOB.
            CbSignedMessageBlob = uncheckedConvert(byteCount, memory::getUnsigned(PCbSignedMessageBlob)),
            PSignedMessageBlob = memory::allocHeap(CbSignedMessageBlob),
            if b_true =
                    x509api_native::cryptSignMessage(uncheckedConvert(pointer, SignParameters), b_false, 1, MessageArray, MessageSizeArray,
                        PSignedMessageBlob, PCbSignedMessageBlob)
            then
                SignedData = binary::createAtomicFromPointer(PSignedMessageBlob, CbSignedMessageBlob)
            else
                exception::raise_nativeCallException("Error getting signed BLOB", exception::getLastError(), [])
            end if
        else
            exception::raise_nativeCallException("Getting signed BLOB size failed", exception::getLastError(), [])
        end if.

clauses
    hashAndSignData(Data, PCertContext, SHA) = SignedData :-
        CALG = getSigningAlgorithm(PCertContext, SHA),
        if b_true = x509api_native::cryptAcquireCertificatePrivateKey(PCertContext, 0, null, HCryptProvider, KeySpec, CallerFreeHandle) then
            HashHandle = crypt_api::cryptCreateHash(HCryptProvider, CALG, nullHandle),
            try
                PData = convert(pointer, Data),
                CbData = binary::getSize(Data),
                crypt_api::cryptHashData(HashHandle, PData, CbData),
                PDwSignLen = memory::mk_pByteCount(0),
                if b_true = x509api_native::cryptSignHash(HashHandle, KeySpec, nullString8, 1, null, PDwSignLen) then
                    DwSignLen = memory::getByteCount(PDwSignLen),
                    SignBuff = binary::createAtomic(DwSignLen),
                    PSignature = convert(pointer, SignBuff),
                    if b_true = x509api_native::cryptSignHash(HashHandle, KeySpec, nullString8, 1, PSignature, PDwSignLen) then
                        SignedData = reverseBinary(SignBuff)
                    else
                        exception::raise_nativeCallException("hashAndSignMessage", exception::getLastError(), [])
                    end if
                else
                    exception::raise_nativeCallException("hashAndSignData", exception::getLastError(), [])
                end if
            catch TraceId do
                exception::continue_user(TraceId, "Error signing hash")
            finally
                crypt_api::cryptDestroyHash(HashHandle),
                if CallerFreeHandle = b_true then
                    crypt_api::cryptReleaseContext(HCryptProvider)
                end if
            end try
        else
            exception::raise_nativeCallException("hashAndSignData", exception::getLastError(), [])
        end if.

    hashAndSignMessage(Message, PCertContext, SHA) = SignedData :-
        CALG = getSigningAlgorithm(PCertContext, SHA),
        if b_true = x509api_native::cryptAcquireCertificatePrivateKey(PCertContext, 0, null, HCryptProvider, KeySpec, CallerFreeHandle) then
            HashHandle = crypt_api::cryptCreateHash(HCryptProvider, CALG, nullHandle),
            try
                PData = uncheckedConvert(pointer, Message),
                CbData = string8::length(Message),
                crypt_api::cryptHashData(HashHandle, PData, CbData),
                PDwSignLen = memory::mk_pByteCount(0),
                if b_true = x509api_native::cryptSignHash(HashHandle, KeySpec, nullString8, 1, null, PDwSignLen) then
                    DwSignLen = memory::getByteCount(PDwSignLen),
                    SignBuff = binary::createAtomic(DwSignLen),
                    PSignature = convert(pointer, SignBuff),
                    R2 = x509api_native::cryptSignHash(HashHandle, KeySpec, nullString8, 1, PSignature, PDwSignLen),
                    if R2 = b_true then
                        SignedData = reverseBinary(SignBuff)
                    else
                        exception::raise_nativeCallException("hashAndSignMessage", exception::getLastError(), [])
                    end if
                else
                    exception::raise_nativeCallException("hashAndSignMessage", exception::getLastError(), [])
                end if
            catch TraceId do
                exception::continue_user(TraceId, "Error signing hash")
            finally
                crypt_api::cryptDestroyHash(HashHandle),
                if CallerFreeHandle = b_true then
                    crypt_api::cryptReleaseContext(HCryptProvider)
                end if
            end try
        else
            exception::raise_nativeCallException("hashAndSignMessage", exception::getLastError(), [])
        end if.

% We support only SHA-1 and SHA-256 by now
constants
    szOID_RSA_SHA256RSA = "1.2.840.113549.1.1.11".

clauses
    getSigningAlgorithm(_PCertContext, some(SHA)) = CALG :-
        !,
        if "256" = string::toUpperCase(SHA) or "SHA-256" = string::toUpperCase(SHA) then
            CALG = crypt_native::calg_sha_256
        else
            CALG = crypt_native::calg_sha1
        end if.

    getSigningAlgorithm(PCertContext, _) = CALG :-
        % Get Certificate Info
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(_, _, _, PCertInfo, _),
        % Get Certificate Hash Algotithm
        CertInfo = uncheckedConvert(x509api_native::cert_Info, PCertInfo),
        CertInfo = x509api_native::cert_Info(_, _, HanshAlhorithmIdentifier, _, _, _, _, _, _, _, _, _),
        if HanshAlhorithmIdentifier = x509api_native::crypt_AlgorithmIdentifier(string8::toASCII(szOID_RSA_SHA256RSA), _BLOB) then
            CALG = crypt_native::calg_sha_256
        else
            CALG = crypt_native::calg_sha1
        end if.

    getSigningAlgorithmIdentifier(PCertContext) = HanshAlhorithmIdentifier :-
        % Get Certificate Info
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(_, _, _, PCertInfo, _),
        % Get Certificate Hash Algotithm
        CertInfo = uncheckedConvert(x509api_native::cert_Info, PCertInfo),
        CertInfo = x509api_native::cert_Info(_, _, HanshAlhorithmIdentifier, _, _, _, _, _, _, _, _, _).

    getPublicKeyInfo(PCertContext) = PublicKeyInfo :-
        % Get Certificate Info
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(_, _, _, PCertInfo, _),
        % Get Certificate Hash Algotithm
        CertInfo = uncheckedConvert(x509api_native::cert_Info, PCertInfo),
        CertInfo = x509api_native::cert_Info(_, _, _, _, _, _, _, PublicKeyInfo, _, _, _, _).

class predicates
    reverseBinary : (binary In) -> binary Out.
clauses
    % I dont know why the signature have to be reversed,
    % but it is from .NET sources
    %   Hash.SetHashParam(hash, HashParam.HASHVAL, tempHash);
    %	rsaKey = Key.ImportKey(prov, _rsa.rawKey, IntPtr.Zero, GenKeyParam.EXPORTABLE);
    %	sig = Hash.SignHash(hash, keySpec); //KeySpec.EXCHANGE?
    %	Array.Reverse(sig, 0, sig.Length);
    reverseBinary(In) = Out :-
        Len = binary::getSize(In),
        Out = binary::createAtomic(Len),
        foreach Index = std::iterate(Len) do
            binary::setIndexed_unsigned8(Out, Index, binary::getIndexed_unsigned8(In, Len - Index - 1))
        end foreach.

clauses
    verifyMessage(Data) = DecodedBuffer :-
        PData = convert(pointer, Data),
        Cbdata = binary::getSize(Data),
        %        _SignedBlob = x509api_native::crypt_BLOB(
        %            Cbdata,
        %            PData
        %        ),
        MyEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        VerifyMessagePara =
            x509api_native::crypt_VerifyMessagePara(sizeOfDomain(x509api_native::crypt_VerifyMessagePara), MyEncodingType, nullHandle, null, null,
                null),
        % First, call CryptVerifyMessageSignature to get the length
        % of the buffer needed to hold the decoded message.
        PVerifyPara = uncheckedConvert(x509api_native::pcrypt_VerifyMessagePara, VerifyMessagePara),
        if b_true = x509api_native::cryptVerifyMessageSignature(PVerifyPara, 0, PData, Cbdata, null, PCbDecoded, null) then
            DecodedBuffer = binary::createAtomic(PCbDecoded),
            PDEcoded = convert(pointer, DecodedBuffer),
            if b_true = x509api_native::cryptVerifyMessageSignature(PVerifyPara, 0, PData, Cbdata, PDEcoded, _PCbDecodedActual, null) then
                succeed()
            else
                exception::raise_nativeCallException("verifyMessage", exception::getLastError(), [])
            end if
        else
            exception::raise_nativeCallException("verifyMessage", exception::getLastError(), [])
        end if.

clauses
    verifySignature(Signature0, SignedInfo, PCertContext, SHA) :-
        Signature = reverseBinary(Signature0),
        CALG = getSigningAlgorithm(PCertContext, SHA),
        CertContext = uncheckedConvert(x509api_native::cert_Context, PCertContext),
        CertContext = x509api_native::cert_Context(DWCertEncodingType, _PBCertEncoded, _CbCertEncoded, _PCertInfo, _HStore),
        SubjectPublickKeyInfo = getPublicKeyInfo(PCertContext),
        if CALG = crypt_native::calg_sha_256 then
            HCryptProv = crypt_api::cryptAcquireContext(nullString, nullString, crypt_native::prov_rsa_aes, crypt_native::crypt_verifycontext)
        else
            HCryptProv = crypt_api::getDefaultProvider()
        end if,
        try
            if b_true = x509api_native::cryptImportPublicKeyInfo(HCryptProv, DWCertEncodingType, SubjectPublickKeyInfo, HKey) then
                HashHandle = crypt_api::cryptCreateHash(HCryptProv, CALG, nullHandle),
                PData = uncheckedConvert(pointer, SignedInfo),
                CbData = string8::length(SignedInfo),
                crypt_api::cryptHashData(HashHandle, PData, CbData),
                b_true =
                    x509api_native::cryptVerifySignature(HashHandle, convert(pointer, Signature),
                        uncheckedConvert(unsigned, binary::getSize(Signature)), HKey, nullString8, 0)
            else
                LastError = exception::getLastError(),
                exception::raise_nativeCallException("verifySignature", LastError, [])
            end if
        finally
            crypt_api::cryptReleaseContext(HCryptProv)
        end try.

constants
    crypt_oaep : unsigned = 0x00000040.
    %crypt_decrypt_rsa_no_padding_check : unsigned = 0x00000020 % -- may be in future it will be needed

clauses
    decryptRSA(EncryptedData, PCertContext) = DecryptedData :-
        R0 = x509api_native::cryptAcquireCertificatePrivateKey(PCertContext, 0, null, HCryptProvider, _KeySpec, CallerFreeHandle),
        if R0 = b_true then
            try
                Reversed = reverseBinary(EncryptedData),
                if b_true = x509api_native::cryptGetUserKey(HCryptProvider, x509api_native::at_keyexchange, HUserKey) then
                    DecryptedData = crypt_api::cryptDecrypt(HUserKey, Reversed, nullHandle, true, crypt_oaep),
                    crypt_api::cryptDestroyKey(HUserKey)
                else
                    exception::raise_nativeCallException("decryptDataWithCert. Can't get private key", exception::getLastError(), [])
                end if
            catch TraceId do
                exception::continue_user(TraceId, "Error decrypting data")
            finally
                if CallerFreeHandle = b_true then
                    crypt_api::cryptReleaseContext(HCryptProvider)
                end if
            end try
        else
            exception::raise_nativeCallException("decryptDataWithCert", exception::getLastError(), [])
        end if.

domains
    blobHeader = blobHeader(unsigned8 BType, unsigned8 BVersion, unsigned16 Reserved, unsigned AlgID).

constants
    max_key_len = 256.

clauses
    decryptAES(EncryptedData, Key, AlgID) = DecryptedData :-
        % Acquire context and import key. Try the default keyset. If failed create new keyse
        try
            HProvider = crypt_api::cryptAcquireContext(nullString, nullString, crypt_native::prov_rsa_aes, 0)
        catch _ do
            HProvider = crypt_api::cryptAcquireContext(nullString, nullString, crypt_native::prov_rsa_aes, crypt_native::crypt_newkeyset)
        end try,
        try
            BlobHeader = blobHeader(x509api_native::plaintextkeyblob, x509api_native::cur_blob_version, 0, AlgID),
            KeyBlobSize = sizeOfDomain(blobHeader) + sizeOfDomain(byteCount) + max_key_len,
            PKeyBlob = memory::allocHeap(KeyBlobSize),
            memory::copy(PKeyBlob, uncheckedConvert(pointer, BlobHeader), sizeOfDomain(blobHeader)),
            KeySize = binary::getSize(Key),
            memory::setByteCount(memory::pointerAdd(PKeyBlob, sizeOfDomain(blobHeader)), KeySize),
            memory::copy(memory::pointerAdd(PKeyBlob, sizeOfDomain(blobHeader) + sizeOfDomain(byteCount)), convert(pointer, Key), KeySize),
            SessionKey = crypt_api::cryptImportKey(HProvider, binary::createAtomicFromPointer(PKeyBlob, KeyBlobSize)),
            try
                % Set Mode
                Mode = x509api_native::crypt_mode_cbc,
                R0 = x509api_native::cryptSetKeyparam(SessionKey, x509api_native::kp_mode, uncheckedConvert(pointer, memory::mk_pUnsigned(Mode)), 0),
                if R0 = b_true then
                    % Set IV
                    PBlockLen = memory::mk_pUnsigned(0),
                    PDataLen = memory::mk_pUnsigned(sizeOfDomain(unsigned)),
                    R1 =
                        x509api_native::cryptGetKeyParam(SessionKey, x509api_native::kp_blocklen, uncheckedConvert(pointer, PBlockLen),
                            uncheckedConvert(pointer, PDataLen), 0),
                    if R1 = b_true then
                        BlockLenDiv8 = memory::getUnsigned(PBlockLen) div 8,
                        PIV = memory::allocHeap(BlockLenDiv8),
                        memory::fill(PIV, BlockLenDiv8, 0),
                        R2 = x509api_native::cryptSetKeyParam(SessionKey, x509api_native::kp_iv, PIV, 0),
                        if R2 = b_true then
                            DecryptedData0 = crypt_api::cryptDecrypt(SessionKey, EncryptedData),
                            DecryptedData = binary::getBinaryAtomic(DecryptedData0, BlockLenDiv8, binary::getSize(DecryptedData0) - BlockLenDiv8)
                        else
                            exception::raise_nativeCallException("decryptAES: failed to set key parameters", exception::getLastError(), [])
                        end if
                    else
                        exception::raise_nativeCallException("decryptAES: failed to get key parameters", exception::getLastError(), [])
                    end if
                else
                    exception::raise_nativeCallException("decryptAES: failed to set key parameters", exception::getLastError(), [])
                end if
            finally
                crypt_api::cryptDestroyKey(SessionKey)
            end try
        finally
            crypt_api::cryptReleaseContext(HProvider)
        end try.

/*
bool decrypt( const unsigned char* input_buffer,
                 const size_t& input_size,
                 const unsigned char* key,
                 const size_t& key_size,
                 unsigned char* output_buffer,
                 DWORD* out_size)
{
   Log(L"START init_crypto");

   bool       ret        = false;
   HCRYPTKEY  hKey       = NULL;
   HCRYPTPROV hCryptProv = NULL;
   DWORD      dwDataLen  = 0;

   // Attempt to acquire a handle to the crypto provider for AES
   if(0 == CryptAcquireContext(&hCryptProv, NULL, NULL, PROV_RSA_AES, CRYPT_VERIFYCONTEXT) ){//PROV_RSA_AES
    Log(L"CryptAcquireContext failed with code %ld", GetLastError());
        goto end;
}

   // key creation based on
   // http://mirror.leaseweb.com/NetBSD/NetBSD-release-5-0/src/dist/wpa/src/crypto/crypto_cryptoapi.c
   struct {
     BLOBHEADER hdr;
     DWORD len;
     BYTE key[32];
   } key_blob;

   key_blob.hdr.bType    = PLAINTEXTKEYBLOB;
   key_blob.hdr.bVersion = CUR_BLOB_VERSION;
   key_blob.hdr.reserved = 0;
   key_blob.hdr.aiKeyAlg = CALG_AES_256;
   key_blob.len          = 32;//key_size;

   memset(key_blob.key, '\0', sizeof(key_blob.key));

   assert(key_size <= sizeof(key_blob.key));
   CopyMemory(key_blob.key, key, min(key_size, sizeof(key_blob.key)));

   if (!CryptImportKey( hCryptProv,
                    (BYTE *)&key_blob,
                    sizeof(key_blob),
                    0,
                    CRYPT_EXPORTABLE,
                    &hKey)){
      Log(L"Error in CryptImportKey 0x%08x \n", GetLastError());
      goto free_context;
   }
   else{
       //---------------------------
       // Set Mode
       DWORD dwMode = CRYPT_MODE_CBC;
       if(!CryptSetKeyParam( hKey, KP_MODE, (BYTE*)&dwMode, 0 )){
           // Handle error
           Log(L"Cannot set the cbc mode for decryption 0x%08x \n", GetLastError());
           goto free_key;
       }

       //----------------------------
       // Set IV
       DWORD dwBlockLen = 0;
       DWORD dwDataLen  = sizeof(dwBlockLen);
       if (!CryptGetKeyParam(hKey, KP_BLOCKLEN, (BYTE *)&dwBlockLen, &dwDataLen, 0)){
           // Handle error
           Log(_USTR("Cannot get the block length 0x%08x \n"), GetLastError());
           goto free_key;
       }
       dwBlockLen /= 8;
       BYTE *pbTemp = NULL;
       if (!(pbTemp = (BYTE *)LocalAlloc(LMEM_FIXED, dwBlockLen))){
           // Handle error
           Log(L"Cannot allcoate the IV block 0x%08x \n", GetLastError());
          goto free_key;
       }
       memset(pbTemp, '\0', dwBlockLen);
       if (!CryptSetKeyParam(hKey, KP_IV, pbTemp, 0)){
           // Handle error
           Log(L"Cannot set the IV block 0x%08x \n", GetLastError());
           LocalFree(pbTemp);
           goto free_key;
        }

        LocalFree(pbTemp);
  }

  CopyMemory(output_buffer, input_buffer, min(*out_size, input_size));
  *out_size = input_size;

  if (!CryptDecrypt(hKey, NULL, TRUE, 0, output_buffer, out_size)){
    Log(L"CryptDecrypt failed with code %ld", GetLastError());
    goto free_key;
  }
  else{
    Log(L"Decryption...");
    ret = true;
  }
free_key:
   if (hKey)
      CryptDestroyKey( hKey );

free_context:
   if (hCryptProv)
      CryptReleaseContext(hCryptProv, 0);
end:
   return ret;
}
*/
clauses
    loadCertificate(CertData) = POutContext :-
        MyCertEncodingType = x509api_native::x509_asn_encoding ++ x509api_native::pkcs_7_asn_encoding,
        POutContext = x509api_native::certCreateCertificateContext(MyCertEncodingType, convert(pointer, CertData), binary::getSize(CertData)).

    serializeCertificate(PCertContext) = CertificateData :-
        R1 = x509api_native::certSerializeCertificateStoreElement(PCertContext, 0, null, DataSize),
        if R1 = b_false then
            exception::raise_nativeCallException("serializeCertificate", exception::getLastError(), [])
        else
            CertificateData = binary::createAtomic(uncheckedConvert(byteCount, DataSize)),
            PCertData = convert(pointer, CertificateData),
            R2 = x509api_native::certSerializeCertificateStoreElement(PCertContext, 0, PCertData, _ActualDataSize),
            if R2 = b_false then
                exception::raise_nativeCallException("serializeCertificate", exception::getLastError(), [])
            end if
        end if.

%class predicates
%    isRSA : (x509api_native::crypt_AlgorithmIdentifier CAI) determ.
%clauses
%    isRSA(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.3.14.3.2.29", _),
%        !.
%
%    isRSA(x509api_native::crypt_AlgorithmIdentifier(ObjID, _BLOB)) :-
%        string::hasPrefix(string8::mapToString(ObjID), "1.2.840.113549.", _),
%        !.
class predicates
    findTypeToNativeFlag : (findType) -> unsigned.
clauses
    findTypeToNativeFlag(x509Store::findByThumbprint) = x509api_native::cert_find_hash :-
        !.
    findTypeToNativeFlag(x509Store::findBySerialNumber) = x509api_native::cert_find_any :-
        !.
    findTypeToNativeFlag(_) = x509api_native::cert_find_any.

clauses
    findTypeFromString("FindByThumbprint") = findByThumbprint :-
        !.

    findTypeFromString("FindBySubjectName") = findBySubjectName :-
        !.

    findTypeFromString("FindBySubjectDistinguishedName") = findBySubjectDistinguishedName :-
        !.

    findTypeFromString("FindByIssuerName") = findByIssuerName :-
        !.

    findTypeFromString("FindByIssuerDistinguishedName") = findByIssuerDistinguishedName :-
        !.

    findTypeFromString("FindBySerialNumber") = findBySerialNumber :-
        !.

    findTypeFromString("FindByTimeValid") = findByTimeValid :-
        !.

    findTypeFromString("FindByTimeNotYetValid") = findByTimeNotYetValid :-
        !.

    findTypeFromString("FindByTimeExpired") = findByTimeExpired :-
        !.

    findTypeFromString("FindByTemplateName") = findByTemplateName :-
        !.

    findTypeFromString("FindByApplicationPolicy") = findByApplicationPolicy :-
        !.

    findTypeFromString("FindByCertificatePolicy") = findByCertificatePolicy :-
        !.

    findTypeFromString("FindByExtension") = findByExtension :-
        !.

    findTypeFromString("FindByKeyUsage") = findByKeyUsage :-
        !.

    findTypeFromString("FindBySubjectKeyIdentifier") = findBySubjectKeyIdentifier :-
        !.

    findTypeFromString(_) = _ :-
        exception::raise_error("Unknown Certificate Find Type").

end implement x509Store
