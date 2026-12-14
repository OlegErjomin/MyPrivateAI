/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsAggregatee_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iADsAggregatee_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsAggregatee_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsAggregatee_native::iid,
            TraceId).

clauses
    connectAsAggregatee(ComPOuterUnknown) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsAggregatee_connectAsAggregatee(ComPOuterUnknown),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    disconnectAsAggregatee() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsAggregatee_disconnectAsAggregatee(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    relinquishInterface(ComRiid) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iADsAggregatee_relinquishInterface(PrologRiid),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    restoreInterface(ComRiid) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRiid = comConversion::comToProlog_guid(ComRiid, comMemory::keep),
            implementation_fact:iADsAggregatee_restoreInterface(PrologRiid),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsAggregatee_export
