/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsMembers_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x451A0030, 0x72EC, 0x11CF, 0xB0, 0x3B, 0x00, 0xAA, 0x00, 0x6E, 0x09, 0x75).
    % {451A0030-72EC-11CF-B03B-00AA006E0975}

predicates
    count_get : (integer PlCount [out]) -> core::hResult HResult language stdcall.

predicates
    predicatenewEnum_get : (iUnknown PpEnumerator [out]) -> core::hResult HResult language stdcall.

predicates
    filter_get : (comDomains::comVariant PvFilter) -> core::hResult HResult language stdcall.

predicates
    filter_put : (comDomains::comVariant PvFilter [byVal]) -> core::hResult HResult language stdcall.

end interface iADsMembers_native
