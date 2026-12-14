/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsMembers_import inherits comDispInterface

facts
    native : iADsMembers_native.

clauses
    newComponent(ComponentClassID) :-
        IADsMembers_native = uncheckedConvert(iADsMembers_native, comCreation::createInstance(ComponentClassID, iADsMembers_native::iid)),
        new(IADsMembers_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsMembers_native, Interface:queryInterface(iADsMembers_native::iid)), comMemory::release).

clauses
    new(IADsMembers_native) :-
        new(IADsMembers_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsMembers_import, ::null) :-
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
    count() = PlCount :-
        VipHR000 = native:count_get(PlCount),
        comExceptionCheck::check2(VipHR000, iADsMembers_native::iid, native, []).

clauses
    predicatenewEnum() = PpEnumerator :-
        VipHR000 = native:predicatenewEnum_get(PpEnumerator),
        comExceptionCheck::check2(VipHR000, iADsMembers_native::iid, native, []).

clauses
    filter() = PrologPvFilter :-
        ComPvFilter = variant::allocateComVariant(),
        VipHR000 = native:filter_get(ComPvFilter),
        comExceptionCheck::check2(VipHR000, iADsMembers_native::iid, native, []),
        PrologPvFilter = variant::toVariantAndClear(ComPvFilter, comMemory::release).

clauses
    filter(PrologPvFilter) :-
        ComPvFilter = variant::toCOMVariant(PrologPvFilter),
        VipHR000 = native:filter_put(ComPvFilter),
        variant::clear(ComPvFilter, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsMembers_native::iid, native, []).

clauses
    iADsMembers_native() = uncheckedConvert(iADsMembers_native, getIUnknown()).

end implement iADsMembers_import
