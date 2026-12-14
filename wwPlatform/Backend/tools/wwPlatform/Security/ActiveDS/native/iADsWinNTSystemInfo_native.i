/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsWinNTSystemInfo_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x6C6D65DC, 0xAFD1, 0x11D2, 0x9C, 0xB9, 0x00, 0x00, 0xF8, 0x7A, 0x36, 0x9E).
    % {6C6D65DC-AFD1-11D2-9CB9-0000F87A369E}

predicates
    userName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    computerName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    domainName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    pdc_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

end interface iADsWinNTSystemInfo_native
