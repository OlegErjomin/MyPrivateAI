/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSecurityUtility_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xA63251B2, 0x5F21, 0x474B, 0xAB, 0x52, 0x4A, 0x8E, 0xFA, 0xD1, 0x08, 0x95).
    % {A63251B2-5F21-474B-AB52-4A8EFAD10895}

predicates
    getSecurityDescriptor : (comDomains::comVariant VarPath [byVal], integer LPathFormat, integer LFormat, comDomains::comVariant PVariant)
        -> core::hResult HResult language stdcall.

predicates
    setSecurityDescriptor : (comDomains::comVariant VarPath [byVal], integer LPathFormat, comDomains::comVariant VarData [byVal],
        integer LDataFormat) -> core::hResult HResult language stdcall.

predicates
    convertSecurityDescriptor : (comDomains::comVariant VarSD [byVal], integer LDataFormat, integer LOutFormat, comDomains::comVariant PResult)
        -> core::hResult HResult language stdcall.

predicates
    securityMask_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    securityMask_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsSecurityUtility_native
