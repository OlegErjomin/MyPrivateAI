/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsDomain_import inherits iADs_import

facts
    native : iADsDomain_native.

clauses
    newComponent(ComponentClassID) :-
        IADsDomain_native = uncheckedConvert(iADsDomain_native, comCreation::createInstance(ComponentClassID, iADsDomain_native::iid)),
        new(IADsDomain_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsDomain_native, Interface:queryInterface(iADsDomain_native::iid)), comMemory::release).

clauses
    new(IADsDomain_native) :-
        new(IADsDomain_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsDomain_import, ::null) :-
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
    isWorkgroup() = PrologRetval :-
        VipHR000 = native:isWorkgroup_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    minPasswordLength() = Retval :-
        VipHR000 = native:minPasswordLength_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    minPasswordLength(Retval) :-
        VipHR000 = native:minPasswordLength_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    minPasswordAge() = Retval :-
        VipHR000 = native:minPasswordAge_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    minPasswordAge(Retval) :-
        VipHR000 = native:minPasswordAge_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    maxPasswordAge() = Retval :-
        VipHR000 = native:maxPasswordAge_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    maxPasswordAge(Retval) :-
        VipHR000 = native:maxPasswordAge_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    maxBadPasswordsAllowed() = Retval :-
        VipHR000 = native:maxBadPasswordsAllowed_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    maxBadPasswordsAllowed(Retval) :-
        VipHR000 = native:maxBadPasswordsAllowed_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    passwordHistoryLength() = Retval :-
        VipHR000 = native:passwordHistoryLength_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    passwordHistoryLength(Retval) :-
        VipHR000 = native:passwordHistoryLength_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    passwordAttributes() = Retval :-
        VipHR000 = native:passwordAttributes_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    passwordAttributes(Retval) :-
        VipHR000 = native:passwordAttributes_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    autoUnlockInterval() = Retval :-
        VipHR000 = native:autoUnlockInterval_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    autoUnlockInterval(Retval) :-
        VipHR000 = native:autoUnlockInterval_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    lockoutObservationInterval() = Retval :-
        VipHR000 = native:lockoutObservationInterval_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, []).

clauses
    lockoutObservationInterval(Retval) :-
        VipHR000 = native:lockoutObservationInterval_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsDomain_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsDomain_native() = uncheckedConvert(iADsDomain_native, getIUnknown()).

end implement iADsDomain_import
