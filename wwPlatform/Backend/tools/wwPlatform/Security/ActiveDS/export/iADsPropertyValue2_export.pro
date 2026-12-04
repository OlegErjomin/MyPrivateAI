/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsPropertyValue2_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsPropertyValue2_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsPropertyValue2_native::iid),
                iADsPropertyValue2_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsPropertyValue2_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsPropertyValue2_native::iid, TraceId).

clauses
    getObjectProperty(ComLnADsType, ComPvProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvProp = implementation_fact:iADsPropertyValue2_getObjectProperty(ComLnADsType),
            variant::fillCOMVariant(PrologPvProp, ComPvProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    putObjectProperty(ComLnADsType, ComVProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVProp = variant::toVariantAndClear(ComVProp, comMemory::keep),
            implementation_fact:iADsPropertyValue2_putObjectProperty(ComLnADsType, PrologVProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsPropertyValue2_export
