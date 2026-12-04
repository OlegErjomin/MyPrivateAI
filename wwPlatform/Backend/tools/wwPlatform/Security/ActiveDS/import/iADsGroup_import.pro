/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsGroup_import inherits iADs_import

facts
    native : iADsGroup_native.

clauses
    newComponent(ComponentClassID) :-
        IADsGroup_native = uncheckedConvert(iADsGroup_native, comCreation::createInstance(ComponentClassID, iADsGroup_native::iid)),
        new(IADsGroup_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsGroup_native, Interface:queryInterface(iADsGroup_native::iid)), comMemory::release).

clauses
    new(IADsGroup_native) :-
        new(IADsGroup_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsGroup_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        iADs_import::new(Native, Release).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    members() = PrologPpMembers :-
        VipHR000 = native:members(ComPpMembers),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native, []),
        PrologPpMembers = iADsMembers_import::newOrNull(ComPpMembers, comMemory::release).

clauses
    isMember(PrologBstrMember) = PrologBMember :-
        ComBstrMember = basicString::toBstr(PrologBstrMember),
        VipHR000 = native:isMember(ComBstrMember, ComBMember),
        basicString::release(ComBstrMember),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native, [core::namedValue("BstrMember", core::string(PrologBstrMember))]),
        PrologBMember = comConversion::toBoolean(ComBMember).

clauses
    add(PrologBstrNewItem) :-
        ComBstrNewItem = basicString::toBstr(PrologBstrNewItem),
        VipHR000 = native:add(ComBstrNewItem),
        basicString::release(ComBstrNewItem),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native, [core::namedValue("BstrNewItem", core::string(PrologBstrNewItem))]).

clauses
    remove(PrologBstrItemToBeRemoved) :-
        ComBstrItemToBeRemoved = basicString::toBstr(PrologBstrItemToBeRemoved),
        VipHR000 = native:remove(ComBstrItemToBeRemoved),
        basicString::release(ComBstrItemToBeRemoved),
        comExceptionCheck::check2(VipHR000, iADsGroup_native::iid, native,
            [core::namedValue("BstrItemToBeRemoved", core::string(PrologBstrItemToBeRemoved))]).

clauses
    iADsGroup_native() = uncheckedConvert(iADsGroup_native, getIUnknown()).

end implement iADsGroup_import
