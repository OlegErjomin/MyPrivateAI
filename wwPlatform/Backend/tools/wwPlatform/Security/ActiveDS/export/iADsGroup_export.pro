/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iADsGroup_export
    inherits iADs_export
    open activeds_types

facts
    implementation_fact : iADsGroup_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        UnknownManager = unknownManager::newEventSink(),
        IDispatch =
            dispatch::new(UnknownManager, iUnknown::null, typeLibrary::interfaceInfo(iADsGroup_native::iid), iADsGroup_native::iid, This),
        newComponentInterface(UnknownManager, IDispatch, Implementation).

clauses
    newComponentInterface(UnknownManager, IDispatch, Implementation) :-
        iADs_export::newComponentInterface(UnknownManager, IDispatch, Implementation),
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iADsGroup_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(), iADsGroup_native::iid,
            TraceId).

clauses
    description_get(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = implementation_fact:iADsGroup_description_get(),
            ComRetval = basicString::toBstr(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComRetval = uncheckedConvert(comDomains::bstr, ::null)
        end try.

clauses
    description_put(ComRetval) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologRetval = basicString::toString(ComRetval),
            implementation_fact:iADsGroup_description_put(PrologRetval),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    members(PpMembers) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PpMembers = implementation_fact:iADsGroup_members(),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpMembers = iADsMembers_native::null
        end try.

clauses
    isMember(ComBstrMember, ComBMember) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrMember = basicString::toString(ComBstrMember),
            PrologBMember = implementation_fact:iADsGroup_isMember(PrologBstrMember),
            ComBMember = comConversion::toComBoolean(PrologBMember),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComBMember = comDomains::true_comBoolean
        end try.

clauses
    add(ComBstrNewItem) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrNewItem = basicString::toString(ComBstrNewItem),
            implementation_fact:iADsGroup_add(PrologBstrNewItem),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    remove(ComBstrItemToBeRemoved) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologBstrItemToBeRemoved = basicString::toString(ComBstrItemToBeRemoved),
            implementation_fact:iADsGroup_remove(PrologBstrItemToBeRemoved),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iADsGroup_export
