/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsO_import inherits iADs_import

facts
    native : iADsO_native.

clauses
    newComponent(ComponentClassID) :-
        IADsO_native = uncheckedConvert(iADsO_native, comCreation::createInstance(ComponentClassID, iADsO_native::iid)),
        new(IADsO_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsO_native, Interface:queryInterface(iADsO_native::iid)), comMemory::release).

clauses
    new(IADsO_native) :-
        new(IADsO_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsO_import, ::null) :-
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
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    localityName() = PrologRetval :-
        VipHR000 = native:localityName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    localityName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:localityName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    postalAddress() = PrologRetval :-
        VipHR000 = native:postalAddress_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    postalAddress(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:postalAddress_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    telephoneNumber() = PrologRetval :-
        VipHR000 = native:telephoneNumber_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    telephoneNumber(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:telephoneNumber_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    faxNumber() = PrologRetval :-
        VipHR000 = native:faxNumber_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    faxNumber(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:faxNumber_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    seeAlso() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:seeAlso_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    seeAlso(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:seeAlso_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsO_native::iid, native, []).

clauses
    iADsO_native() = uncheckedConvert(iADsO_native, getIUnknown()).

end implement iADsO_import
