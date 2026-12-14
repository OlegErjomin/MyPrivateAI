/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsEmail_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsEmail_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsEmail_native::iid), iADsEmail_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsEmail_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsEmail_native::iid,
            TraceId).

clauses
    type_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsEmail_type_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    type_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsEmail_type_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    address_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsEmail_address_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    address_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsEmail_address_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsEmail_export
