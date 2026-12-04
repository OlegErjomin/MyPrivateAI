/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintJob_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x32FB6780, 0x1ED0, 0x11CF, 0xA9, 0x88, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {32FB6780-1ED0-11CF-A988-00AA006BC149}

predicates
    hostPrintQueue_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    user_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    userPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    timeSubmitted_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    totalPages_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    size_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    priority_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    priority_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    startTime_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    startTime_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    untilTime_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    untilTime_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    notify_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    notify_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    notifyPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    notifyPath_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsPrintJob_native
