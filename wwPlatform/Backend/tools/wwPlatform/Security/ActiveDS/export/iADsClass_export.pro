/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsClass_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsClass_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsClass_native::iid), iADsClass_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsClass_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsClass_native::iid,
            TraceId).

clauses
    primaryInterface_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_primaryInterface_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    clsid_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_clsid_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    clsid_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsClass_clsid_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    oid_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_oid_get(),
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
            implementation_fact:iADsClass_oid_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    abstract_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_abstract_get(),
            ComRetval = comConversion::toComBoolean(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = comDomains::true_comBoolean
        end try.

clauses
    abstract_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = comConversion::toBoolean(ComRetval),
            implementation_fact:iADsClass_abstract_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    auxiliary_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_auxiliary_get(),
            ComRetval = comConversion::toComBoolean(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = comDomains::true_comBoolean
        end try.

clauses
    auxiliary_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = comConversion::toBoolean(ComRetval),
            implementation_fact:iADsClass_auxiliary_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    mandatoryProperties_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_mandatoryProperties_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    mandatoryProperties_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_mandatoryProperties_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    optionalProperties_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_optionalProperties_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    optionalProperties_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_optionalProperties_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    namingProperties_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_namingProperties_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    namingProperties_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_namingProperties_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    derivedFrom_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_derivedFrom_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    derivedFrom_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_derivedFrom_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    auxDerivedFrom_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_auxDerivedFrom_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    auxDerivedFrom_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_auxDerivedFrom_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    possibleSuperiors_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_possibleSuperiors_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    possibleSuperiors_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_possibleSuperiors_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    containment_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_containment_get(),
            variant::fillCOMVariant(PrologRetval, ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    containment_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::keep),
            implementation_fact:iADsClass_containment_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    container_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_container_get(),
            ComRetval = comConversion::toComBoolean(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = comDomains::true_comBoolean
        end try.

clauses
    container_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = comConversion::toBoolean(ComRetval),
            implementation_fact:iADsClass_container_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    helpFileName_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsClass_helpFileName_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    helpFileName_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsClass_helpFileName_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    helpFileContext_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsClass_helpFileContext_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    helpFileContext_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsClass_helpFileContext_put(ComRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    qualifiers(PpQualifiers) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpQualifiers = implementation_fact:iADsClass_qualifiers(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpQualifiers = iADsCollection_native::null
        end try.

end implement iADsClass_export
