/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsServiceOperations_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsServiceOperations_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsServiceOperations_native::iid),
                iADsServiceOperations_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsServiceOperations_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsServiceOperations_native::iid, TraceId).

clauses
    status_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsServiceOperations_status_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    start() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsServiceOperations_start(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    stop() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsServiceOperations_stop(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    pause() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsServiceOperations_pause(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    continue() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsServiceOperations_continue(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    setPassword(ComBstrNewPassword) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrNewPassword = basicString::toString(ComBstrNewPassword),
            implementation_fact:iADsServiceOperations_setPassword(PrologBstrNewPassword),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsServiceOperations_export
