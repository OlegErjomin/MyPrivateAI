/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsTimestamp_import inherits comDispInterface

facts
    native : iADsTimestamp_native.

clauses
    newComponent(ComponentClassID) :-
        IADsTimestamp_native = uncheckedConvert(iADsTimestamp_native, comCreation::createInstance(ComponentClassID, iADsTimestamp_native::iid)),
        new(IADsTimestamp_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsTimestamp_native, Interface:queryInterface(iADsTimestamp_native::iid)), comMemory::release).

clauses
    new(IADsTimestamp_native) :-
        new(IADsTimestamp_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsTimestamp_import, ::null) :-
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
    wholeSeconds() = Retval :-
        VipHR000 = native:wholeSeconds_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsTimestamp_native::iid, native, []).

clauses
    wholeSeconds(Retval) :-
        VipHR000 = native:wholeSeconds_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsTimestamp_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    eventID() = Retval :-
        VipHR000 = native:eventID_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsTimestamp_native::iid, native, []).

clauses
    eventID(Retval) :-
        VipHR000 = native:eventID_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsTimestamp_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsTimestamp_native() = uncheckedConvert(iADsTimestamp_native, getIUnknown()).

end implement iADsTimestamp_import
