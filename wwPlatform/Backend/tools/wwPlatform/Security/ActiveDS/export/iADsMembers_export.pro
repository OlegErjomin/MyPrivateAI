/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsMembers_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsMembers_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsMembers_native::iid), iADsMembers_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsMembers_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsMembers_native::iid,
            TraceId).

clauses
    count_get(PlCount) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PlCount = implementation_fact:iADsMembers_count_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PlCount = 0
        end try.

clauses
    predicatenewEnum_get(PpEnumerator) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpEnumerator = implementation_fact:iADsMembers_predicatenewEnum_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpEnumerator = iUnknown::null
        end try.

clauses
    filter_get(ComPvFilter) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvFilter = implementation_fact:iADsMembers_filter_get(),
            variant::fillCOMVariant(PrologPvFilter, ComPvFilter),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    filter_put(ComPvFilter) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvFilter = variant::toVariantAndClear(ComPvFilter, comMemory::keep),
            implementation_fact:iADsMembers_filter_put(PrologPvFilter),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsMembers_export
