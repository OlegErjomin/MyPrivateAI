/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsFileShare_import inherits iADs_import

facts
    native : iADsFileShare_native.

clauses
    newComponent(ComponentClassID) :-
        IADsFileShare_native = uncheckedConvert(iADsFileShare_native, comCreation::createInstance(ComponentClassID, iADsFileShare_native::iid)),
        new(IADsFileShare_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsFileShare_native, Interface:queryInterface(iADsFileShare_native::iid)), comMemory::release).

clauses
    new(IADsFileShare_native) :-
        new(IADsFileShare_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsFileShare_import, ::null) :-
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
    currentUserCount() = Retval :-
        VipHR000 = native:currentUserCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, []).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    hostComputer() = PrologRetval :-
        VipHR000 = native:hostComputer_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    hostComputer(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:hostComputer_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    path() = PrologRetval :-
        VipHR000 = native:path_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    path(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:path_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    maxUserCount() = Retval :-
        VipHR000 = native:maxUserCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, []).

clauses
    maxUserCount(Retval) :-
        VipHR000 = native:maxUserCount_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsFileShare_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsFileShare_native() = uncheckedConvert(iADsFileShare_native, getIUnknown()).

end implement iADsFileShare_import
