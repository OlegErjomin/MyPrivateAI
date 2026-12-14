/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsOpenDSObject_import inherits comDispInterface

facts
    native : iADsOpenDSObject_native.

clauses
    newComponent(ComponentClassID) :-
        IADsOpenDSObject_native =
            uncheckedConvert(iADsOpenDSObject_native, comCreation::createInstance(ComponentClassID, iADsOpenDSObject_native::iid)),
        new(IADsOpenDSObject_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsOpenDSObject_native, Interface:queryInterface(iADsOpenDSObject_native::iid)), comMemory::release).

clauses
    new(IADsOpenDSObject_native) :-
        new(IADsOpenDSObject_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsOpenDSObject_import, ::null) :-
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
    openDSObject(PrologLpszDNName, PrologLpszUserName, PrologLpszPassword, LnReserved) = PpOleDsObj :-
        ComLpszDNName = basicString::toBstr(PrologLpszDNName),
        ComLpszUserName = basicString::toBstr(PrologLpszUserName),
        ComLpszPassword = basicString::toBstr(PrologLpszPassword),
        VipHR000 = native:openDSObject(ComLpszDNName, ComLpszUserName, ComLpszPassword, LnReserved, PpOleDsObj),
        basicString::release(ComLpszDNName),
        basicString::release(ComLpszUserName),
        basicString::release(ComLpszPassword),
        comExceptionCheck::check2(VipHR000, iADsOpenDSObject_native::iid, native,
            [
                core::namedValue("LpszDNName", core::string(PrologLpszDNName)),
                core::namedValue("LpszUserName", core::string(PrologLpszUserName)),
                core::namedValue("LpszPassword", core::string(PrologLpszPassword)),
                core::namedValue("LnReserved", core::integer(LnReserved))
            ]).

clauses
    iADsOpenDSObject_native() = uncheckedConvert(iADsOpenDSObject_native, getIUnknown()).

end implement iADsOpenDSObject_import
