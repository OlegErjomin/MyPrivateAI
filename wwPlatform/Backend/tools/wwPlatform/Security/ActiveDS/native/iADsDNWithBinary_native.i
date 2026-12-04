/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDNWithBinary_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x7E99C0A2, 0xF935, 0x11D2, 0xBA, 0x96, 0x00, 0xC0, 0x4F, 0xB6, 0xD0, 0xD1).
    % {7E99C0A2-F935-11D2-BA96-00C04FB6D0D1}

predicates
    binaryValue_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    binaryValue_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    dNString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    dNString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsDNWithBinary_native
