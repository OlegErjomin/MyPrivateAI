/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDeleteOps_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB2BD0902, 0x8878, 0x11D1, 0x8C, 0x21, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {B2BD0902-8878-11D1-8C21-00C04FD8D503}

predicates
    deleteObject : (integer LnFlags) -> core::hResult HResult language stdcall.

end interface iADsDeleteOps_native
