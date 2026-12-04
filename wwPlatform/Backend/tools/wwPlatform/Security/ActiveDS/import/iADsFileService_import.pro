/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsFileService_import inherits iADsService_import

facts
    native : iADsFileService_native.

clauses
    newComponent(ComponentClassID) :-
        IADsFileService_native = uncheckedConvert(iADsFileService_native, comCreation::createInstance(ComponentClassID, iADsFileService_native::iid)),
        new(IADsFileService_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsFileService_native, Interface:queryInterface(iADsFileService_native::iid)), comMemory::release).

clauses
    new(IADsFileService_native) :-
        new(IADsFileService_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsFileService_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        iADsService_import::new(Native, Release).

clauses
    description() = PrologRetval :-
        VipHR000 = native:description_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileService_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    description(PrologRetval) :-
        ComRetval = basicString::toBstr(PrologRetval),
        VipHR000 = native:description_put(ComRetval),
        basicString::release(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsFileService_native::iid, native, [core::namedValue("Retval", core::string(PrologRetval))]).

clauses
    maxUserCount() = Retval :-
        VipHR000 = native:maxUserCount_get(Retval),
        comExceptionCheck::check2(VipHR000, iADsFileService_native::iid, native, []).

clauses
    maxUserCount(Retval) :-
        VipHR000 = native:maxUserCount_put(Retval),
        comExceptionCheck::check2(VipHR000, iADsFileService_native::iid, native, [core::namedValue("Retval", core::integer(Retval))]).

clauses
    iADsFileService_native() = uncheckedConvert(iADsFileService_native, getIUnknown()).

end implement iADsFileService_import
