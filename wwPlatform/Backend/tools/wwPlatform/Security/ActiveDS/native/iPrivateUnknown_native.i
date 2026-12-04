/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iPrivateUnknown_native supports iUnknown

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x89126BAB, 0x6EAD, 0x11D1, 0x8C, 0x18, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {89126BAB-6EAD-11D1-8C18-00C04FD8D503}

predicates
    aDSIInitializeObject : (comDomains::bstr LpszUserName, comDomains::bstr LpszPassword, integer LnReserved) -> core::hResult HResult
        language stdcall.

predicates
    aDSIReleaseObject : () -> core::hResult HResult language stdcall.

end interface iPrivateUnknown_native
