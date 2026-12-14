/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileShare_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xEB6DCAF0, 0x4B83, 0x11CF, 0xA9, 0x95, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {EB6DCAF0-4B83-11CF-A995-00AA006BC149}

predicates
    currentUserCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    hostComputer_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    hostComputer_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    path_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    path_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    maxUserCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxUserCount_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsFileShare_native
