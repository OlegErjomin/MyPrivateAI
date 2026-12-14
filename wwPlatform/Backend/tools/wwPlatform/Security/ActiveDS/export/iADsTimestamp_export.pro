/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsTimestamp_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsTimestamp_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsTimestamp_native::iid), iADsTimestamp_native::iid,
                This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsTimestamp_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsTimestamp_native::iid,
            TraceId).

clauses
    wholeSeconds_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsTimestamp_wholeSeconds_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    wholeSeconds_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsTimestamp_wholeSeconds_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    eventID_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsTimestamp_eventID_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    eventID_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsTimestamp_eventID_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsTimestamp_export
