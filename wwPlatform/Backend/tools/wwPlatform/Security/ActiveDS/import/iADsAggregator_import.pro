/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsAggregator_import inherits comInterface

facts
    native : iADsAggregator_native.

clauses
    newComponent(ComponentClassID) :-
        IADsAggregator_native = uncheckedConvert(iADsAggregator_native, comCreation::createInstance(ComponentClassID, iADsAggregator_native::iid)),
        new(IADsAggregator_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsAggregator_native, Interface:queryInterface(iADsAggregator_native::iid)), comMemory::release).

clauses
    new(IADsAggregator_native) :-
        new(IADsAggregator_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsAggregator_import, ::null) :-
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
    connectAsAggregator(PAggregatee) :-
        VipHR000 = native:connectAsAggregator(PAggregatee),
        comExceptionCheck::check2(VipHR000, iADsAggregator_native::iid, native, []).

clauses
    disconnectAsAggregator() :-
        VipHR000 = native:disconnectAsAggregator(),
        comExceptionCheck::check2(VipHR000, iADsAggregator_native::iid, native, []).

clauses
    iADsAggregator_native() = uncheckedConvert(iADsAggregator_native, getIUnknown()).

end implement iADsAggregator_import
