/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsLocality_import inherits iADs_import

facts
    native : iADsLocality_native.

clauses
    newComponent(ComponentClassID) :-
        IADsLocality_native = uncheckedConvert(iADsLocality_native, comCreation::createInstance(ComponentClassID, iADsLocality_native::iid)),
        new(IADsLocality_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsLocality_native, Interface:queryInterface(iADsLocality_native::iid)), comMemory::release).

clauses
    new(IADsLocality_native) :-
        new(IADsLocality_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsLocality_import, ::null) :-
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
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    localityName() = PrologRetval :-
        VipHR000 = native:localityName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    localityName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:localityName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    postalAddress() = PrologRetval :-
        VipHR000 = native:postalAddress_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    postalAddress(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:postalAddress_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    seeAlso() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:seeAlso_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    seeAlso(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:seeAlso_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsLocality_native::iid, native, []).

clauses
    iADsLocality_native() = uncheckedConvert(iADsLocality_native, getIUnknown()).

end implement iADsLocality_import
