/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADs_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xFD8256D0, 0xFD15, 0x11CE, 0xAB, 0xC4, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {FD8256D0-FD15-11CE-ABC4-02608C9E7553}

predicates
    name_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    class_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    guid_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aDsPath_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    parent_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    schema_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    getInfo : () -> core::hResult HResult language stdcall.

predicates
    setInfo : () -> core::hResult HResult language stdcall.

predicates
    get : (comDomains::bstr BstrName, comDomains::comVariant PvProp) -> core::hResult HResult language stdcall.

predicates
    put : (comDomains::bstr BstrName, comDomains::comVariant VProp [byVal]) -> core::hResult HResult language stdcall.

predicates
    getEx : (comDomains::bstr BstrName, comDomains::comVariant PvProp) -> core::hResult HResult language stdcall.

predicates
    putEx : (integer LnControlCode, comDomains::bstr BstrName, comDomains::comVariant VProp [byVal]) -> core::hResult HResult language stdcall.

predicates
    getInfoEx : (comDomains::comVariant VProperties [byVal], integer LnReserved) -> core::hResult HResult language stdcall.

end interface iADs_native
