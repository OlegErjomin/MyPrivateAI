/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsContainer_export
    open activeds_types
    delegate interface iDispatch to iDispatch_fact

facts
    implementation_fact : iADsContainer_impl.
    unknownManager_fact : unknownManager.
    iDispatch_fact : iDispatch.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsContainer_native::iid), iADsContainer_native::iid,
                This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iDispatch_fact := IDispatch,
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsContainer_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsContainer_native::iid,
            TraceId).

clauses
    count_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsContainer_count_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = 0
        end try.

clauses
    predicatenewEnum_get(Retval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            Retval = implementation_fact:iADsContainer_predicatenewEnum_get(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            Retval = iUnknown::null
        end try.

clauses
    filter_get(ComPVar) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPVar = implementation_fact:iADsContainer_filter_get(),
            variant::fillCOMVariant(PrologPVar, ComPVar),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    filter_put(ComPVar) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPVar = variant::toVariantAndClear(ComPVar, comMemory::keep),
            implementation_fact:iADsContainer_filter_put(PrologPVar),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    hints_get(ComPvFilter) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvFilter = implementation_fact:iADsContainer_hints_get(),
            variant::fillCOMVariant(PrologPvFilter, ComPvFilter),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    hints_put(ComPvFilter) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPvFilter = variant::toVariantAndClear(ComPvFilter, comMemory::keep),
            implementation_fact:iADsContainer_hints_put(PrologPvFilter),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    getObject(ComClassName, ComRelativeName, PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologClassName = basicString::toString(ComClassName),
            PrologRelativeName = basicString::toString(ComRelativeName),
            PpObject = implementation_fact:iADsContainer_getObject(PrologClassName, PrologRelativeName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

clauses
    create(ComClassName, ComRelativeName, PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologClassName = basicString::toString(ComClassName),
            PrologRelativeName = basicString::toString(ComRelativeName),
            PpObject = implementation_fact:iADsContainer_create(PrologClassName, PrologRelativeName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

clauses
    delete(ComBstrClassName, ComBstrRelativeName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrClassName = basicString::toString(ComBstrClassName),
            PrologBstrRelativeName = basicString::toString(ComBstrRelativeName),
            implementation_fact:iADsContainer_delete(PrologBstrClassName, PrologBstrRelativeName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    copyHere(ComSourceName, ComNewName, PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologSourceName = basicString::toString(ComSourceName),
            PrologNewName = basicString::toString(ComNewName),
            PpObject = implementation_fact:iADsContainer_copyHere(PrologSourceName, PrologNewName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

clauses
    moveHere(ComSourceName, ComNewName, PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologSourceName = basicString::toString(ComSourceName),
            PrologNewName = basicString::toString(ComNewName),
            PpObject = implementation_fact:iADsContainer_moveHere(PrologSourceName, PrologNewName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

end implement iADsContainer_export
