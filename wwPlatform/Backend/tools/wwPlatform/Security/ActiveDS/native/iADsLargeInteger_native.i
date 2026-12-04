/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsLargeInteger_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x9068270B, 0x0939, 0x11D1, 0x8B, 0xE1, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {9068270B-0939-11D1-8BE1-00C04FD8D503}

predicates
    highPart_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    highPart_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    lowPart_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lowPart_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsLargeInteger_native
