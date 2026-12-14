/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsServiceOperations_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x5D7B33F0, 0x31CA, 0x11CF, 0xA9, 0x8A, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {5D7B33F0-31CA-11CF-A98A-00AA006BC149}

predicates
    status_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    start : () -> core::hResult HResult language stdcall.

predicates
    stop : () -> core::hResult HResult language stdcall.

predicates
    pause : () -> core::hResult HResult language stdcall.

predicates
    continue : () -> core::hResult HResult language stdcall.

predicates
    setPassword : (comDomains::bstr BstrNewPassword) -> core::hResult HResult language stdcall.

end interface iADsServiceOperations_native
