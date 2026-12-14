/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAggregator_native supports iUnknown

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x52DB5FB0, 0x941F, 0x11D0, 0x85, 0x29, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {52DB5FB0-941F-11D0-8529-00C04FD8D503}

predicates
    connectAsAggregator : (iUnknown PAggregatee) -> core::hResult HResult language stdcall.

predicates
    disconnectAsAggregator : () -> core::hResult HResult language stdcall.

end interface iADsAggregator_native
