/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsADSystemInfo_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x5BB11929, 0xAFD1, 0x11D2, 0x9C, 0xB9, 0x00, 0x00, 0xF8, 0x7A, 0x36, 0x9E).
    % {5BB11929-AFD1-11D2-9CB9-0000F87A369E}

predicates
    userName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    computerName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    siteName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    domainShortName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    domainDNSName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    forestDNSName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    pDCRoleOwner_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    schemaRoleOwner_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    isNativeMode_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    getAnyDCName : (comDomains::bstr PszDCName [out]) -> core::hResult HResult language stdcall.

predicates
    getDCSiteName : (comDomains::bstr SzServer, comDomains::bstr PszSiteName [out]) -> core::hResult HResult language stdcall.

predicates
    refreshSchemaCache : () -> core::hResult HResult language stdcall.

predicates
    getTrees : (comDomains::comVariant PvTrees) -> core::hResult HResult language stdcall.

end interface iADsADSystemInfo_native
