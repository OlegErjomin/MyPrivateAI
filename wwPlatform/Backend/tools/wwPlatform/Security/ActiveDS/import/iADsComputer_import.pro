/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsComputer_import inherits iADs_import

facts
    native : iADsComputer_native.

clauses
    newComponent(ComponentClassID) :-
        IADsComputer_native = uncheckedConvert(iADsComputer_native, comCreation::createInstance(ComponentClassID, iADsComputer_native::iid)),
        new(IADsComputer_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsComputer_native, Interface:queryInterface(iADsComputer_native::iid)), comMemory::release).

clauses
    new(IADsComputer_native) :-
        new(IADsComputer_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsComputer_import, ::null) :-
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
    computerID() = PrologRetval :-
        VipHR000 = native:computerID_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    site() = PrologRetval :-
        VipHR000 = native:site_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    location() = PrologRetval :-
        VipHR000 = native:location_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    location(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:location_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    primaryUser() = PrologRetval :-
        VipHR000 = native:primaryUser_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    primaryUser(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:primaryUser_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    owner() = PrologRetval :-
        VipHR000 = native:owner_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    owner(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:owner_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    division() = PrologRetval :-
        VipHR000 = native:division_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    division(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:division_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    department() = PrologRetval :-
        VipHR000 = native:department_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    department(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:department_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    role() = PrologRetval :-
        VipHR000 = native:role_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    role(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:role_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    operatingSystem() = PrologRetval :-
        VipHR000 = native:operatingSystem_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    operatingSystem(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:operatingSystem_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    operatingSystemVersion() = PrologRetval :-
        VipHR000 = native:operatingSystemVersion_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    operatingSystemVersion(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:operatingSystemVersion_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    model() = PrologRetval :-
        VipHR000 = native:model_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    model(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:model_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    processor() = PrologRetval :-
        VipHR000 = native:processor_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    processor(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:processor_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    processorCount() = PrologRetval :-
        VipHR000 = native:processorCount_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    processorCount(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:processorCount_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    memorySize() = PrologRetval :-
        VipHR000 = native:memorySize_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    memorySize(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:memorySize_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    storageCapacity() = PrologRetval :-
        VipHR000 = native:storageCapacity_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    storageCapacity(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:storageCapacity_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    netAddresses() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:netAddresses_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    netAddresses(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:netAddresses_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsComputer_native::iid, native, []).

clauses
    iADsComputer_native() = uncheckedConvert(iADsComputer_native, getIUnknown()).

end implement iADsComputer_import
