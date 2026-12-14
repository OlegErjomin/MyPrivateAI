/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileService_native supports iADsService_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xA89D1900, 0x31CA, 0x11CF, 0xA9, 0x8A, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {A89D1900-31CA-11CF-A98A-00AA006BC149}

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    maxUserCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxUserCount_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsFileService_native
