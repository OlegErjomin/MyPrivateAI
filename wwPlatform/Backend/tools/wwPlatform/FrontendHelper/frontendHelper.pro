% Copyright PDC

namespace wwPlatform

implement frontendHelper
    open json, methodContext

class facts
    initObj : wwInitialization := erroneous.

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(Service, InitObj) :-
        initObj := InitObj,
        Service:setProc_Name("frontendHelper_GetBackendParam", frontendHelper_GetBackendParam),
        Service:setProc_Name("frontendHelper_GetExpressionsHelp", frontendHelper_GetExpressionsHelp).

%=====================================================================================================
%METHOD: frontendHelper_GetBackendParam() -> a(o(<ParamName>, <ParamValue>))
%=====================================================================================================
class predicates
    frontendHelper_GetBackendParam : wwMethod.
clauses
    frontendHelper_GetBackendParam(_Context, _ArgMap) = a([o(MaxUrlLen)]) :-
        MaxUrlLen = jsonObject::new(),
        MaxUrlLen:set_integer("maxURLLen", initObj:maxURLLen).

%=====================================================================================================
%METHOD: frontendHelper_GetExpressionsHelp() ->  o(type:string, value:string, category:string, syntax:string, description:string)*
%=====================================================================================================
class predicates
    frontendHelper_GetExpressionsHelp : wwMethod.
clauses
    frontendHelper_GetExpressionsHelp(_Context, _ArgMap) = exprHelp::getHelp().

end implement frontendHelper
