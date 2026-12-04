/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsHold_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB3EB3B37, 0x4080, 0x11D1, 0xA3, 0xAC, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {B3EB3B37-4080-11D1-A3AC-00C04FB950DC}

predicates
    objectName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    objectName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    amount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    amount_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsHold_native
