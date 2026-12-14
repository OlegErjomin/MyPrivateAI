/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsDNWithString_import inherits comDispInterface

facts
    native : iADsDNWithString_native.

clauses
    newComponent(ComponentClassID) :-
        IADsDNWithString_native =
            uncheckedConvert(iADsDNWithString_native, comCreation::createInstance(ComponentClassID, iADsDNWithString_native::iid)),
        new(IADsDNWithString_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsDNWithString_native, Interface:queryInterface(iADsDNWithString_native::iid)), comMemory::release).

clauses
    new(IADsDNWithString_native) :-
        new(IADsDNWithString_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsDNWithString_import, ::null) :-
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
    stringValue() = PrologRetval :-
        VipHR000 = native:stringValue_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithString_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    stringValue(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:stringValue_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithString_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    dNString() = PrologRetval :-
        VipHR000 = native:dNString_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithString_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    dNString(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:dNString_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDNWithString_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsDNWithString_native() = uncheckedConvert(iADsDNWithString_native, getIUnknown()).

end implement iADsDNWithString_import
