/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsHold_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsHold_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsHold_native::iid), iADsHold_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsHold_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsHold_native::iid,
            TraceId).

clauses
    objectName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsHold_objectName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    objectName_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsHold_objectName_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    amount_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsHold_amount_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    amount_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsHold_amount_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsHold_export
