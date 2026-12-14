/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPrintQueue_import inherits iADs_import

facts
    native : iADsPrintQueue_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPrintQueue_native = uncheckedConvert(iADsPrintQueue_native, comCreation::createInstance(ComponentClassID, iADsPrintQueue_native::iid)),
        new(IADsPrintQueue_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPrintQueue_native, Interface:queryInterface(iADsPrintQueue_native::iid)), comMemory::release).

clauses
    new(IADsPrintQueue_native) :-
        new(IADsPrintQueue_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPrintQueue_import, ::null) :-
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
    printerPath() = PrologRetval :-
        VipHR000 = native:printerPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    printerPath(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:printerPath_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    model() = PrologRetval :-
        VipHR000 = native:model_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    model(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:model_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    datatype() = PrologRetval :-
        VipHR000 = native:datatype_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    datatype(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:datatype_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    printProcessor() = PrologRetval :-
        VipHR000 = native:printProcessor_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    printProcessor(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:printProcessor_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    location() = PrologRetval :-
        VipHR000 = native:location_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    location(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:location_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    startTime() = Retval :-
        VipHR000 = native:startTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    startTime(Retval) :-
        VipHR000 = native:startTime_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    untilTime() = Retval :-
        VipHR000 = native:untilTime_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    untilTime(Retval) :-
        VipHR000 = native:untilTime_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::real(Retval))]).

clauses
    defaultJobPriority() = Retval :-
        VipHR000 = native:defaultJobPriority_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    defaultJobPriority(Retval) :-
        VipHR000 = native:defaultJobPriority_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    priority() = Retval :-
        VipHR000 = native:priority_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    priority(Retval) :-
        VipHR000 = native:priority_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    bannerPage() = PrologRetval :-
        VipHR000 = native:bannerPage_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    bannerPage(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:bannerPage_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    printDevices() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:printDevices_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    printDevices(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:printDevices_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    netAddresses() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:netAddresses_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    netAddresses(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:netAddresses_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsPrintQueue_native::iid, native, []).

clauses
    iADsPrintQueue_native() = uncheckedConvert(iADsPrintQueue_native, getIUnknown()).

end implement iADsPrintQueue_import
