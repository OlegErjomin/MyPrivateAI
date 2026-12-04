/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsPropertyList_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsPropertyList_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsPropertyList_native::iid),
                iADsPropertyList_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsPropertyList_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iADsPropertyList_native::iid, TraceId).

clauses
    propertyCount_get(PlCount) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PlCount = implementation_fact:iADsPropertyList_propertyCount_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PlCount = 0
        end try.

clauses
    next(ComPVariant) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPVariant = implementation_fact:iADsPropertyList_next(),
            variant::fillCOMVariant(PrologPVariant, ComPVariant),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    skip(ComCElements) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPropertyList_skip(ComCElements),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    reset() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPropertyList_reset(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    item(ComVarIndex, ComPVariant) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarIndex = variant::toVariantAndClear(ComVarIndex, comMemory::keep),
            PrologPVariant = implementation_fact:iADsPropertyList_item(PrologVarIndex),
            variant::fillCOMVariant(PrologPVariant, ComPVariant),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getPropertyItem(ComBstrName, ComLnADsType, ComPVariant) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologPVariant = implementation_fact:iADsPropertyList_getPropertyItem(PrologBstrName, ComLnADsType),
            variant::fillCOMVariant(PrologPVariant, ComPVariant),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    putPropertyItem(ComVarData) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarData = variant::toVariantAndClear(ComVarData, comMemory::keep),
            implementation_fact:iADsPropertyList_putPropertyItem(PrologVarData),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    resetPropertyItem(ComVarEntry) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologVarEntry = variant::toVariantAndClear(ComVarEntry, comMemory::keep),
            implementation_fact:iADsPropertyList_resetPropertyItem(PrologVarEntry),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    purgePropertyList() = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iADsPropertyList_purgePropertyList(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsPropertyList_export
