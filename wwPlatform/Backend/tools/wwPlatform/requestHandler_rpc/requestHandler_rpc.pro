% Copyright (c) PDC A/S

implement requestHandler_rpc
    open core, httpServerApi

facts
    service : rpcService [constant].
    authorizer : requestHandler::authorizer := {  :- succeed }.

clauses
    new(Service) :-
        service := Service.

clauses
    handleRequest(Request) :-
        BodySegmented = Request:readBody_segmented_utf16_async(),
        callService(Request, BodySegmented).

predicates
    callService : (request Request, segmented::segmented_utf16 BodySegmented) suspending.
clauses
    callService(Request, BodySegmented) :-
        Context = rpcContext::new(Request),
        try
            Response = service:call_async(Context, BodySegmented)
        finally
            Context:cleanUpEvent:notify()
        end try,
        Request:response_segmented_utf16_async(Response).

end implement requestHandler_rpc
