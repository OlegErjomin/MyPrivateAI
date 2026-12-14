% Copyright PDC

interface saml20AuthnRequest
    open core

properties
    requestID : string.

predicates
    setDestination : (optional{string} Destination).
    setIsPassive : (optional{boolean} IsPassive).
    setForceAuthn : (optional{boolean} Force).
    setProtocolBinding : (optional{string} ProtocolBinding).

predicates
    getXML : () -> string XML.

end interface saml20AuthnRequest
