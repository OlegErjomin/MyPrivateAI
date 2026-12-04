/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyList_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xC6F602B6, 0x8F69, 0x11D0, 0x85, 0x28, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {C6F602B6-8F69-11D0-8528-00C04FD8D503}

predicates
    propertyCount_get : (integer PlCount [out]) -> core::hResult HResult language stdcall.

predicates
    next : (comDomains::comVariant PVariant) -> core::hResult HResult language stdcall.

predicates
    skip : (integer CElements) -> core::hResult HResult language stdcall.

predicates
    reset : () -> core::hResult HResult language stdcall.

predicates
    item : (comDomains::comVariant VarIndex [byVal], comDomains::comVariant PVariant) -> core::hResult HResult language stdcall.

predicates
    getPropertyItem : (comDomains::bstr BstrName, integer LnADsType, comDomains::comVariant PVariant) -> core::hResult HResult language stdcall.

predicates
    putPropertyItem : (comDomains::comVariant VarData [byVal]) -> core::hResult HResult language stdcall.

predicates
    resetPropertyItem : (comDomains::comVariant VarEntry [byVal]) -> core::hResult HResult language stdcall.

predicates
    purgePropertyList : () -> core::hResult HResult language stdcall.

end interface iADsPropertyList_native
