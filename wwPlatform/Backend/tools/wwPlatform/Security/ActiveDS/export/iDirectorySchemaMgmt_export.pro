/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

implement iDirectorySchemaMgmt_export
    open activeds_types
    delegate interface iUnknown to unknownManager_fact

facts
    implementation_fact : iDirectorySchemaMgmt_impl.
    unknownManager_fact : unknownManager.

clauses
    newEventSink(Implementation) :-
        newComponentInterface(unknownManager::newEventSink(), Implementation).

clauses
    newComponentInterface(UnknownManager, Implementation) :-
        unknownManager_fact := UnknownManager,
        implementation_fact := Implementation,
        UnknownManager:addInterface(iDirectorySchemaMgmt_native::iid, This).

predicates
    catchHandler : (exception::traceId TraceId) -> core::hResult HResult.

clauses
    catchHandler(TraceId) = comExceptionCheck::processTraceId(unknownManager_fact:getSupportErrorInfoManager(),
            iDirectorySchemaMgmt_native::iid, TraceId).

clauses
    enumAttributes(ComPpszAttrNames, ComDwNumAttributes, ComPpAttrDefinition, ComPdwNumAttributes) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySchemaMgmt_enumAttributes(
                ComPpszAttrNames,
                ComDwNumAttributes,
                uncheckedConvert(activeds_types::pStructads_attr_def,ComPpAttrDefinition),
                ComPdwNumAttributes),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    createAttributeDefinition(ComPszAttributeName, ComPAttributeDefinition) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszAttributeName = comMemory::freestring(ComPszAttributeName, comMemory::keep),
            PrologPAttributeDefinition = comToProlog_structads_attr_def(ComPAttributeDefinition, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_createAttributeDefinition(PrologPszAttributeName, PrologPAttributeDefinition),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    writeAttributeDefinition(ComPszAttributeName, ComPAttributeDefinition) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszAttributeName = comMemory::freestring(ComPszAttributeName, comMemory::keep),
            PrologPAttributeDefinition = comToProlog_structads_attr_def(ComPAttributeDefinition, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_writeAttributeDefinition(PrologPszAttributeName, PrologPAttributeDefinition),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    deleteAttributeDefinition(ComPszAttributeName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszAttributeName = comMemory::freestring(ComPszAttributeName, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_deleteAttributeDefinition(PrologPszAttributeName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    enumClasses(ComPpszClassNames, ComDwNumClasses, ComPpClassDefinition, ComPdwNumClasses) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            implementation_fact:iDirectorySchemaMgmt_enumClasses(
                ComPpszClassNames,
                ComDwNumClasses,
                uncheckedConvert(activeds_types::pStructads_class_def,ComPpClassDefinition),
                ComPdwNumClasses),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    writeClassDefinition(ComPszClassName, ComPClassDefinition) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszClassName = comMemory::freestring(ComPszClassName, comMemory::keep),
            PrologPClassDefinition = comToProlog_structads_class_def(ComPClassDefinition, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_writeClassDefinition(PrologPszClassName, PrologPClassDefinition),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    createClassDefinition(ComPszClassName, ComPClassDefinition) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszClassName = comMemory::freestring(ComPszClassName, comMemory::keep),
            PrologPClassDefinition = comToProlog_structads_class_def(ComPClassDefinition, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_createClassDefinition(PrologPszClassName, PrologPClassDefinition),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

clauses
    deleteClassDefinition(ComPszClassName) = VipHR000 :-
        memory::threadAttachCurrent(),
        try
            PrologPszClassName = comMemory::freestring(ComPszClassName, comMemory::keep),
            implementation_fact:iDirectorySchemaMgmt_deleteClassDefinition(PrologPszClassName),
            VipHR000 = winErrors::s_ok
        catch TraceId do
            VipHR000 = catchHandler(TraceId)
        end try.

end implement iDirectorySchemaMgmt_export
