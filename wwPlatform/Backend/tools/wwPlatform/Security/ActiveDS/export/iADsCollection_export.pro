/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsCollection_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsCollection_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsCollection_native::iid),
                iADsCollection_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsCollection_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsCollection_native::iid,
            TraceId).

clauses
    predicatenewEnum_get(PpEnumerator) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpEnumerator = implementation_fact:iADsCollection_predicatenewEnum_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpEnumerator = iUnknown::null
        end try.

clauses
    add(ComBstrName, ComVItem) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologVItem = variant::toVariantAndClear(ComVItem, comMemory::keep),
            implementation_fact:iADsCollection_add(PrologBstrName, PrologVItem),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    remove(ComBstrItemToBeRemoved) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrItemToBeRemoved = basicString::toString(ComBstrItemToBeRemoved),
            implementation_fact:iADsCollection_remove(PrologBstrItemToBeRemoved),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getObject(ComBstrName, ComPvItem) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrName = basicString::toString(ComBstrName),
            PrologPvItem = implementation_fact:iADsCollection_getObject(PrologBstrName),
            variant::fillCOMVariant(PrologPvItem, ComPvItem),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsCollection_export
