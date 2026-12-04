/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPath_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB287FCD5, 0x4080, 0x11D1, 0xA3, 0xAC, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {B287FCD5-4080-11D1-A3AC-00C04FB950DC}

predicates
    type_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    type_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    volumeName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    volumeName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    path_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    path_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsPath_native
