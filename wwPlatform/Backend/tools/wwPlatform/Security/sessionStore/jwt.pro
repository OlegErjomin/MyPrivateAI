% Copyright PDC

implement jwt
    open core, binary

constants
    fmt_forHash = "%s.%s".
    fmt_signed = "%s.%s.%s".
    fmt_encrypted = "%s.%s.%s.%s.%s".

%==========================
% unsecured
constants
    alg_none = "none".

clauses
    create_unsecured(Payload, HeaderOpt) = string::format(fmt_signed, Header:asBase64Uri(), Payload:asBase64Uri(), "") :-
        Header = mkHeader(HeaderOpt),
        Header:set_string(typ, jwt),
        Header:set_string(alg, alg_none).

clauses
    parse_unsecured(Jwt, Header) = parse_unsecured2(Header, Payload64) :-
        [Header64, Payload64, ""] == string::split_delimiter(Jwt, "."),
        Header = jsonObject::fromBase64(Header64).

class predicates
    parse_unsecured2 : (jsonObject Header, string Payload64) -> jsonObject Payload.
clauses
    parse_unsecured2(Header, Payload64) = Payload :-
        alg_none == Header:get_string(alg),
        PayLoad = jsonObject::fromBase64(Payload64).

%= HMAC signed
clauses
    create_signed_hmac(Secret, Payload, HeaderOpt, AlgId) = Jwt :-
        Header = mkHeader(HeaderOpt),
        Header:set_string(alg, AlgId),
        Header:set_string(typ, jwt),
        Header64 = Header:asBase64Uri(),
        Payload64 = Payload:asBase64Uri(),
        Signature64 = hmac_signature(Header, Secret, Header64, Payload64),
        Jwt = string::format(fmt_signed, Header64, Payload64, Signature64).

clauses
    parse_signed(Secret, Jwt, Header) = Payload :-
        [Header64, Payload64, Signature64] == string::split_delimiter(Jwt, "."),
        Header = jsonObject::fromBase64(Header64),
        Signature64 == hmac_signature(Header, Secret, Header64, Payload64),
        Payload = jsonObject::fromBase64(Payload64).

class predicates
    hmac_signature : (jsonObject Header, binary Secret, string HeaderPart, string PayloadPart) -> string Signature64.
clauses
    hmac_signature(Header, Secret, HeaderPart, PayloadPart) = Signature64 :-
        AlgId = getAlg_hmac(Header:get_string(alg)),
        CryptHash = cryptHash::hmac(AlgId, Secret),
        CryptHash:hash(mkBinary_utf8(string::format(fmt_forHash, HeaderPart, PayloadPart))),
        Hash = CryptHash:finishHash(),
        Signature64 = cryptography::base64uri_encode(Hash).

class predicates
    getAlg_hmac : (string Alg) -> string BCryptAlgId.
clauses
    getAlg_hmac(Alg) = tryGetAlg_hmac(Alg) otherwise exception::raise_errorf("Not a supported signing algorithm '%s'", Alg).

class predicates
    tryGetAlg_hmac : (string Alg) -> string BCryptAlgId determ.
clauses
    tryGetAlg_hmac(alg_hs256) = bCrypt_native::bcrypt_sha256_algorithm.
    tryGetAlg_hmac(alg_hs384) = bCrypt_native::bcrypt_sha384_algorithm.
    tryGetAlg_hmac(alg_hs512) = bCrypt_native::bcrypt_sha512_algorithm.

%= RSA signed
clauses
    create_signed_rsa(Key, Payload, HeaderOpt, Alg) = Jwt :-
        AlgId = if "" = Alg then getAlgorithm(Key) else Alg end if,
        Header = mkHeader(HeaderOpt),
        Header:set_string(alg, AlgId),
        Header:set_string(typ, jwt),
        Header64 = Header:asBase64Uri(),
        Payload64 = Payload:asBase64Uri(),
        HashAlgId = getAlg_rsa(AlgId),
        Hash = getHash(HashAlgId, Header64, Payload64),
        PaddingInfo = bCrypt_native::bcrypt_pkcs1_padding_info(HashAlgId),
        Signature = Key:signHash(Hash, uncheckedConvert(pointer, PaddingInfo), nCrypt_native::ncrypt_pad_pkcs1_flag),
        if not(Key:verifySignature(Hash, Signature, uncheckedConvert(pointer, PaddingInfo), nCrypt_native::ncrypt_pad_pkcs1_flag)) then
            exception::raise_error("jwt signature validation failed")
        end if,
        Signature64 = cryptography::base64uri_encode(Signature),
        Jwt = string::format(fmt_signed, Header64, Payload64, Signature64).

clauses
    parse_signed_rsa(Key, Jwt, Header) = Payload :-
        [Header64, Payload64, Signature64] == string::split_delimiter(Jwt, "."),
        Header = jsonObject::fromBase64(Header64),
        HashAlgId = getAlg_rsa(Header:get_string(alg)),
        Hash = getHash(HashAlgId, Header64, Payload64),
        Signature = cryptography::base64uri_decode(Signature64),
        PaddingInfo = bCrypt_native::bcrypt_pkcs1_padding_info(HashAlgId),
        if not(Key:verifySignature(Hash, Signature, uncheckedConvert(pointer, PaddingInfo), nCrypt_native::ncrypt_pad_pkcs1_flag)) then
            exception::raise_error("jwt signature validation failed")
        end if,
        Payload = jsonObject::fromBase64(Payload64).

class predicates
    getHash : (string HashAlgId, string Header64, string Payload64) -> binary Hash.
clauses
    getHash(HashAlgId, Header64, Payload64) = Hash :-
        Data = mkBinary_utf8(string::format(fmt_forHash, Header64, Payload64)),
        Hash = cryptHash::hash(Data, HashAlgId).

class predicates
    getAlg_rsa : (string Alg) -> string BCryptAlgId.
clauses
    getAlg_rsa(Alg) = tryGetAlg_rsa(Alg) otherwise exception::raise_errorf("Not a supported signing algorithm '%s'", Alg).

class predicates
    getAlgorithm : (nCryptKey PrivateKey) -> string AlgId.
clauses
    getAlgorithm(PrivateKey) = AlgId :-
        Alg = PrivateKey:algorithm,
        KeyLen = PrivateKey:keyLength,
        ShaLen = KeyLen div 8,
        if bCrypt_native::bcrypt_rsa_algorithm = Alg and
            match (ShaLen)
            case (256) :-
                AlgId = alg_rs256
            case (384) :-
                AlgId = alg_rs384
            case (512) :-
                AlgId = alg_rs512
            end match
        then
        else
            exception::raise_errorf("Not a supported signing algorithm '%s' (KeyLen %)", Alg, KeyLen)
        end if.

class predicates
    tryGetAlg_rsa : (string Alg) -> string BCryptAlgId determ.
clauses
    tryGetAlg_rsa(alg_rs256) = bCrypt_native::bcrypt_sha256_algorithm.
    tryGetAlg_rsa(alg_rs384) = bCrypt_native::bcrypt_sha384_algorithm.
    tryGetAlg_rsa(alg_rs512) = bCrypt_native::bcrypt_sha512_algorithm.

%= AES CBC encrypted
clauses
    create_encrypted_aes_cbc(Secret, Payload, HeaderOpt, Enc) = string::format(fmt_encrypted, Header64, "", IV64, Payload64, Signature64) :-
        % Header
        Header = mkHeader(HeaderOpt),
        Header:set_string(typ, jwt),
        Header:set_string(alg, alg_dir),
        Header:set_string(enc, Enc),
        Header64 = Header:asBase64Uri(),
        getAlg_encrypted(Secret, Header, Crypt, CryptHash),
        % Crypt
        Crypt:generateRandomInitializationVector(),
        % encrypt
        PayloadUtf8 = mkBinary_utf8(Payload:asString()),
        PayloadUtf8X = Crypt:encrypt(PayloadUtf8),
        Payload64 = cryptography::base64uri_encode(PayloadUtf8X),
        IV64 = cryptography::base64uri_encode(Crypt:initializationVector),
        % HashSig
        Signature64 = hmac_encrypted(CryptHash, Header64, Crypt:initializationVector, PayloadUtf8X).

clauses
    parse_encrypted(Secret, Jwt, Header) = Payload :-
        [Header64, Key64, IV64, Payload64, Signature64] == string::split_delimiter(Jwt, "."),
        Header = jsonObject::fromBase64(Header64),
        Payload = parse_encrypted2(Secret, Header, Header64, Key64, IV64, Payload64, Signature64).

class predicates
    parse_encrypted2 : (binary Secret, jsonObject Header, string Header64, string Key64, string IV64, string Payload64, string Signature64)
        -> jsonObject Payload.
clauses
    parse_encrypted2(Secret, Header, Header64, Key64, IV64, Payload64, Signature64) = Payload :-
        % Header
        getAlg_encrypted(Secret, Header, Crypt, CryptHash),
        "" == Key64, % we do not support asymetric keys and thus not a transmitted symetric key
        % Crypt
        Crypt:initializationVector := cryptography::base64uri_decode(IV64),
        PayloadUtf8X = cryptography::base64uri_decode(Payload64),
        % HashSig
        Signature64 == hmac_encrypted(CryptHash, Header64, Crypt:initializationVector, PayloadUtf8X),
        % decrypt
        PayloadUtf8 = Crypt:decrypt(PayloadUtf8X),
        Payload = jsonObject::fromString(string8::fromUtf8(uncheckedConvert(string8, PayloadUtf8:data()))).

class predicates
    getAlg_encrypted : (binary Secret, jsonObject Header, crypt Crypt [out], cryptHash CryptHash [out]).
clauses
    getAlg_encrypted(Secret, Header, Crypt, CryptHash) :-
        Alg = Header:get_string(alg),
        if alg_dir <> Alg then
            exception::raise_errorf("Not a supported signing algorithm (for encoded token) '%s'", Alg)
        end if,
        getEnc_encrypted(Header:get_string(enc), CryptAlg, KeySize, HashAlg),
        bCrypt_native::bcrypt_aes_algorithm == CryptAlg,
        SecretLen = Secret:size(),
        if SecretLen < 2 * KeySize then
            exception::raise_errorf("Secrect must be at least % characters long", 2 * KeySize)
        end if,
        SecretP = Secret:data(),
        HashSecret = mkBinary(SecretP, KeySize), % First `KeySize` bytes of Secret
        EncoderSecret = mkBinary(memory::pointerAddLite(SecretP, SecretLen - KeySize), KeySize), % Last `KeySize` bytes of Secret
        Crypt = crypt::new(bCrypt_native::bcrypt_aes_algorithm),
        Crypt:chainingMode := bCrypt_native::bcrypt_chain_mode_cbc,
        Crypt:paddingFlag := bCrypt_native::bcrypt_block_padding,
        Crypt:generateSymmetricKey(EncoderSecret),
        CryptHash = cryptHash::hmac(HashAlg, HashSecret).

class predicates
    getEnc_encrypted : (string Enc, string CryptAlg [out], byteCount KeySize [out], string HashAlg [out]).
clauses
    getEnc_encrypted(Enc, CryptAlg, KeySize, HashAlg) :-
        tryGetEnc_encrypted(Enc, CryptAlg, KeySize, HashAlg)
        orelse
        exception::raise_errorf("Unsupported Encode algorithm '%s'", Enc).

class predicates
    tryGetEnc_encrypted : (string Enc, string CryptAlg [out], byteCount KeySize [out], string HashAlg [out]) determ.
clauses
    tryGetEnc_encrypted(enc_a128cbc_hs256, bCrypt_native::bcrypt_aes_algorithm, 16, bCrypt_native::bcrypt_sha256_algorithm).
    tryGetEnc_encrypted(enc_a191cbc_hs384, bCrypt_native::bcrypt_aes_algorithm, 24, bCrypt_native::bcrypt_sha384_algorithm).
    tryGetEnc_encrypted(enc_a256cbc_hs512, bCrypt_native::bcrypt_aes_algorithm, 32, bCrypt_native::bcrypt_sha512_algorithm).

class predicates
    hmac_encrypted : (cryptHash CryptHash, string Header64, binary InitializationVector, binary PayloadUtf8X) -> string Hash64.
clauses
    hmac_encrypted(CryptHash, Header64, InitializationVector, PayloadUtf8X) = Hash64 :-
        AAD = mkBinary_utf8(Header64), % AAD is the Base64url encoding of the header
        CryptHash:hash(AAD),
        CryptHash:hash(InitializationVector),
        CryptHash:hash(PayloadUtf8X),
        % Finally hash the bit-length of the AAD in 64bit network order (big-endian)
        CryptHash:hash(swapByteOrder(8 * convert(unsigned64, AAD:size()))),
        Hash = CryptHash:finishHash(),
        Hash16 = mkBinary(Hash:data(), 16), % only use 16 bytes of the hash
        Hash64 = cryptography::base64uri_encode(Hash16).

class predicates
    mkHeader : (jsonObject HeaderOpt) -> jsonObject Header.
clauses
    mkHeader(HeaderOpt) = if memory::isNull(HeaderOpt) then jsonObject::new() else HeaderOpt end if.

%==========================
% swap to/from network order
domains
    swbo64 = swbo64(unsigned8 B1, unsigned8 B2, unsigned8 B3, unsigned8 B4, unsigned8 B5, unsigned8 B6, unsigned8 B7, unsigned8 B8).

class predicates
    swapByteOrder : (unsigned64 Value) -> binary Swapped.
clauses
    swapByteOrder(Value) = mkBinary(Payload64, sizeOfDomain(unsigned64)) :-
        swbo64(B1, B2, B3, B4, B5, B6, B7, B8) = uncheckedConvert(swbo64, memory::pUnsigned64(Value)),
        Payload64 = uncheckedConvert(pointer, swbo64(B8, B7, B6, B5, B4, B3, B2, B1)).

end implement jwt
