% Copyright PDC

interface saml20LogoutRequest
    open core

properties
    requestID : string.

predicates
    setDestination : (optional{string} Destination).
    setSession : (string* Session).
    setSubjectToLogout : (string SUbject).

predicates
    getXML : () -> string XML.

end interface saml20LogoutRequest