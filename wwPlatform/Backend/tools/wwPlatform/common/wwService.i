% Copyright PDC

namespace wwPlatform

interface wwService supports jsonRpcServiceSupport2{methodContext}

properties
    exceptionLogLevel : pfc\log\log::level.
    % default level=debug, i.e. exceptions in service methods are only logged in debug

predicates
    init : (string AppName, boolean IsDebugBuild).

end interface wwService
