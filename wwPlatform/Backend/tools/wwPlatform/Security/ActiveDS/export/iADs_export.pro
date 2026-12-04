/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADs_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADs_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch = dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADs_native::iid), iADs_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADs_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADs_native::iid, TraceId).

clauses
    name_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_name_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    class_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_class_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    guid_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_guid_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    aDsPath_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_aDsPath_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    parent_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_parent_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    schema_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADs_schema_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    getInfo() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADs_getInfo(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    setInfo() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADs_setInfo(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    get(ComBstrName, ComPvProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologPvProp = implementation_fact:iADs_get(PrologBstrName),
            variant::fillCOMVariant(PrologPvProp, ComPvProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    put(ComBstrName, ComVProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologVProp = variant::toVariantAndClear(ComVProp, comMemory::keep),
            implementation_fact:iADs_put(PrologBstrName, PrologVProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getEx(ComBstrName, ComPvProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologPvProp = implementation_fact:iADs_getEx(PrologBstrName),
            variant::fillCOMVariant(PrologPvProp, ComPvProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    putEx(ComLnControlCode, ComBstrName, ComVProp) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologVProp = variant::toVariantAndClear(ComVProp, comMemory::keep),
            implementation_fact:iADs_putEx(ComLnControlCode, PrologBstrName, PrologVProp),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getInfoEx(ComVProperties, ComLnReserved) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVProperties = variant::toVariantAndClear(ComVProperties, comMemory::keep),
            implementation_fact:iADs_getInfoEx(PrologVProperties, ComLnReserved),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADs_export
