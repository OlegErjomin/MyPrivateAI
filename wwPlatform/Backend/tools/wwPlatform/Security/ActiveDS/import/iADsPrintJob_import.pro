/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPrintJob_import inherits iADs_import

facts
    native : iADsPrintJob_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPrintJob_native = uncheckedConvert(iADsPrintJob_native, comCreation::createInstance(ComponentClassID, iADsPrintJob_native::iid)),
        new(IADsPrintJob_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPrintJob_native, Interface:queryInterface(iADsPrintJob_native::iid)), comMemory::release).

clauses
    new(IADsPrintJob_native) :-
        new(IADsPrintJob_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPrintJob_import, ::null) :-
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
    hostPrintQueue() = PrologRetval :-
        VipHR000 = native:hostPrintQueue_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    user() = PrologRetval :-
        VipHR000 = native:user_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    userPath() = PrologRetval :-
        VipHR000 = native:userPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    timeSubmitted() = Retval :-
        VipHR000 = native:timeSubmitted_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    totalPages() = Retval :-
        VipHR000 = native:totalPages_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    size() = Retval :-
        VipHR000 = native:size_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    priority() = Retval :-
        VipHR000 = native:priority_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    priority(Retval) :-
        VipHR000 = native:priority_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    startTime() = Retval :-
        VipHR000 = native:startTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    startTime(Retval) :-
        VipHR000 = native:startTime_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    untilTime() = Retval :-
        VipHR000 = native:untilTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []).

clauses
    untilTime(Retval) :-
        VipHR000 = native:untilTime_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    notify() = PrologRetval :-
        VipHR000 = native:notify_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    notify(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:notify_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    notifyPath() = PrologRetval :-
        VipHR000 = native:notifyPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    notifyPath(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:notifyPath_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintJob_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsPrintJob_native() = uncheckedConvert(iADsPrintJob_native, getIUnknown()).

end implement iADsPrintJob_import
