/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsOctetList_import inherits comDispInterface

facts
    native : iADsOctetList_native.

clauses
    newComponent(ComponentClassID) :-
        IADsOctetList_native = uncheckedConvert(iADsOctetList_native, comCreation::createInstance(ComponentClassID, iADsOctetList_native::iid)),
        new(IADsOctetList_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsOctetList_native, Interface:queryInterface(iADsOctetList_native::iid)), comMemory::release).

clauses
    new(IADsOctetList_native) :-
        new(IADsOctetList_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsOctetList_import, ::null) :-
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
    octetList() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:octetList_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsOctetList_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    octetList(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:octetList_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsOctetList_native::iid, native, []).

clauses
    iADsOctetList_native() = uncheckedConvert(iADsOctetList_native, getIUnknown()).

end implement iADsOctetList_import
