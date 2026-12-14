/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDNWithString_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x370DF02E, 0xF934, 0x11D2, 0xBA, 0x96, 0x00, 0xC0, 0x4F, 0xB6, 0xD0, 0xD1).
    % {370DF02E-F934-11D2-BA96-00C04FB6D0D1}

predicates
    stringValue_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    stringValue_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    dNString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    dNString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsDNWithString_native
