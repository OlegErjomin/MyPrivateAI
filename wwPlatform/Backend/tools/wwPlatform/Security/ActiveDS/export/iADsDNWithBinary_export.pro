/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsDNWithBinary_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsDNWithBinary_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsDNWithBinary_native::iid),
                iADsDNWithBinary_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsDNWithBinary_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsDNWithBinary_native::iid, TraceId).

clauses
    binaryValue_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsDNWithBinary_binaryValue_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    binaryValue_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsDNWithBinary_binaryValue_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    dNString_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsDNWithBinary_dNString_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    dNString_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsDNWithBinary_dNString_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsDNWithBinary_export
