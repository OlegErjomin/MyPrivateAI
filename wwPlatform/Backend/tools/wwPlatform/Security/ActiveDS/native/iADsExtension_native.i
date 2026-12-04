/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsExtension_native supports iUnknown
    open activeds_types

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x3D35553C, 0xD2B0, 0x11D1, 0xB1, 0x7B, 0x00, 0x00, 0xF8, 0x75, 0x93, 0xA0).
    % {3D35553C-D2B0-11D1-B17B-0000F87593A0}

predicates
    operate : (unsigned DwCode, comDomains::comVariant VarData1 [byVal], comDomains::comVariant VarData2 [byVal],
        comDomains::comVariant VarData3 [byVal]) -> core::hResult HResult language stdcall.

predicates
    privateGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]) -> core::hResult HResult
        language stdcall.

predicates
    privateInvoke : (integer DispidMember, core::nativeGuid Riid, unsigned Lcid, core::unsigned16 WFlags, comDomains::comDispParams Pdispparams,
        comDomains::comVariant PvarResult, unsigned PuArgErr [out]) -> core::hResult HResult language stdcall.

end interface iADsExtension_native
