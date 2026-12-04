% Copyright PDC

class signedXML
    open core

predicates
    signXML : (string XMLDocument, string FragmentID, x509Store Store, x509api_native::pcert_Context PCertContext, optional{string} SHA)
        -> string SignedXMLDocument.
    verifySignature : (string XMLDocument, x509Store Store) determ.

end class signedXML
