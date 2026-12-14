% Copyright PDC

interface postBindingBuilder
    open core

properties
    request : string.
    response : string.
    relayState : string.
    referenceID : string.
    actionURL : string.

predicates
    setSigningCertificate : (string StoreLocation, string StoreName, x509Store::findType FindBy, string FindValue, optional{string} SHA).

predicates
    getRequestBody : () -> string.

end interface postBindingBuilder
