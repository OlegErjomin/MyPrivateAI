/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsObjectOptions_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsObjectOptions_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsObjectOptions_native::iid),
                iADsObjectOptions_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsObjectOptions_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsObjectOptions_native::iid, TraceId).

clauses
    getOption(ComLnOption, ComPvValue) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvValue = implementation_fact:iADsObjectOptions_getOption(ComLnOption),
            variant::fillCOMVariant(PrologPvValue, ComPvValue),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    setOption(ComLnOption, ComVValue) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVValue = variant::toVariantAndClear(ComVValue, comMemory::keep),
            implementation_fact:iADsObjectOptions_setOption(ComLnOption, PrologVValue),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsObjectOptions_export
