% Copyright PDC

implement x509api_native

constants
    crypt32 = "crypt32.dll".
    advapi32 = "advapi32.dll".

resolve
    certOpenStore/5-> externally from crypt32,
    certCloseStore/2-> externally from crypt32,
    certFindCertificateInStore/6-> externally from crypt32,
    cryptSignMessage/7-> externally from crypt32,
    cryptSignHash/6-> externally from crypt32,
    cryptAcquireCertificatePrivateKey/6-> externally from crypt32,
    cryptVerifyMessageSignature/7-> externally from crypt32,
    certAddSerializedElementToStore/8-> externally from crypt32,
    certSerializeCertificateStoreElement/4-> externally from crypt32,
    cryptVerifySignature/6-> externally from crypt32,
    cryptImportPublicKeyInfo/4-> externally from crypt32,
    cryptSetKeyParam/4-> externally from advapi32,
    cryptGetKeyParam/5-> externally from advapi32,
    certCreateCertificateContext/3-> externally from crypt32,
    cryptGetProvParam/5-> externally from advapi32,
    cryptGetUserKey/3-> externally from advapi32,
    cryptExportKey/6-> externally from advapi32,
    cryptImportKey/6-> externally from advapi32

end implement x509api_native
