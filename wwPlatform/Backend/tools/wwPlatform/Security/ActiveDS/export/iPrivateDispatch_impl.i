/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iPrivateDispatch_impl
    open activeds_types

predicates
    iPrivateDispatch_aDSIInitializeDispatchManager : (integer DwExtensionId).

predicates
    iPrivateDispatch_aDSIGetTypeInfoCount : (unsigned Pctinfo [out]).

predicates
    iPrivateDispatch_aDSIGetTypeInfo : (unsigned Itinfo, unsigned Lcid, iTypeInfo_native PpTInfo [out]).

predicates
    iPrivateDispatch_aDSIGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]).

predicates
    iPrivateDispatch_aDSIInvoke : (
        integer DispidMember,
        core::nativeGuid Riid,
        unsigned Lcid,
        core::unsigned16 WFlags,
        comDomains::comDispParams Pdispparams,
        comDomains::variant PvarResult [out],
        unsigned PuArgErr [out]).

end interface iPrivateDispatch_impl
