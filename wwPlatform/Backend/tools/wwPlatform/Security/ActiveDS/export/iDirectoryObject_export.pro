/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iDirectoryObject_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iDirectoryObject_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iDirectoryObject_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iDirectoryObject_native::iid, TraceId).

clauses
    getObjectInformation(ComPpObjInfo) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectoryObject_getObjectInformation(PrologPpObjInfo),
            ComPpObjInfo = prologToCom_structads_object_info(PrologPpObjInfo),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPpObjInfo = uncheckedConvert(comAds_object_info, ::null)
        end try.

clauses
    getObjectAttributes(ComPAttributeNames, ComDwNumberAttributes, ComPpAttributeEntries, PdwNumAttributesReturned) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectoryObject_getObjectAttributes(ComPAttributeNames, ComDwNumberAttributes, PrologPpAttributeEntries,
                PdwNumAttributesReturned),
            ComPpAttributeEntries = prologToCom_structads_attr_info(PrologPpAttributeEntries),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            ComPpAttributeEntries = uncheckedConvert(comAds_attr_info, ::null),
            PdwNumAttributesReturned = 0
        end try.

clauses
    setObjectAttributes(ComPAttributeEntries, ComDwNumAttributes, PdwNumAttributesModified) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPAttributeEntries = comToProlog_structads_attr_info(ComPAttributeEntries, comMemory::keep),
            implementation_fact:iDirectoryObject_setObjectAttributes(PrologPAttributeEntries, ComDwNumAttributes, PdwNumAttributesModified),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PdwNumAttributesModified = 0
        end try.

clauses
    createDSObject(ComPszRDNName, ComPAttributeEntries, ComDwNumAttributes, PpObject) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszRDNName = comMemory::freestring(ComPszRDNName, comMemory::keep),
            PrologPAttributeEntries = comToProlog_structads_attr_info(ComPAttributeEntries, comMemory::keep),
            implementation_fact:iDirectoryObject_createDSObject(PrologPszRDNName, PrologPAttributeEntries, ComDwNumAttributes, PpObject),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId),
            PpObject = iDispatch::null
        end try.

clauses
    deleteDSObject(ComPszRDNName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszRDNName = comMemory::freestring(ComPszRDNName, comMemory::keep),
            implementation_fact:iDirectoryObject_deleteDSObject(PrologPszRDNName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iDirectoryObject_export
