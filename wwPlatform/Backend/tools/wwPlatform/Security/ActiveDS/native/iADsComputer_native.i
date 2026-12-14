/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsComputer_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xEFE3CC70, 0x1D9F, 0x11CF, 0xB1, 0xF3, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {EFE3CC70-1D9F-11CF-B1F3-02608C9E7553}

predicates
    computerID_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    site_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    location_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    location_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    primaryUser_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    primaryUser_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    owner_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    owner_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    division_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    division_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    department_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    department_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    role_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    role_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    operatingSystem_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    operatingSystem_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    operatingSystemVersion_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    operatingSystemVersion_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    model_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    model_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    processor_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    processor_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    processorCount_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    processorCount_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    memorySize_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    memorySize_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    storageCapacity_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    storageCapacity_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    netAddresses_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    netAddresses_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsComputer_native
