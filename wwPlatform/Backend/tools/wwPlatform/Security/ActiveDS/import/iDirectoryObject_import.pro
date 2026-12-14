/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iDirectoryObject_import inherits comInterface
    open activeds_types

facts
    native : iDirectoryObject_native.

clauses
    newComponent(ComponentClassID) :-
        IDirectoryObject_native =
            uncheckedConvert(iDirectoryObject_native, comCreation::createInstance(ComponentClassID, iDirectoryObject_native::iid)),
        new(IDirectoryObject_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iDirectoryObject_native, Interface:queryInterface(iDirectoryObject_native::iid)), comMemory::release).

clauses
    new(IDirectoryObject_native) :-
        new(IDirectoryObject_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iDirectoryObject_import, ::null) :-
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
    getObjectInformation(PrologPpObjInfo) :-
        VipHR000 = native:getObjectInformation(ComPpObjInfo),
        comExceptionCheck::check2(VipHR000, iDirectoryObject_native::iid, native, []),
        PrologPpObjInfo = comToProlog_structads_object_info(ComPpObjInfo, comMemory::release).

clauses
    getObjectAttributes(PAttributeNames, DwNumberAttributes, PrologPpAttributeEntries, PdwNumAttributesReturned) :-
        VipHR000 = native:getObjectAttributes(PAttributeNames, DwNumberAttributes, ComPpAttributeEntries, PdwNumAttributesReturned),
        comExceptionCheck::check2(VipHR000, iDirectoryObject_native::iid, native,
            [core::namedValue("DwNumberAttributes", core::unsigned(DwNumberAttributes))]),
        PrologPpAttributeEntries = comToProlog_structads_attr_info(ComPpAttributeEntries, comMemory::release).

clauses
    setObjectAttributes(PrologPAttributeEntries, DwNumAttributes, PdwNumAttributesModified) :-
        ComPAttributeEntries = prologToCom_structads_attr_info(PrologPAttributeEntries),
        VipHR000 = native:setObjectAttributes(ComPAttributeEntries, DwNumAttributes, PdwNumAttributesModified),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPAttributeEntries)),
        comExceptionCheck::check2(VipHR000, iDirectoryObject_native::iid, native,
            [core::namedValue("DwNumAttributes", core::unsigned(DwNumAttributes))]).

clauses
    createDSObject(PszRDNName, PrologPAttributeEntries, DwNumAttributes, PpObject) :-
        ComPAttributeEntries = prologToCom_structads_attr_info(PrologPAttributeEntries),
        VipHR000 = native:createDSObject(PszRDNName, ComPAttributeEntries, DwNumAttributes, PpObject),
        comMemory::taskMemFree(uncheckedConvert(pointer, ComPAttributeEntries)),
        comExceptionCheck::check2(VipHR000, iDirectoryObject_native::iid, native,
            [core::namedValue("PszRDNName", core::string(PszRDNName)), core::namedValue("DwNumAttributes", core::unsigned(DwNumAttributes))]).

clauses
    deleteDSObject(PszRDNName) :-
        VipHR000 = native:deleteDSObject(PszRDNName),
        comExceptionCheck::check2(VipHR000, iDirectoryObject_native::iid, native, [core::namedValue("PszRDNName", core::string(PszRDNName))]).

clauses
    iDirectoryObject_native() = uncheckedConvert(iDirectoryObject_native, getIUnknown()).

end implement iDirectoryObject_import
