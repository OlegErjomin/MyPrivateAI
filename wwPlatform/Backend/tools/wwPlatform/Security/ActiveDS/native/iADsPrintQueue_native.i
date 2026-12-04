/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintQueue_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB15160D0, 0x1226, 0x11CF, 0xA9, 0x85, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {B15160D0-1226-11CF-A985-00AA006BC149}

predicates
    printerPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    printerPath_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    model_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    model_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    datatype_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    datatype_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    printProcessor_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    printProcessor_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    location_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    location_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    startTime_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    startTime_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    untilTime_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    untilTime_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    defaultJobPriority_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    defaultJobPriority_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    priority_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    priority_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    bannerPage_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    bannerPage_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    printDevices_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    printDevices_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    netAddresses_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    netAddresses_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsPrintQueue_native
