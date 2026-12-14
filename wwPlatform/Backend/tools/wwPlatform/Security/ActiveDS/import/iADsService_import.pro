/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsService_import inherits iADs_import

facts
    native : iADsService_native.

clauses
    newComponent(ComponentClassID) :-
        IADsService_native = uncheckedConvert(iADsService_native, comCreation::createInstance(ComponentClassID, iADsService_native::iid)),
        new(IADsService_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsService_native, Interface:queryInterface(iADsService_native::iid)), comMemory::release).

clauses
    new(IADsService_native) :-
        new(IADsService_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsService_import, ::null) :-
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
    hostComputer() = PrologRetval :-
        VipHR000 = native:hostComputer_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    hostComputer(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:hostComputer_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    displayName() = PrologRetval :-
        VipHR000 = native:displayName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    displayName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:displayName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    version() = PrologRetval :-
        VipHR000 = native:version_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    version(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:version_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    serviceType() = Retval :-
        VipHR000 = native:serviceType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []).

clauses
    serviceType(Retval) :-
        VipHR000 = native:serviceType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    startType() = Retval :-
        VipHR000 = native:startType_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []).

clauses
    startType(Retval) :-
        VipHR000 = native:startType_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    path() = PrologRetval :-
        VipHR000 = native:path_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    path(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:path_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    startupParameters() = PrologRetval :-
        VipHR000 = native:startupParameters_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    startupParameters(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:startupParameters_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    errorControl() = Retval :-
        VipHR000 = native:errorControl_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []).

clauses
    errorControl(Retval) :-
        VipHR000 = native:errorControl_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    loadOrderGroup() = PrologRetval :-
        VipHR000 = native:loadOrderGroup_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    loadOrderGroup(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:loadOrderGroup_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    serviceAccountName() = PrologRetval :-
        VipHR000 = native:serviceAccountName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    serviceAccountName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:serviceAccountName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    serviceAccountPath() = PrologRetval :-
        VipHR000 = native:serviceAccountPath_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    serviceAccountPath(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:serviceAccountPath_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    dependencies() = PrologRetval :-
        ComRetval = variant::allocateComVariant(),
        VipHR000 = native:dependencies_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []),
        PrologRetval = variant::toVariantAndClear(ComRetval, comMemory::release).

clauses
    dependencies(PrologRetval) :-
        ComRetval = variant::toCOMVariant(PrologRetval),
        VipHR000 = native:dependencies_put(ComRetval),
        variant::clear(ComRetval, comMemory::release),
        comExceptionCheck::check2(VipHR000, iADsService_native::iid, native, []).

clauses
    iADsService_native() = uncheckedConvert(iADsService_native, getIUnknown()).

end implement iADsService_import
