% Copyright PDC

implement saml20Assertion
    open core

constants
    tagSignature : string = "Signature".

clauses
    isSigned(XMLElement) :-
        NodeList = XMLElement:getElementsByTagName(tagSignature),
        NodeList:length > 0.

end implement saml20Assertion
