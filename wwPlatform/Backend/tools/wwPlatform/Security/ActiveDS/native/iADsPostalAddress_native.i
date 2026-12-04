/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPostalAddress_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x7ADECF29, 0x4680, 0x11D1, 0xA3, 0xB4, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {7ADECF29-4680-11D1-A3B4-00C04FB950DC}

predicates
    postalAddress_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    postalAddress_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsPostalAddress_native
