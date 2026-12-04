/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileServiceOperations_native supports iADsServiceOperations_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xA02DED10, 0x31CA, 0x11CF, 0xA9, 0x8A, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {A02DED10-31CA-11CF-A98A-00AA006BC149}

predicates
    sessions : (iADsCollection_native PpSessions [out]) -> core::hResult HResult language stdcall.

predicates
    resources : (iADsCollection_native PpResources [out]) -> core::hResult HResult language stdcall.

end interface iADsFileServiceOperations_native
