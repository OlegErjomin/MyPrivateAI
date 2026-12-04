% Copyright PDC

namespace wwPlatform

class requestHandler_stream : requestHandler_stream
    open core

predicates
    mkRedirect : (string RedirectURL) -> mapTo MapTo.

constructors
    new : (resourceMapper FileMapper).

end class requestHandler_stream
