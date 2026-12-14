% Copyright PDC

class saml20utils
    open core

predicates
    guidToHex : (nativeGuid G) -> string.
    formatDateXML : (gmtTime T) -> string.
    inflate : (binary) -> binary.
    deflate : (binary) -> binary.

end class saml20utils
