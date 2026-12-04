% Copyright PDC

interface x509Store
    open core

properties
    storeName : string.
    storeLocation : string.

predicates
    openStore : ().
    openStore : (string StoreName, string StoreLocation).

domains
    findType =
        findByThumbprint; findBySubjectName; findBySubjectDistinguishedName; findByIssuerName; findByIssuerDistinguishedName; findBySerialNumber;
        findByTimeValid; findByTimeNotYetValid; findByTimeExpired; findByTemplateName; findByApplicationPolicy; findByCertificatePolicy;
        findByExtension; findByKeyUsage; findBySubjectKeyIdentifier.

predicates
    findCertificate : (findType FindBy, string FindValue, boolean ValidOnly) -> x509api_native::pcert_Context CertFindContext.

predicates
    getSigningAlgorithmIdentifier : (x509api_native::pcert_Context) -> x509api_native::crypt_AlgorithmIdentifier AlgId.
    getPublicKeyInfo : (x509api_native::pcert_Context) -> x509api_native::cert_PublicKeyInfo PKI.

predicates
    signMessage : (string8 Message, x509api_native::pcert_Context CertContext) -> binary SignedData.
    signData : (binary Data, x509api_native::pcert_Context CertContext) -> binary SignedData.
    hashAndSignMessage : (string8 Data, x509api_native::pcert_Context CertContext, optional{string} SHA) -> binary SignedData.
    hashAndSignData : (binary Data, x509api_native::pcert_Context CertContext, optional{string} SHA) -> binary SignedData.

predicates
    verifyMessage : (binary Data) -> binary Decoded.
    verifySignature : (binary Signature, string8 SignedInfo, x509api_native::pcert_Context, optional{string} SHA) determ.

predicates
    loadCertificate : (binary SerializedCert) -> x509api_native::pcert_Context.
    serializeCertificate : (x509api_native::pcert_Context) -> binary Certificate.

predicates
    decryptRSA : (binary EncryptedData, x509api_native::pcert_Context CertContext) -> binary DecryptedData.
    decryptAES : (binary ENcryptedData, binary Key, unsigned AlgID) -> binary DecryptedData.

end interface x509Store
