/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsLargeInteger_import inherits comDispInterface

facts
    native : iADsLargeInteger_native.

clauses
    newComponent(ComponentClassID) :-
        IADsLargeInteger_native =
            uncheckedConvert(iADsLargeInteger_native, comCreation::createInstance(ComponentClassID, iADsLargeInteger_native::iid)),
        new(IADsLargeInteger_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsLargeInteger_native, Interface:queryInterface(iADsLargeInteger_native::iid)), comMemory::release).

clauses
    new(IADsLargeInteger_native) :-
        new(IADsLargeInteger_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsLargeInteger_import, ::null) :-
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
    highPart() = Retval :-
        VipHR000 = native:highPart_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsLargeInteger_native::iid, native, []).

clauses
    highPart(Retval) :-
        VipHR000 = native:highPart_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsLargeInteger_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    lowPart() = Retval :-
        VipHR000 = native:lowPart_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsLargeInteger_native::iid, native, []).

clauses
    lowPart(Retval) :-
        VipHR000 = native:lowPart_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsLargeInteger_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsLargeInteger_native() = uncheckedConvert(iADsLargeInteger_native, getIUnknown()).

end implement iADsLargeInteger_import
