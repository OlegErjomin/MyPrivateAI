/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iDirectorySchemaMgmt_import inherits comInterface
    open activeds_types

facts
    native : iDirectorySchemaMgmt_native.

clauses
    newComponent(ComponentClassID) :-
        IDirectorySchemaMgmt_native =
            uncheckedConvert(iDirectorySchemaMgmt_native, comCreation::createInstance(ComponentClassID, iDirectorySchemaMgmt_native::iid)),
        new(IDirectorySchemaMgmt_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iDirectorySchemaMgmt_native, Interface:queryInterface(iDirectorySchemaMgmt_native::iid)), comMemory::release).

clauses
    new(IDirectorySchemaMgmt_native) :-
        new(IDirectorySchemaMgmt_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iDirectorySchemaMgmt_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comInterface::new(Native, Release).

clauses
    enumAttributes(PpszAttrNames, DwNumAttributes, PpAttrDefinition, PdwNumAttributes) :-
        VipHR000 =
            native:enumAttributes(PpszAttrNames, DwNumAttributes, uncheckedConvert(activeds_types::pComAds_attr_def, PpAttrDefinition),
                PdwNumAttributes),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native,
            [core::namedValue("DwNumAttributes", core::unsigned(DwNumAttributes))]).

clauses
    createAttributeDefinition(PszAttributeName, PrologPAttributeDefinition) :-
        ComPAttributeDefinition = prologToCom_structads_attr_def(PrologPAttributeDefinition),
        VipHR000 = native:createAttributeDefinition(PszAttributeName, ComPAttributeDefinition),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPAttributeDefinition)),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native,
            [core::namedValue("PszAttributeName", core::string(PszAttributeName))]).

clauses
    writeAttributeDefinition(PszAttributeName, PrologPAttributeDefinition) :-
        ComPAttributeDefinition = prologToCom_structads_attr_def(PrologPAttributeDefinition),
        VipHR000 = native:writeAttributeDefinition(PszAttributeName, ComPAttributeDefinition),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPAttributeDefinition)),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native,
            [core::namedValue("PszAttributeName", core::string(PszAttributeName))]).

clauses
    deleteAttributeDefinition(PszAttributeName) :-
        VipHR000 = native:deleteAttributeDefinition(PszAttributeName),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native,
            [core::namedValue("PszAttributeName", core::string(PszAttributeName))]).

clauses
    enumClasses(PpszClassNames, DwNumClasses, PpClassDefinition, PdwNumClasses) :-
        VipHR000 =
            native:enumClasses(PpszClassNames, DwNumClasses, uncheckedConvert(activeds_types::pComAds_class_def, PpClassDefinition), PdwNumClasses),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native,
            [core::namedValue("DwNumClasses", core::unsigned(DwNumClasses))]).

clauses
    writeClassDefinition(PszClassName, PrologPClassDefinition) :-
        ComPClassDefinition = prologToCom_structads_class_def(PrologPClassDefinition),
        VipHR000 = native:writeClassDefinition(PszClassName, ComPClassDefinition),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPClassDefinition)),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native, [core::namedValue("PszClassName", core::string(PszClassName))]).

clauses
    createClassDefinition(PszClassName, PrologPClassDefinition) :-
        ComPClassDefinition = prologToCom_structads_class_def(PrologPClassDefinition),
        VipHR000 = native:createClassDefinition(PszClassName, ComPClassDefinition),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPClassDefinition)),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native, [core::namedValue("PszClassName", core::string(PszClassName))]).

clauses
    deleteClassDefinition(PszClassName) :-
        VipHR000 = native:deleteClassDefinition(PszClassName),
        comExceptionCheck::check2(VipHR000, iDirectorySchemaMgmt_native::iid, native, [core::namedValue("PszClassName", core::string(PszClassName))]).

clauses
    iDirectorySchemaMgmt_native() = uncheckedConvert(iDirectorySchemaMgmt_native, getIUnknown()).

end implement iDirectorySchemaMgmt_import
