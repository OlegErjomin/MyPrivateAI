/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsEmail_import inherits comDispInterface

facts
    native : iADsEmail_native.

clauses
    newComponent(ComponentClassID) :-
        IADsEmail_native = uncheckedConvert(iADsEmail_native, comCreation::createInstance(ComponentClassID, iADsEmail_native::iid)),
        new(IADsEmail_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsEmail_native, Interface:queryInterface(iADsEmail_native::iid)), comMemory::release).

clauses
    new(IADsEmail_native) :-
        new(IADsEmail_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsEmail_import, ::null) :-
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
    type() = Retval :-
        VipHR000 = native:type_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsEmail_native::iid, native, []).

clauses
    type(Retval) :-
        VipHR000 = native:type_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsEmail_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    address() = PrologRetval :-
        VipHR000 = native:address_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsEmail_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    address(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:address_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsEmail_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsEmail_native() = uncheckedConvert(iADsEmail_native, getIUnknown()).

end implement iADsEmail_import
