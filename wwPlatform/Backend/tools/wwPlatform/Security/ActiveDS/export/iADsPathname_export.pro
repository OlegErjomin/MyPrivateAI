/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsPathname_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsPathname_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsPathname_native::iid), iADsPathname_native::iid,
                This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsPathname_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsPathname_native::iid,
            TraceId).

clauses
    set(ComBstrADsPath, ComLnSetType) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrADsPath = basicString::toString(ComBstrADsPath),
            implementation_fact:iADsPathname_set(PrologBstrADsPath, ComLnSetType),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    setDisplayType(ComLnDisplayType) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPathname_setDisplayType(ComLnDisplayType),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    retrieve(ComLnFormatType, ComPbstrADsPath) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPbstrADsPath = implementation_fact:iADsPathname_retrieve(ComLnFormatType),
            ComPbstrADsPath = basicString::toBstr(PrologPbstrADsPath),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPbstrADsPath = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    getNumElements(PlnNumPathElements) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PlnNumPathElements = implementation_fact:iADsPathname_getNumElements(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PlnNumPathElements = 0
        end try.

clauses
    getElement(ComLnElementIndex, ComPbstrElement) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPbstrElement = implementation_fact:iADsPathname_getElement(ComLnElementIndex),
            ComPbstrElement = basicString::toBstr(PrologPbstrElement),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPbstrElement = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    addLeafElement(ComBstrLeafElement) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrLeafElement = basicString::toString(ComBstrLeafElement),
            implementation_fact:iADsPathname_addLeafElement(PrologBstrLeafElement),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    removeLeafElement() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPathname_removeLeafElement(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    copyPath(PpAdsPath) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpAdsPath = implementation_fact:iADsPathname_copyPath(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpAdsPath = iDispatch::null
        end try.

clauses
    getEscapedElement(ComLnReserved, ComBstrInStr, ComPbstrOutStr) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrInStr = basicString::toString(ComBstrInStr),
            PrologPbstrOutStr = implementation_fact:iADsPathname_getEscapedElement(ComLnReserved, PrologBstrInStr),
            ComPbstrOutStr = basicString::toBstr(PrologPbstrOutStr),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPbstrOutStr = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    escapedMode_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsPathname_escapedMode_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    escapedMode_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPathname_escapedMode_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsPathname_export
