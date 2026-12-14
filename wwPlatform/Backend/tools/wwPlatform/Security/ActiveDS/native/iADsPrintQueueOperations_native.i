/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintQueueOperations_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x124BE5C0, 0x156E, 0x11CF, 0xA9, 0x86, 0x00, 0xAA, 0x00, 0x6B, 0xC1, 0x49).
    % {124BE5C0-156E-11CF-A986-00AA006BC149}

predicates
    status_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    printJobs : (iADsCollection_native PObject [out]) -> core::hResult HResult language stdcall.

predicates
    pause : () -> core::hResult HResult language stdcall.

predicates
    resume : () -> core::hResult HResult language stdcall.

predicates
    purge : () -> core::hResult HResult language stdcall.

end interface iADsPrintQueueOperations_native
