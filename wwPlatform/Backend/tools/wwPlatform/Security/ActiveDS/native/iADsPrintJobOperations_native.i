/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintJobOperations_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x9A52DB30, 0x1ECF, 0x11CF, 0xA9, 0x88, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {9A52DB30-1ECF-11CF-A988-00AA006BC149}

predicates
    status_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    timeElapsed_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    pagesPrinted_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    position_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    position_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    pause : () -> core::hResult HResult language stdcall.

predicates
    resume : () -> core::hResult HResult language stdcall.

end interface iADsPrintJobOperations_native
