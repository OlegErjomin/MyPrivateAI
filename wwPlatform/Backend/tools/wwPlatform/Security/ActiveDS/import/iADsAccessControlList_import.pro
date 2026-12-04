/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsAccessControlList_import inherits comDispInterface

facts
    native : iADsAccessControlList_native.

clauses
    newComponent(ComponentClassID) :-
        IADsAccessControlList_native =
            uncheckedConvert(iADsAccessControlList_native, comCreation::createInstance(ComponentClassID, iADsAccessControlList_native::iid)),
        new(IADsAccessControlList_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsAccessControlList_native, Interface:queryInterface(iADsAccessControlList_native::iid)), comMemory::release).

clauses
    new(IADsAccessControlList_native) :-
        new(IADsAccessControlList_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsAccessControlList_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comDispInterface::new(Native, Release).

clauses
    aclRevision() = Retval :-
        VipHR000 = native:aclRevision_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    aclRevision(Retval) :-
        VipHR000 = native:aclRevision_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    aceCount() = Retval :-
        VipHR000 = native:aceCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    aceCount(Retval) :-
        VipHR000 = native:aceCount_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    addAce(PAccessControlEntry) :-
        VipHR000 = native:addAce(PAccessControlEntry),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    removeAce(PAccessControlEntry) :-
        VipHR000 = native:removeAce(PAccessControlEntry),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    copyAccessList() = PpAccessControlList :-
        VipHR000 = native:copyAccessList(PpAccessControlList),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    predicatenewEnum() = Retval :-
        VipHR000 = native:predicatenewEnum_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsAccessControlList_native::iid, native, []).

clauses
    iADsAccessControlList_native() = uncheckedConvert(iADsAccessControlList_native, getIUnknown()).

end implement iADsAccessControlList_import
