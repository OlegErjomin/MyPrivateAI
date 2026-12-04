/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAggregatee_native supports iUnknown

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x1346CE8C, 0x9039, 0x11D0, 0x85, 0x28, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {1346CE8C-9039-11D0-8528-00C04FD8D503}

predicates
    connectAsAggregatee : (iUnknown POuterUnknown) -> core::hResult HResult language stdcall.

predicates
    disconnectAsAggregatee : () -> core::hResult HResult language stdcall.

predicates
    relinquishInterface : (core::nativeGuid Riid) -> core::hResult HResult language stdcall.

predicates
    restoreInterface : (core::nativeGuid Riid) -> core::hResult HResult language stdcall.

end interface iADsAggregatee_native
