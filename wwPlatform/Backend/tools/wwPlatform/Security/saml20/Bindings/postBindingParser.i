% Copyright PDC

interface postBindingParser
    open core

properties
    response : string.

predicates
    processAssertions : (optional{boolean} VerifySignature) -> mapM{string, string*} determ.
    processLogout : () -> mapM{string, string*} determ.
    setSigningCertificate : (string StoreLocation, string StoreName, x509Store::findType FindBy, string FindValue, optional{string} SHA).

end interface postBindingParser
