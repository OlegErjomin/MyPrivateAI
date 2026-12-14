/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsSyntax_import inherits iADs_import

facts
    native : iADsSyntax_native.

clauses
    newComponent(ComponentClassID) :-
        IADsSyntax_native = uncheckedConvert(iADsSyntax_native, comCreation::createInstance(ComponentClassID, iADsSyntax_native::iid)),
        new(IADsSyntax_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsSyntax_native, Interface:queryInterface(iADsSyntax_native::iid)), comMemory::release).

clauses
    new(IADsSyntax_native) :-
        new(IADsSyntax_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsSyntax_import, ::null) :-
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
    oleAutoDataType() = Retval :-
        VipHR000 = native:oleAutoDataType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSyntax_native::iid, native, []).

clauses
    oleAutoDataType(Retval) :-
        VipHR000 = native:oleAutoDataType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsSyntax_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsSyntax_native() = uncheckedConvert(iADsSyntax_native, getIUnknown()).

end implement iADsSyntax_import
