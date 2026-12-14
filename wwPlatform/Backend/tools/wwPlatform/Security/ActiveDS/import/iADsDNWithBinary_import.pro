/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsDNWithBinary_import inherits comDispInterface

facts
    native : iADsDNWithBinary_native.

clauses
    newComponent(ComponentClassID) :-
        IADsDNWithBinary_native =
            uncheckedConvert(iADsDNWithBinary_native, comCreation::createInstance(ComponentClassID, iADsDNWithBinary_native::iid)),
        new(IADsDNWithBinary_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsDNWithBinary_native, Interface:queryInterface(iADsDNWithBinary_native::iid)), comMemory::release).

clauses
    new(IADsDNWithBinary_native) :-
        new(IADsDNWithBinary_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsDNWithBinary_import, ::null) :-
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
    binaryValue() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:binaryValue_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithBinary_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    binaryValue(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:binaryValue_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsDNWithBinary_native::iid, native, []).

clauses
    dNString() = PrologRetval :-
        VipHR000 = native:dNString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithBinary_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    dNString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:dNString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithBinary_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsDNWithBinary_native() = uncheckedConvert(iADsDNWithBinary_native, getIUnknown()).

end implement iADsDNWithBinary_import
