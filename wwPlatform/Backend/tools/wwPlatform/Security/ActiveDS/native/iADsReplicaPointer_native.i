/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsReplicaPointer_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xF60FB803, 0x4080, 0x11D1, 0xA3, 0xAC, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {F60FB803-4080-11D1-A3AC-00C04FB950DC}

predicates
    serverName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    serverName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    replicaType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    replicaType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    replicaNumber_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    replicaNumber_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    count_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    count_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    replicaAddressHints_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    replicaAddressHints_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

end interface iADsReplicaPointer_native
