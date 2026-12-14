% Copyright (c) PDC A/S

namespace wwPlatform

implement redirect
    open core, http

clauses
    doRedirect_async(Request, FullRedirectUrl) :-
        ResponseHeaders = Request:responseHeaders,
        Request:status := status_302_found,
        ResponseHeaders:set(header_location, FullRedirectUrl),
        Request:response_empty_async().

end implement redirect
