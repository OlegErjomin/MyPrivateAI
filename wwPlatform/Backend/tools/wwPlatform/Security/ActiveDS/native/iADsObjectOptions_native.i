/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsObjectOptions_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x46F14FDA, 0x232B, 0x11D1, 0xA8, 0x08, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0xA8).
    % {46F14FDA-232B-11D1-A808-00C04FD8D5A8}

predicates
    getOption : (integer LnOption, comDomains::comVariant PvValue) -> core::hResult HResult language stdcall.

predicates
    setOption : (integer LnOption, comDomains::comVariant VValue [byVal]) -> core::hResult HResult language stdcall.

end interface iADsObjectOptions_native
