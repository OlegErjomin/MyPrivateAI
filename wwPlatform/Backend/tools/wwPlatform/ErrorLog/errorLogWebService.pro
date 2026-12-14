% Copyright PDC

namespace wwPlatform

implement errorLogWebService
    open core, json, methodContext, pfc\log

%=====================================================================================================
% Object Initialization
%=====================================================================================================
clauses
    init(Service) :-
        Service:setProc_name("errorLog", errorLog).

%=====================================================================================================
%METHOD: errorLog(Message:string)
%=====================================================================================================
class predicates
    errorLog : wwMethod.
clauses
    errorLog(_Context, ArgMap) = n :-
        Message = ArgMap:get_string("Message"),
        log::write(log::error, Message).

end implement errorLogWebService
