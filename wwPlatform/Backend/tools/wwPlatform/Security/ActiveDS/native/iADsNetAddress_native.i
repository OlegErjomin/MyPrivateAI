/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNetAddress_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB21A50A9, 0x4080, 0x11D1, 0xA3, 0xAC, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {B21A50A9-4080-11D1-A3AC-00C04FB950DC}

predicates
    addressType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    addressType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    address_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    address_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsNetAddress_native
