/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsServiceOperations_import inherits iADs_import

facts
    native : iADsServiceOperations_native.

clauses
    newComponent(ComponentClassID) :-
        IADsServiceOperations_native =
            uncheckedConvert(iADsServiceOperations_native, comCreation::createInstance(ComponentClassID, iADsServiceOperations_native::iid)),
        new(IADsServiceOperations_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsServiceOperations_native, Interface:queryInterface(iADsServiceOperations_native::iid)), comMemory::release).

clauses
    new(IADsServiceOperations_native) :-
        new(IADsServiceOperations_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsServiceOperations_import, ::null) :-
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
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native, []).

clauses
    start() :-
        VipHR000 = native:start(),
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native, []).

clauses
    stop() :-
        VipHR000 = native:stop(),
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native, []).

clauses
    pause() :-
        VipHR000 = native:pause(),
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native, []).

clauses
    continue() :-
        VipHR000 = native:continue(),
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native, []).

clauses
    setPassword(PrologBstrNewPassword) :-
        ComBstrNewPassword = basicString::toBstr(PrologBstrNewPassword),
        VipHR000 = native:setPassword(ComBstrNewPassword),
        basicString::release(ComBstrNewPassword),
        comExceptionCheck::check2(VipHR000, iADsServiceOperations_native::iid, native,
            [core::namedValue("BstrNewPassword", core::string(PrologBstrNewPassword))]).

clauses
    iADsServiceOperations_native() = uncheckedConvert(iADsServiceOperations_native, getIUnknown()).

end implement iADsServiceOperations_import
