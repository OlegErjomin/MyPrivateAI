/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsFileServiceOperations_export
    inherits iADsServiceOperations_export
    open activeds_types

facts
    implementation_fact : iADsFileServiceOperations_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsFileServiceOperations_native::iid),
                iADsFileServiceOperations_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADsServiceOperations_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsFileServiceOperations_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsFileServiceOperations_native::iid, TraceId).

clauses
    sessions(PpSessions) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpSessions = implementation_fact:iADsFileServiceOperations_sessions(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpSessions = iADsCollection_native::null
        end try.

clauses
    resources(PpResources) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpResources = implementation_fact:iADsFileServiceOperations_resources(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpResources = iADsCollection_native::null
        end try.

end implement iADsFileServiceOperations_export
