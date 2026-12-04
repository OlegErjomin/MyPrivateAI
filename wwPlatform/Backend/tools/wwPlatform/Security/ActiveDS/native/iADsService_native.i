/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsService_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x68AF66E0, 0x31CA, 0x11CF, 0xA9, 0x8A, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {68AF66E0-31CA-11CF-A98A-00AA006BC149}

predicates
    hostComputer_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    hostComputer_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    displayName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    displayName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    version_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    version_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    serviceType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    serviceType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    startType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    startType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    path_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    path_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    startupParameters_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    startupParameters_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    errorControl_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    errorControl_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    loadOrderGroup_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    loadOrderGroup_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    serviceAccountName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    serviceAccountName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    serviceAccountPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    serviceAccountPath_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    dependencies_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    dependencies_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsService_native
