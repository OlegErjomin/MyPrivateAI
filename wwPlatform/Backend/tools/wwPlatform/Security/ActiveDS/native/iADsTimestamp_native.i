/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsTimestamp_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB2F5A901, 0x4080, 0x11D1, 0xA3, 0xAC, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {B2F5A901-4080-11D1-A3AC-00C04FB950DC}

predicates
    wholeSeconds_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    wholeSeconds_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    eventID_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    eventID_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsTimestamp_native
