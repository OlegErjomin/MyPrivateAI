/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsComputerOperations_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xEF497680, 0x1D9F, 0x11CF, 0xB1, 0xF3, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {EF497680-1D9F-11CF-B1F3-02608C9E7553}

predicates
    status : (iDispatch PpObject [out]) -> core::hResult HResult language stdcall.

predicates
    shutdown : (comDomains::comBoolean BReboot) -> core::hResult HResult language stdcall.

end interface iADsComputerOperations_native
