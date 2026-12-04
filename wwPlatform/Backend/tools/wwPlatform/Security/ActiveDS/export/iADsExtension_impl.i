/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsExtension_impl
    open activeds_types

predicates
    iADsExtension_operate : (unsigned DwCode, comDomains::variant VarData1, comDomains::variant VarData2, comDomains::variant VarData3).

predicates
    iADsExtension_privateGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]).

predicates
    iADsExtension_privateInvoke : (
        integer DispidMember,
        core::nativeGuid Riid,
        unsigned Lcid,
        core::unsigned16 WFlags,
        comDomains::comDispParams Pdispparams,
        comDomains::variant PvarResult [out],
        unsigned PuArgErr [out]).

end interface iADsExtension_impl
