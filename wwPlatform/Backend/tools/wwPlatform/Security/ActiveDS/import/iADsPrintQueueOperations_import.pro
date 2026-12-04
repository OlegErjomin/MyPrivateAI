/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPrintQueueOperations_import inherits iADs_import

facts
    native : iADsPrintQueueOperations_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPrintQueueOperations_native =
            uncheckedConvert(iADsPrintQueueOperations_native, comCreation::createInstance(ComponentClassID, iADsPrintQueueOperations_native::iid)),
        new(IADsPrintQueueOperations_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPrintQueueOperations_native, Interface:queryInterface(iADsPrintQueueOperations_native::iid)), comMemory::release).

clauses
    new(IADsPrintQueueOperations_native) :-
        new(IADsPrintQueueOperations_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPrintQueueOperations_import, ::null) :-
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
        comExceptionCheck::check2(VipHR000, iADsPrintQueueOperations_native::iid, native, []).

clauses
    printJobs() = PrologPObject :-
        VipHR000 = native:printJobs(ComPObject),
        comExceptionCheck::check2(VipHR000, iADsPrintQueueOperations_native::iid, native, []),
        PrologPObject = iADsCollection_import::newOrNull(ComPObject, comMemory::release).

clauses
    pause() :-
        VipHR000 = native:pause(),
        comExceptionCheck::check2(VipHR000, iADsPrintQueueOperations_native::iid, native, []).

clauses
    resume() :-
        VipHR000 = native:resume(),
        comExceptionCheck::check2(VipHR000, iADsPrintQueueOperations_native::iid, native, []).

clauses
    purge() :-
        VipHR000 = native:purge(),
        comExceptionCheck::check2(VipHR000, iADsPrintQueueOperations_native::iid, native, []).

clauses
    iADsPrintQueueOperations_native() = uncheckedConvert(iADsPrintQueueOperations_native, getIUnknown()).

end implement iADsPrintQueueOperations_import
