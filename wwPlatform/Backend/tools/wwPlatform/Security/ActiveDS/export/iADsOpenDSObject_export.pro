/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsOpenDSObject_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsOpenDSObject_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsOpenDSObject_native::iid),
                iADsOpenDSObject_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsOpenDSObject_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsOpenDSObject_native::iid, TraceId).

clauses
    openDSObject(ComLpszDNName, ComLpszUserName, ComLpszPassword, ComLnReserved, PpOleDsObj) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologLpszDNName = basicString::toString(ComLpszDNName),
            PrologLpszUserName = basicString::toString(ComLpszUserName),
            PrologLpszPassword = basicString::toString(ComLpszPassword),
            PpOleDsObj =
                implementation_fact:iADsOpenDSObject_openDSObject(PrologLpszDNName, PrologLpszUserName, PrologLpszPassword, ComLnReserved),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpOleDsObj = iDispatch::null
        end try.

end implement iADsOpenDSObject_export
