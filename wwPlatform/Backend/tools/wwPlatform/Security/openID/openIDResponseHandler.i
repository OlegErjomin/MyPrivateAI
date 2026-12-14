% Copyright (c) PDC A/S

namespace wwPlatform

interface openIDResponseHandler supports requestHandler
    open core, httpServerApi\

domains
    signOnCallback = (request Request, mapM{string, string*} Assertions).
    oAuthResponseCallback = function{request Request, string Provider, webQueryString Response, string OriginalRequestUrl}.

properties
    onSignon : signOnCallback.
    onResponse : oAuthResponseCallback.
    provider : string.

properties
    authSendFrom : openIDConnect::authSendFrom.
    clientPath : string.

end interface openIDResponseHandler
