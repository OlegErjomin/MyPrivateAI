/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsAggregator_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iADsAggregator_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsAggregator_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsAggregator_native::iid,
            TraceId).

clauses
    connectAsAggregator(ComPAggregatee) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsAggregator_connectAsAggregator(ComPAggregatee),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    disconnectAsAggregator() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsAggregator_disconnectAsAggregator(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsAggregator_export
