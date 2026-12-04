/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsProperty_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsProperty_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsProperty_native::iid), iADsProperty_native::iid,
                This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsProperty_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsProperty_native::iid,
            TraceId).

clauses
    oid_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsProperty_oid_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    oid_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsProperty_oid_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    syntax_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsProperty_syntax_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    syntax_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsProperty_syntax_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    maxRange_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsProperty_maxRange_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    maxRange_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsProperty_maxRange_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    minRange_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsProperty_minRange_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    minRange_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsProperty_minRange_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    multiValued_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsProperty_multiValued_get(),
            ComRetval = comConversion::toComBoolean(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = comDomains::true_comBoolean
        end try.

clauses
    multiValued_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = comConversion::toBoolean(ComRetval),
            implementation_fact:iADsProperty_multiValued_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    qualifiers(PpQualifiers) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpQualifiers = implementation_fact:iADsProperty_qualifiers(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpQualifiers = iADsCollection_native::null
        end try.

end implement iADsProperty_export
