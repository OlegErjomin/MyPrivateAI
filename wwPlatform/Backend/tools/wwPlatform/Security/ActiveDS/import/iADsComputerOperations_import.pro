/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsComputerOperations_import inherits iADs_import

facts
    native : iADsComputerOperations_native.

clauses
    newComponent(ComponentClassID) :-
        IADsComputerOperations_native =
            uncheckedConvert(iADsComputerOperations_native, comCreation::createInstance(ComponentClassID, iADsComputerOperations_native::iid)),
        new(IADsComputerOperations_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsComputerOperations_native, Interface:queryInterface(iADsComputerOperations_native::iid)), comMemory::release).

clauses
    new(IADsComputerOperations_native) :-
        new(IADsComputerOperations_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsComputerOperations_import, ::null) :-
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
    status() = PpObject :-
        VipHR000 = native:status(PpObject),
        comExceptionCheck::check2(VipHR000, iADsComputerOperations_native::iid, native, []).

clauses
    shutdown(PrologBReboot) :-
        ComBReboot = comConversion::toComBoolean(PrologBReboot),
        VipHR000 = native:shutdown(ComBReboot),
        comExceptionCheck::check2(VipHR000, iADsComputerOperations_native::iid, native, [core::namedValue("BReboot", core::boolean(PrologBReboot))]).

clauses
    iADsComputerOperations_native() = uncheckedConvert(iADsComputerOperations_native, getIUnknown()).

end implement iADsComputerOperations_import
