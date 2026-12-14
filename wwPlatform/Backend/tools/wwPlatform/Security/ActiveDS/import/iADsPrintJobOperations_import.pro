/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPrintJobOperations_import inherits iADs_import

facts
    native : iADsPrintJobOperations_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPrintJobOperations_native =
            uncheckedConvert(iADsPrintJobOperations_native, comCreation::createInstance(ComponentClassID, iADsPrintJobOperations_native::iid)),
        new(IADsPrintJobOperations_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPrintJobOperations_native, Interface:queryInterface(iADsPrintJobOperations_native::iid)), comMemory::release).

clauses
    new(IADsPrintJobOperations_native) :-
        new(IADsPrintJobOperations_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPrintJobOperations_import, ::null) :-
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
    status() = Retval :-
        VipHR000 = native:status_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    timeElapsed() = Retval :-
        VipHR000 = native:timeElapsed_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    pagesPrinted() = Retval :-
        VipHR000 = native:pagesPrinted_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    position() = Retval :-
        VipHR000 = native:position_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    position(Retval) :-
        VipHR000 = native:position_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    pause() :-
        VipHR000 = native:pause(),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    resume() :-
        VipHR000 = native:resume(),
        comExceptionCheck::check2(VipHR000, iADsPrintJobOperations_native::iid, native, []).

clauses
    iADsPrintJobOperations_native() = uncheckedConvert(iADsPrintJobOperations_native, getIUnknown()).

end implement iADsPrintJobOperations_import
