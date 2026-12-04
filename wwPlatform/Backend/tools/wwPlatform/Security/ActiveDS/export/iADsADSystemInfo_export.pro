/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsADSystemInfo_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsADSystemInfo_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsADSystemInfo_native::iid),
                iADsADSystemInfo_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsADSystemInfo_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsADSystemInfo_native::iid, TraceId).

clauses
    userName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_userName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    computerName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_computerName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    siteName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_siteName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    domainShortName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_domainShortName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    domainDNSName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_domainDNSName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    forestDNSName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_forestDNSName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    pDCRoleOwner_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_pDCRoleOwner_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    schemaRoleOwner_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_schemaRoleOwner_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    isNativeMode_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsADSystemInfo_isNativeMode_get(),
            ComRetval = comConversion::toComBoolean(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = comDomains::true_comBoolean
        end try.

clauses
    getAnyDCName(ComPszDCName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszDCName = implementation_fact:iADsADSystemInfo_getAnyDCName(),
            ComPszDCName = basicString::toBstr(PrologPszDCName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPszDCName = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    getDCSiteName(ComSzServer, ComPszSiteName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologSzServer = basicString::toString(ComSzServer),
            PrologPszSiteName = implementation_fact:iADsADSystemInfo_getDCSiteName(PrologSzServer),
            ComPszSiteName = basicString::toBstr(PrologPszSiteName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPszSiteName = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    refreshSchemaCache() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsADSystemInfo_refreshSchemaCache(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getTrees(ComPvTrees) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvTrees = implementation_fact:iADsADSystemInfo_getTrees(),
            variant::fillCOMVariant(PrologPvTrees, ComPvTrees),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsADSystemInfo_export
