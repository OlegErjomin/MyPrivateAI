% Copyright PDC

class x509Store : x509Store
    open core

constructors
    new : ().
    new : (string StoreName, string StoreLocation).

predicates
    findTypeFromString : (string) -> findType.
    getSigningAlgorithm : (x509api_native::pcert_Context, optional{string} SHA) -> crypt_native::alg_id.

end class x509Store
