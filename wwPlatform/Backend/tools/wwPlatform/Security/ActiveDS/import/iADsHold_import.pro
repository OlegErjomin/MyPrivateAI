/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsHold_import inherits comDispInterface

facts
    native : iADsHold_native.

clauses
    newComponent(ComponentClassID) :-
        IADsHold_native = uncheckedConvert(iADsHold_native, comCreation::createInstance(ComponentClassID, iADsHold_native::iid)),
        new(IADsHold_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsHold_native, Interface:queryInterface(iADsHold_native::iid)), comMemory::release).

clauses
    new(IADsHold_native) :-
        new(IADsHold_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsHold_import, ::null) :-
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
    objectName() = PrologRetval :-
        VipHR000 = native:objectName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsHold_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    objectName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:objectName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsHold_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    amount() = Retval :-
        VipHR000 = native:amount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsHold_native::iid, native, []).

clauses
    amount(Retval) :-
        VipHR000 = native:amount_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsHold_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsHold_native() = uncheckedConvert(iADsHold_native, getIUnknown()).

end implement iADsHold_import
