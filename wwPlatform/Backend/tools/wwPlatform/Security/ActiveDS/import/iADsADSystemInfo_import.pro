/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement iADsADSystemInfo_import inherits comDispInterface

facts
    native : iADsADSystemInfo_native.

clauses
    newComponent(ComponentClassID) :-
        IADsADSystemInfo_native =
            uncheckedConvert(iADsADSystemInfo_native, comCreation::createInstance(ComponentClassID, iADsADSystemInfo_native::iid)),
        new(IADsADSystemInfo_native, comMemory::release).

clauses
    newQuery(Interface) :-
        new(uncheckedConvert(iADsADSystemInfo_native, Interface:queryInterface(iADsADSystemInfo_native::iid)), comMemory::release).

clauses
    new(IADsADSystemInfo_native) :-
        new(IADsADSystemInfo_native, comMemory::release).

clauses
    newOrNull(Null, _) = uncheckedConvert(iADsADSystemInfo_import, ::null) :-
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
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    computerName() = PrologRetval :-
        VipHR000 = native:computerName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    siteName() = PrologRetval :-
        VipHR000 = native:siteName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    domainShortName() = PrologRetval :-
        VipHR000 = native:domainShortName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    domainDNSName() = PrologRetval :-
        VipHR000 = native:domainDNSName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    forestDNSName() = PrologRetval :-
        VipHR000 = native:forestDNSName_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    pDCRoleOwner() = PrologRetval :-
        VipHR000 = native:pDCRoleOwner_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    schemaRoleOwner() = PrologRetval :-
        VipHR000 = native:schemaRoleOwner_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = basicString::toString(ComRetval),
        basicString::release(ComRetval).

clauses
    isNativeMode() = PrologRetval :-
        VipHR000 = native:isNativeMode_get(ComRetval),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologRetval = comConversion::toBoolean(ComRetval).

clauses
    getAnyDCName() = PrologPszDCName :-
        VipHR000 = native:getAnyDCName(ComPszDCName),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologPszDCName = basicString::toString(ComPszDCName),
        basicString::release(ComPszDCName).

clauses
    getDCSiteName(PrologSzServer) = PrologPszSiteName :-
        ComSzServer = basicString::toBstr(PrologSzServer),
        VipHR000 = native:getDCSiteName(ComSzServer, ComPszSiteName),
        basicString::release(ComSzServer),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, [core::namedValue("SzServer", core::string(PrologSzServer))]),
        PrologPszSiteName = basicString::toString(ComPszSiteName),
        basicString::release(ComPszSiteName).

clauses
    refreshSchemaCache() :-
        VipHR000 = native:refreshSchemaCache(),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []).

clauses
    getTrees() = PrologPvTrees :-
        ComPvTrees = variant::allocateComVariant(),
        VipHR000 = native:getTrees(ComPvTrees),
        comExceptionCheck::check2(VipHR000, iADsADSystemInfo_native::iid, native, []),
        PrologPvTrees = variant::toVariantAndClear(ComPvTrees, comMemory::release).

clauses
    iADsADSystemInfo_native() = uncheckedConvert(iADsADSystemInfo_native, getIUnknown()).

end implement iADsADSystemInfo_import
