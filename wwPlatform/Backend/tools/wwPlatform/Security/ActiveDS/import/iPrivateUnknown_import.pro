/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iPrivateUnknown_import inherits comInterface

facts
    native : iPrivateUnknown_native.

clauses
    newComponent(ComponentClassID) :-
        IPrivateUnknown_native = uncheckedConvert(iPrivateUnknown_native, comCreation::createInstance(ComponentClassID, iPrivateUnknown_native::iid)),
        new(IPrivateUnknown_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iPrivateUnknown_native, Interface:queryInterface(iPrivateUnknown_native::iid)), comMemory::release).

clauses
    new(IPrivateUnknown_native) :-
        new(IPrivateUnknown_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iPrivateUnknown_import, ::null) :-
        memory::isNull(Null),
        !.

    newOrNull(Interface, Release) = new(Interface, Release).

clauses
    newOrNull(Interface) = newOrNull(Interface, comMemory::release).

clauses
    new(Native, Release) :-
        native := Native,
        comInterface::new(Native, Release).

clauses
    aDSIInitializeObject(PrologLpszUserName, PrologLpszPassword, LnReserved) :-
        ComLpszUserName = basicString::toBstr(PrologLpszUserName),
        ComLpszPassword = basicString::toBstr(PrologLpszPassword),
        VipHR000 = native:aDSIInitializeObject(ComLpszUserName, ComLpszPassword, LnReserved),
        basicString::release(ComLpszUserName),
        basicString::release(ComLpszPassword),
        comExceptionCheck::check2(VipHR000, iPrivateUnknown_native::iid, native,
            [
                core::namedValue("LpszUserName", core::string(PrologLpszUserName)),
                core::namedValue("LpszPassword", core::string(PrologLpszPassword)),
                core::namedValue("LnReserved", core::integer(LnReserved))
            ]).

clauses
    aDSIReleaseObject() :-
        VipHR000 = native:aDSIReleaseObject(),
        comExceptionCheck::check2(VipHR000, iPrivateUnknown_native::iid, native, []).

clauses
    iPrivateUnknown_native() = uncheckedConvert(iPrivateUnknown_native, getIUnknown()).

end implement iPrivateUnknown_import
