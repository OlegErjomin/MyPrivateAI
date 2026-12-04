% Copyright (c) PDC A/S

namespace wwPlatform

implement passwordValidation
    open core, bCrypt_api, bCrypt_native, binary

constants
    param_alg = "alg".
    param_hash = "hash".
    param_p2c = "p2c".

clauses
    password_validate(Password, HashToken) :-
        % eyJhbGciOiJQQktERjIiLCJoYXNoIjoiU0hBMjU2IiwicDJjIjoxMDAwMH0.-_HsqZhV3LysbvPyF0WfU_xKibiYfOV2ON-OX7-mwRY.7y8bUNYjbxr8fZQ4lx61YA-VVd2rzf8ABpNy3A25Xtw
        [AlgJSON64, Salt64, Hash64] = string::split_delimiter(HashToken, "."),
        AlgObj = tryBase64uri_decode_json(AlgJSON64),
        AlgId = AlgObj:tryGet_string(param_alg),
        HashAlgId = AlgObj:tryGet_string(param_hash),
        Salt = cryptography::base64uri_decode(Salt64),
        %Salt = cryptography::base64_decode(Salt64),
        if bcrypt_pbkdf2_algorithm = AlgId then
            IterationCount = math::roundToInteger64(AlgObj:tryGet_real(param_p2c)),
            Hash = password_pbkdf2_salt(Password, Salt, HashAlgId, IterationCount)
        else
            Hash = password_hmac_salt(Password, Salt, HashAlgId)
        end if,
        H2 = cryptography::base64uri_encode(Hash),
        Hash64 = H2.

class predicates
    password_pbkdf2_salt : (string Password, binary Salt, string HashAlgId, integer64 IterationCount) -> binary Hash.
clauses
    password_pbkdf2_salt(Password, Salt, HashAlgId, IterationCount) = Hash :-
        PasswordB = mkBinary_utf8(Password),
        AlgHandle = bCryptOpenAlgorithmProvider(bcrypt_pbkdf2_algorithm),
        KeyHandle = bCryptGenerateSymmetricKey(AlgHandle, KeyObj, PasswordB, 0),
        Size = Salt:size(),
        ParameterList =
            [
                bCryptBuffer(sizeOfDomain(char) * string::length(HashAlgId), kdf_hash_algorithm, uncheckedConvert(pointer, HashAlgId)),
                bCryptBuffer(Size, kdf_salt, Salt:data()),
                bCryptBuffer(sizeOfDomain(integer64), kdf_iteration_count, uncheckedConvert(pointer, memory::mk_pInteger64(IterationCount)))
            ],
        Hash = bCryptKeyDerivation(KeyHandle, ParameterList, Size),
        bCryptDestroyKey(KeyHandle, KeyObj),
        bCryptCloseAlgorithmProvider(AlgHandle).

class predicates
    password_hmac_salt : (string Password, binary Salt, string HashAlgId) -> binary Hash.
clauses
    password_hmac_salt(Password, Salt, HashAlgId) = Hash :-
        CryptHash = cryptHash::hmac(HashAlgId, Salt),
        CryptHash:hash(mkBinary_utf8(Password)),
        Hash = CryptHash:finishHash().

class predicates
    tryBase64uri_decode_json : (string Base64Uri) -> jsonObject JsonObj determ.
clauses
    tryBase64uri_decode_json(Base64Uri) = JsonObj :-
        try
            JsonObj = jsonObject::fromBase64(Base64Uri)
        catch _ do
            fail
        end try.

end implement passwordValidation
