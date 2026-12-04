/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsEmail_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x97AF011A, 0x478E, 0x11D1, 0xA3, 0xB4, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {97AF011A-478E-11D1-A3B4-00C04FB950DC}

predicates
    type_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    type_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    address_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    address_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsEmail_native
