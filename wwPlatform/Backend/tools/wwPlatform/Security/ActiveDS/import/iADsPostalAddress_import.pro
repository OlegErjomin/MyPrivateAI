/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPostalAddress_import inherits comDispInterface

facts
    native : iADsPostalAddress_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPostalAddress_native =
            uncheckedConvert(iADsPostalAddress_native, comCreation::createInstance(ComponentClassID, iADsPostalAddress_native::iid)),
        new(IADsPostalAddress_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPostalAddress_native, Interface:queryInterface(iADsPostalAddress_native::iid)), comMemory::release).

clauses
    new(IADsPostalAddress_native) :-
        new(IADsPostalAddress_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPostalAddress_import, ::null) :-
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
    postalAddress() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:postalAddress_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPostalAddress_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    postalAddress(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:postalAddress_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPostalAddress_native::iid, native, []).

clauses
    iADsPostalAddress_native() = uncheckedConvert(iADsPostalAddress_native, getIUnknown()).

end implement iADsPostalAddress_import
