/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsPrintQueueOperations_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsPrintQueueOperations_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsPrintQueueOperations_native::iid),
                iADsPrintQueueOperations_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsPrintQueueOperations_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsPrintQueueOperations_native::iid, TraceId).

clauses
    status_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsPrintQueueOperations_status_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    printJobs(PObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PObject = implementation_fact:iADsPrintQueueOperations_printJobs(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PObject = iADsCollection_native::null
        end try.

clauses
    pause() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPrintQueueOperations_pause(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    resume() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPrintQueueOperations_resume(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    purge() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPrintQueueOperations_purge(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsPrintQueueOperations_export
