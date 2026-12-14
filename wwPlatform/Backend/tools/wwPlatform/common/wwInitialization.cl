% Copyright PDC

namespace wwPlatform

class wwInitialization : wwInitialization
    open core

% Listener support for module
domains
    listener = predicate{}.

predicates
    addAppExitListener : (listener).
    isService : () -> boolean IsService.
    invokeAppExitListners : ().

end class wwInitialization
