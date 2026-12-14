/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPathname_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xD592AED4, 0xF420, 0x11D0, 0xA3, 0x6E, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {D592AED4-F420-11D0-A36E-00C04FB950DC}

predicates
    set : (comDomains::bstr BstrADsPath, integer LnSetType) -> core::hResult HResult language stdcall.

predicates
    setDisplayType : (integer LnDisplayType) -> core::hResult HResult language stdcall.

predicates
    retrieve : (integer LnFormatType, comDomains::bstr PbstrADsPath [out]) -> core::hResult HResult language stdcall.

predicates
    getNumElements : (integer PlnNumPathElements [out]) -> core::hResult HResult language stdcall.

predicates
    getElement : (integer LnElementIndex, comDomains::bstr PbstrElement [out]) -> core::hResult HResult language stdcall.

predicates
    addLeafElement : (comDomains::bstr BstrLeafElement) -> core::hResult HResult language stdcall.

predicates
    removeLeafElement : () -> core::hResult HResult language stdcall.

predicates
    copyPath : (iDispatch PpAdsPath [out]) -> core::hResult HResult language stdcall.

predicates
    getEscapedElement : (integer LnReserved, comDomains::bstr BstrInStr, comDomains::bstr PbstrOutStr [out]) -> core::hResult HResult language stdcall.

predicates
    escapedMode_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    escapedMode_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsPathname_native
