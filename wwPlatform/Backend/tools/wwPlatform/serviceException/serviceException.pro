% Copyright PDC

namespace wwPlatform

implement serviceException
    open jsonRpcError

clauses
    userError_explicit(PP, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first, string::write(...)).

clauses
    userErrorf_explicit(PP, FormatString, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first, string::format(FormatString, ...)).

clauses
    infrastructureError_explicit(PP, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first - 1, string::write(...)).

clauses
    infrastructureErrorf_explicit(PP, FormatString, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first - 1, string::format(FormatString, ...)).

clauses
    frontendError_explicit(PP, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first - 2, string::write(...)).

clauses
    frontendErrorf_explicit(PP, FormatString, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first - 2, string::format(FormatString, ...)).

clauses
    internalError_explicit(Programpoint, ...) :-
        Msg = string::concat("Internal Error in Backend service: ", string::write(...)),
        jsonRpcApiMap::raise_callError_explicit(ProgramPoint, jsonRpcError::serverError_first - 3, Msg).

clauses
    serviceQueryCanceled_explicit(PP, ...) :-
        jsonRpcApiMap::raise_callError_explicit(PP, jsonRpcError::serverError_first - 4, string::write(...)).

end implement serviceException
