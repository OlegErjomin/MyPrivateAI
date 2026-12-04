% Copyright PDC

interface signOnHandler supports requestHandler, endPointHandler
    open httpServerApi\

domains
    signOnCallback = (request Request, mapM{string, string*} Assertions, string EntityID).

properties
    onSignon : signOnCallback.

predicates
    sendAuthnRequest : (httpRequest Request).

end interface signOnHandler
