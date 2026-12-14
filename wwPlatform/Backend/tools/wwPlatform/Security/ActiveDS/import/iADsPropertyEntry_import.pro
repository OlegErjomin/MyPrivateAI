/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPropertyEntry_import inherits comDispInterface

facts
    native : iADsPropertyEntry_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPropertyEntry_native =
            uncheckedConvert(iADsPropertyEntry_native, comCreation::createInstance(ComponentClassID, iADsPropertyEntry_native::iid)),
        new(IADsPropertyEntry_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPropertyEntry_native, Interface:queryInterface(iADsPropertyEntry_native::iid)), comMemory::release).

clauses
    new(IADsPropertyEntry_native) :-
        new(IADsPropertyEntry_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPropertyEntry_import, ::null) :-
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
    clear() :-
        VipHR000 = native:clear(),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []).

clauses
    name() = PrologRetval :-
        VipHR000 = native:name_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    name(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:name_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    aDsType() = Retval :-
        VipHR000 = native:aDsType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []).

clauses
    aDsType(Retval) :-
        VipHR000 = native:aDsType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    controlCode() = Retval :-
        VipHR000 = native:controlCode_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []).

clauses
    controlCode(Retval) :-
        VipHR000 = native:controlCode_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    values() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:values_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    values(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:values_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPropertyEntry_native::iid, native, []).

clauses
    iADsPropertyEntry_native() = uncheckedConvert(iADsPropertyEntry_native, getIUnknown()).

end implement iADsPropertyEntry_import
