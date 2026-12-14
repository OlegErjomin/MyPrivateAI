% Copyright (c) PDC A/S

namespace wwPlatform

class redirect
    open core, httpServerApi

predicates
    doRedirect_async : (request HttpRequest, string FullRedicrectUrl) suspending.
%    doRedirect_async : (request HttpRequest, string RedicrectUrl, string Query) suspending.

end class redirect
