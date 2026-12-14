/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iPrivateDispatch_native supports iUnknown
    open activeds_types

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x86AB4BBE, 0x65F6, 0x11D1, 0x8C, 0x13, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {86AB4BBE-65F6-11D1-8C13-00C04FD8D503}

predicates
    aDSIInitializeDispatchManager : (integer DwExtensionId) -> core::hResult HResult language stdcall.

predicates
    aDSIGetTypeInfoCount : (unsigned Pctinfo [out]) -> core::hResult HResult language stdcall.

predicates
    aDSIGetTypeInfo : (unsigned Itinfo, unsigned Lcid, iTypeInfo_native PpTInfo [out]) -> core::hResult HResult language stdcall.

predicates
    aDSIGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]) -> core::hResult HResult
        language stdcall.

predicates
    aDSIInvoke : (integer DispidMember, core::nativeGuid Riid, unsigned Lcid, core::unsigned16 WFlags, comDomains::comDispParams Pdispparams,
        comDomains::comVariant PvarResult, unsigned PuArgErr [out]) -> core::hResult HResult language stdcall.

end interface iPrivateDispatch_native
