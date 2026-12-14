/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsWinNTSystemInfo_import inherits comDispInterface

facts
    native : iADsWinNTSystemInfo_native.

clauses
    newComponent(ComponentClassID) :-
        IADsWinNTSystemInfo_native =
            uncheckedConvert(iADsWinNTSystemInfo_native, comCreation::createInstance(ComponentClassID, iADsWinNTSystemInfo_native::iid)),
        new(IADsWinNTSystemInfo_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsWinNTSystemInfo_native, Interface:queryInterface(iADsWinNTSystemInfo_native::iid)), comMemory::release).

clauses
    new(IADsWinNTSystemInfo_native) :-
        new(IADsWinNTSystemInfo_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsWinNTSystemInfo_import, ::null) :-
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
    userName() = PrologRetval :-
        VipHR000 = native:userName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsWinNTSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    computerName() = PrologRetval :-
        VipHR000 = native:computerName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsWinNTSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    domainName() = PrologRetval :-
        VipHR000 = native:domainName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsWinNTSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    pdc() = PrologRetval :-
        VipHR000 = native:pdc_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsWinNTSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    iADsWinNTSystemInfo_native() = uncheckedConvert(iADsWinNTSystemInfo_native, getIUnknown()).

end implement iADsWinNTSystemInfo_import
