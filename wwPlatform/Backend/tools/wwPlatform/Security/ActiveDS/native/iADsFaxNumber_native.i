/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFaxNumber_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xA910DEA9, 0x4680, 0x11D1, 0xA3, 0xB4, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {A910DEA9-4680-11D1-A3B4-00C04FB950DC}

predicates
    telephoneNumber_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    telephoneNumber_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    parameters_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    parameters_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsFaxNumber_native
