% Copyright PDC

class jwt

constants
    typ = "typ".
    alg = "alg".
    enc = "enc".
    jwt = "JWT".
    alg_dir = "dir".
    % @short Header field names.
    % @end

%= unsecured
predicates
    create_unsecured : (jsonObject Payload, jsonObject Header = jsonObject::null) -> string Jwt.
    % @short Create an unsecured (unsigned+unencrypted) JSON Web Token `string Jwt` with `jsonObject Payload`.
    % `jsonObject Header` is an optional header object that can contain additional information.
    % @end

predicates
    parse_unsecured : (string Jwt, jsonObject Header [out]) -> jsonObject Payload.
    % @short Parse an unsecured (unsigned+unencrypted) JSON Web Token `string Jwt` and receive the `jsonObject Payload` and `jsonObject Header`.
    % @end

%= HMAC signed
constants
    alg_hs256 = "HS256".
    alg_hs384 = "HS384".
    alg_hs512 = "HS512".
    % @short
    % @end

predicates
    create_signed_hmac : (binary Secret, jsonObject Payload, jsonObject Header = jsonObject::null, string AlgId = alg_hs256) -> string Jwt.
    % @short Create a HMAC signed JSON Web Token `string Jwt` with `jsonObject Payload` using `binary Secret`.
    % `jsonObject Header` is an optional header object that can contain additional information.
    % `string AlgId` indicates which hashing algorithm to use for the signature.
    % @end

predicates
    parse_signed : (binary Secret, string Jwt, jsonObject Header [out]) -> jsonObject Payload.
    % @short Parse a HMAC signed JSON Web Token `string Jwt` and receive `jsonObject Payload` and `jsonObject Header`.
    % The `binary Secret` must be the same that was used when creating the JWT.
    % @end

%= RSA signed
constants
    alg_rs256 = "RS256".
    alg_rs384 = "RS384".
    alg_rs512 = "RS512".
    % @short
    % @end

predicates
    create_signed_rsa : (nCryptKey PrivateKey, jsonObject Payload, jsonObject Header = jsonObject::null, string AlgId = "") -> string Jwt.
    % @short Create an RSA signed JSON Web Token `string Jwt` with `jsonObject Payload` using `nCryptKey PrivateKey`.
    % `jsonObject Header` is an optional header object that can contain additional information.
    % `string AlgId` indicates which hashing algorithm to use for the signature. By default the algorithm is determined from the `PrivateKey`.
    % @end

predicates
    parse_signed_rsa : (nCryptKey PublicKey, string Jwt, jsonObject Header [out]) -> jsonObject Payload.
    % @short Parse an RSA  signed JSON Web Token `string Jwt` and receive `jsonObject Payload` and `jsonObject Header`.
    % The `nCryptKey PublicKey` must be the public key that matches the private key that was used in the signing process (or the private key itself).
    % @end

%= AES CBC encrypted
constants
    enc_a128cbc_hs256 = "A128CBC-HS256".
    enc_a191cbc_hs384 = "A192CBC-HS384".
    enc_a256cbc_hs512 = "A256CBC-HS512".
    % @short
    % @end

predicates
    create_encrypted_aes_cbc : (binary Secret, jsonObject Payload, jsonObject Header = jsonObject::null, string Enc = enc_a128cbc_hs256) -> string Jwt.
    % @short Create an AES-CBC signed JSON Web Token `string Jwt` with `jsonObject Payload` using `binary Secret`.
    % `jsonObject Header` is an optional header object that can contain additional information.
    % `string Enc` indicates which which encryption algorithm to use.
    % @end

predicates
    parse_encrypted : (binary Secret, string Jwt, jsonObject Header [out]) -> jsonObject Payload.
    % @short Parse an encrypted JSON Web Token `string Jwt` and receive `jsonObject Payload` and `jsonObject Header`.
    % The `binary Secret` must be the same that was used when creating the JWT.
    % @end

constants
    null_jsonObject : jsonObject = jsonObject::null [deprecated("Use jsonObject::null instead")].

end class jwt
