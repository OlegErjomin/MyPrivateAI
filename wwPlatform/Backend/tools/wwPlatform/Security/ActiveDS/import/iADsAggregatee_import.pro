/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsAggregatee_import inherits comInterface

facts
    native : iADsAggregatee_native.

clauses
    newComponent(ComponentClassID) :-
        IADsAggregatee_native = uncheckedConvert(iADsAggregatee_native, comCreation::createInstance(ComponentClassID, iADsAggregatee_native::iid)),
        new(IADsAggregatee_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsAggregatee_native, Interface:queryInterface(iADsAggregatee_native::iid)), comMemory::release).

clauses
    new(IADsAggregatee_native) :-
        new(IADsAggregatee_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsAggregatee_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comInterface::new(Native, Release).

clauses
    connectAsAggregatee(POuterUnknown) :-
        VipHR000 = native:connectAsAggregatee(POuterUnknown),
        comExceptionCheck::check2(VipHR000, iADsAggregatee_native::iid, native, []).

clauses
    disconnectAsAggregatee() :-
        VipHR000 = native:disconnectAsAggregatee(),
        comExceptionCheck::check2(VipHR000, iADsAggregatee_native::iid, native, []).

clauses
    relinquishInterface(Riid) :-
        VipHR000 = native:relinquishInterface(Riid),
        comExceptionCheck::check2(VipHR000, iADsAggregatee_native::iid, native, []).

clauses
    restoreInterface(Riid) :-
        VipHR000 = native:restoreInterface(Riid),
        comExceptionCheck::check2(VipHR000, iADsAggregatee_native::iid, native, []).

clauses
    iADsAggregatee_native() = uncheckedConvert(iADsAggregatee_native, getIUnknown()).

end implement iADsAggregatee_import
