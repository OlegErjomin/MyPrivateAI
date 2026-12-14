/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsSecurityUtility_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsSecurityUtility_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsSecurityUtility_native::iid),
                iADsSecurityUtility_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsSecurityUtility_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsSecurityUtility_native::iid, TraceId).

clauses
    getSecurityDescriptor(ComVarPath, ComLPathFormat, ComLFormat, ComPVariant) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarPath = variant::toVariantAndClear(ComVarPath, comMemory::keep),
            PrologPVariant = implementation_fact:iADsSecurityUtility_getSecurityDescriptor(PrologVarPath, ComLPathFormat, ComLFormat),
            variant::fillCOMVariant(PrologPVariant, ComPVariant),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    setSecurityDescriptor(ComVarPath, ComLPathFormat, ComVarData, ComLDataFormat) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarPath = variant::toVariantAndClear(ComVarPath, comMemory::keep),
            PrologVarData = variant::toVariantAndClear(ComVarData, comMemory::keep),
            implementation_fact:iADsSecurityUtility_setSecurityDescriptor(PrologVarPath, ComLPathFormat, PrologVarData, ComLDataFormat),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    convertSecurityDescriptor(ComVarSD, ComLDataFormat, ComLOutFormat, ComPResult) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarSD = variant::toVariantAndClear(ComVarSD, comMemory::keep),
            PrologPResult = implementation_fact:iADsSecurityUtility_convertSecurityDescriptor(PrologVarSD, ComLDataFormat, ComLOutFormat),
            variant::fillCOMVariant(PrologPResult, ComPResult),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    securityMask_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsSecurityUtility_securityMask_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    securityMask_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsSecurityUtility_securityMask_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsSecurityUtility_export
