/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsNameTranslate_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB1B272A3, 0x3625, 0x11D1, 0xA3, 0xA4, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {B1B272A3-3625-11D1-A3A4-00C04FB950DC}

predicates
    chaseReferral_put : (integer Value) -> core::hResult HResult language stdcall.

predicates
    init : (integer LnSetType, comDomains::bstr BstrADsPath) -> core::hResult HResult language stdcall.

predicates
    initEx : (integer LnSetType, comDomains::bstr BstrADsPath, comDomains::bstr BstrUserID, comDomains::bstr BstrDomain,
        comDomains::bstr BstrPassword) -> core::hResult HResult language stdcall.

predicates
    set : (integer LnSetType, comDomains::bstr BstrADsPath) -> core::hResult HResult language stdcall.

predicates
    get : (integer LnFormatType, comDomains::bstr PbstrADsPath [out]) -> core::hResult HResult language stdcall.

predicates
    setEx : (integer LnFormatType, comDomains::comVariant PVar [byVal]) -> core::hResult HResult language stdcall.

predicates
    getEx : (integer LnFormatType, comDomains::comVariant PVar) -> core::hResult HResult language stdcall.

end interface iADsNameTranslate_native
