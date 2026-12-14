/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsSession_import inherits iADs_import

facts
    native : iADsSession_native.

clauses
    newComponent(ComponentClassID) :-
        IADsSession_native = uncheckedConvert(iADsSession_native, comCreation::createInstance(ComponentClassID, iADsSession_native::iid)),
        new(IADsSession_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsSession_native, Interface:queryInterface(iADsSession_native::iid)), comMemory::release).

clauses
    new(IADsSession_native) :-
        new(IADsSession_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsSession_import, ::null) :-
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
    user() = PrologRetval :-
        VipHR000 = native:user_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    userPath() = PrologRetval :-
        VipHR000 = native:userPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    computer() = PrologRetval :-
        VipHR000 = native:computer_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    computerPath() = PrologRetval :-
        VipHR000 = native:computerPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    connectTime() = Retval :-
        VipHR000 = native:connectTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []).

clauses
    idleTime() = Retval :-
        VipHR000 = native:idleTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsSession_native::iid, native, []).

clauses
    iADsSession_native() = uncheckedConvert(iADsSession_native, getIUnknown()).

end implement iADsSession_import
