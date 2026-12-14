/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsFaxNumber_import inherits comDispInterface

facts
    native : iADsFaxNumber_native.

clauses
    newComponent(ComponentClassID) :-
        IADsFaxNumber_native = uncheckedConvert(iADsFaxNumber_native, comCreation::createInstance(ComponentClassID, iADsFaxNumber_native::iid)),
        new(IADsFaxNumber_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsFaxNumber_native, Interface:queryInterface(iADsFaxNumber_native::iid)), comMemory::release).

clauses
    new(IADsFaxNumber_native) :-
        new(IADsFaxNumber_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsFaxNumber_import, ::null) :-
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
    telephoneNumber() = PrologRetval :-
        VipHR000 = native:telephoneNumber_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFaxNumber_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    telephoneNumber(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:telephoneNumber_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFaxNumber_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    parameters() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:parameters_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFaxNumber_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    parameters(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:parameters_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsFaxNumber_native::iid, native, []).

clauses
    iADsFaxNumber_native() = uncheckedConvert(iADsFaxNumber_native, getIUnknown()).

end implement iADsFaxNumber_import
