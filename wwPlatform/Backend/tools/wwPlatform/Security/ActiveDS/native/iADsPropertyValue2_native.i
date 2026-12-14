/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyValue2_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x306E831C, 0x5BC7, 0x11D1, 0xA3, 0xB8, 0x00, 0xC0, 0x4F, 0xB9, 0x50, 0xDC).
    % {306E831C-5BC7-11D1-A3B8-00C04FB950DC}

predicates
    getObjectProperty : (memory::pInteger LnADsType, comDomains::comVariant PvProp) -> core::hResult HResult language stdcall.

predicates
    putObjectProperty : (integer LnADsType, comDomains::comVariant VProp [byVal]) -> core::hResult HResult language stdcall.

end interface iADsPropertyValue2_native
