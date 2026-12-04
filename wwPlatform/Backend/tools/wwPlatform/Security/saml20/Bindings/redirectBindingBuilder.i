% Copyright PDC

interface redirectBindingBuilder
    open core

properties
    request : string.
    response : string.
    relayState : string.

predicates
    setSigningCertificate : (string StoreLocation, string StoreName, x509Store::findType FindBy, string FindValue, optional{string} SHA).

predicates
    toQuery : () -> string.

end interface redirectBindingBuilder
