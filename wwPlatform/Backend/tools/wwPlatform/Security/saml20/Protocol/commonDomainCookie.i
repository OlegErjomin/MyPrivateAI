% Copyright PDC

interface commonDomainCookie

constants
    cdcCookieName = "_saml_idp".

properties
    isSet : boolean.

predicates
    getPrefferedIDP : () -> string.

end interface commonDomainCookie