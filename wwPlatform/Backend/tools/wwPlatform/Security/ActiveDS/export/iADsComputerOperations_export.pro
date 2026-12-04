/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsComputerOperations_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsComputerOperations_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsComputerOperations_native::iid),
                iADsComputerOperations_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsComputerOperations_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsComputerOperations_native::iid, TraceId).

clauses
    status(PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpObject = implementation_fact:iADsComputerOperations_status(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

clauses
    shutdown(ComBReboot) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBReboot = comConversion::toBoolean(ComBReboot),
            implementation_fact:iADsComputerOperations_shutdown(PrologBReboot),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsComputerOperations_export
