/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iPrivateDispatch_import supports comInterface
    open activeds_types

predicates
    aDSIInitializeDispatchManager : (integer DwExtensionId).

predicates
    aDSIGetTypeInfoCount : (unsigned Pctinfo [out]).

predicates
    aDSIGetTypeInfo : (unsigned Itinfo, unsigned Lcid, iTypeInfo_native PpTInfo [out]).

predicates
    aDSIGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]).

predicates
    aDSIInvoke : (integer DispidMember, core::nativeGuid Riid, unsigned Lcid, core::unsigned16 WFlags, comDomains::comDispParams Pdispparams,
        comDomains::variant PvarResult [out], unsigned PuArgErr [out]).

predicates
    iPrivateDispatch_native : () -> iPrivateDispatch_native Native.

end interface iPrivateDispatch_import
