/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsNameTranslate_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsNameTranslate_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsNameTranslate_native::iid),
                iADsNameTranslate_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsNameTranslate_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsNameTranslate_native::iid, TraceId).

clauses
    chaseReferral_put(ComValue) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsNameTranslate_chaseReferral_put(ComValue),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    init(ComLnSetType, ComBstrADsPath) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrADsPath = basicString::toString(ComBstrADsPath),
            implementation_fact:iADsNameTranslate_init(ComLnSetType, PrologBstrADsPath),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    initEx(ComLnSetType, ComBstrADsPath, ComBstrUserID, ComBstrDomain, ComBstrPassword) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrADsPath = basicString::toString(ComBstrADsPath),
            PrologBstrUserID = basicString::toString(ComBstrUserID),
            PrologBstrDomain = basicString::toString(ComBstrDomain),
            PrologBstrPassword = basicString::toString(ComBstrPassword),
            implementation_fact:iADsNameTranslate_initEx(ComLnSetType, PrologBstrADsPath, PrologBstrUserID, PrologBstrDomain,
                PrologBstrPassword),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    set(ComLnSetType, ComBstrADsPath) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrADsPath = basicString::toString(ComBstrADsPath),
            implementation_fact:iADsNameTranslate_set(ComLnSetType, PrologBstrADsPath),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    get(ComLnFormatType, ComPbstrADsPath) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPbstrADsPath = implementation_fact:iADsNameTranslate_get(ComLnFormatType),
            ComPbstrADsPath = basicString::toBstr(PrologPbstrADsPath),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPbstrADsPath = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    setEx(ComLnFormatType, ComPVar) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPVar = variant::toVariantAndClear(ComPVar, comMemory::keep),
            implementation_fact:iADsNameTranslate_setEx(ComLnFormatType, PrologPVar),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getEx(ComLnFormatType, ComPVar) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPVar = implementation_fact:iADsNameTranslate_getEx(ComLnFormatType),
            variant::fillCOMVariant(PrologPVar, ComPVar),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsNameTranslate_export
