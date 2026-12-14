/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyEntry_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x05792C8E, 0x941F, 0x11D0, 0x85, 0x29, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {05792C8E-941F-11D0-8529-00C04FD8D503}

predicates
    clear : () -> core::hResult HResult language stdcall.

predicates
    name_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    name_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    aDsType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aDsType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    controlCode_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    controlCode_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    values_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    values_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsPropertyEntry_native
