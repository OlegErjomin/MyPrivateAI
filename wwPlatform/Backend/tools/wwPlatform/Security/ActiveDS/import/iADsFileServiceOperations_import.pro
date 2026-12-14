/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsFileServiceOperations_import inherits iADsServiceOperations_import

facts
    native : iADsFileServiceOperations_native.

clauses
    newComponent(ComponentClassID) :-
        IADsFileServiceOperations_native =
            uncheckedConvert(iADsFileServiceOperations_native, comCreation::createInstance(ComponentClassID, iADsFileServiceOperations_native::iid)),
        new(IADsFileServiceOperations_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsFileServiceOperations_native, Interface:queryInterface(iADsFileServiceOperations_native::iid)), comMemory::release).

clauses
    new(IADsFileServiceOperations_native) :-
        new(IADsFileServiceOperations_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsFileServiceOperations_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        iADsServiceOperations_import::new(Native, Release).

clauses
    sessions() = PrologPpSessions :-
        VipHR000 = native:sessions(ComPpSessions),
        comExceptionCheck::check2(VipHR000, iADsFileServiceOperations_native::iid, native, []),
        PrologPpSessions = iADsCollection_import::newOrNull(ComPpSessions, comMemory::release).

clauses
    resources() = PrologPpResources :-
        VipHR000 = native:resources(ComPpResources),
        comExceptionCheck::check2(VipHR000, iADsFileServiceOperations_native::iid, native, []),
        PrologPpResources = iADsCollection_import::newOrNull(ComPpResources, comMemory::release).

clauses
    iADsFileServiceOperations_native() = uncheckedConvert(iADsFileServiceOperations_native, getIUnknown()).

end implement iADsFileServiceOperations_import
