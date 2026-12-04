/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsPath_import inherits comDispInterface

facts
    native : iADsPath_native.

clauses
    newComponent(ComponentClassID) :-
        IADsPath_native = uncheckedConvert(iADsPath_native, comCreation::createInstance(ComponentClassID, iADsPath_native::iid)),
        new(IADsPath_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsPath_native, Interface:queryInterface(iADsPath_native::iid)), comMemory::release).

clauses
    new(IADsPath_native) :-
        new(IADsPath_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsPath_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comDispInterface::new(Native, Release).

clauses
    type() = Retval :-
        VipHR000 = native:type_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, []).

clauses
    type(Retval) :-
        VipHR000 = native:type_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    volumeName() = PrologRetval :-
        VipHR000 = native:volumeName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    volumeName(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:volumeName_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    path() = PrologRetval :-
        VipHR000 = native:path_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    path(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:path_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsPath_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    iADsPath_native() = uncheckedConvert(iADsPath_native, getIUnknown()).

end implement iADsPath_import
