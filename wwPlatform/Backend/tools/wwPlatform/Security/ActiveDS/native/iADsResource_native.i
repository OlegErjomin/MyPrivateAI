/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsResource_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x34A05B20, 0x4AAB, 0x11CF, 0xAE, 0x2C, 0x00, 0xAA, 0x00, 0x6E, 0xBF, 0xB9).
    % {34A05B20-4AAB-11CF-AE2C-00AA006EBFB9}

predicates
    user_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    userPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    path_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lockCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

end interface iADsResource_native
