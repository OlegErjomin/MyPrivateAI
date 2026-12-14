/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAcl_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x8452D3AB, 0x0869, 0x11D1, 0xA3, 0x77, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {8452D3AB-0869-11D1-A377-00C04FB950DC}

predicates
    protectedAttrName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    protectedAttrName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    subjectName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    subjectName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    privileges_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    privileges_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    copyAcl : (iDispatch PpAcl [out]) -> core::hResult HResult language stdcall.

end interface iADsAcl_native
