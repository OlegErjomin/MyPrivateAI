/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsExtension_import supports comInterface
    open activeds_types

predicates
    operate : (unsigned DwCode, comDomains::variant VarData1, comDomains::variant VarData2, comDomains::variant VarData3).

predicates
    privateGetIDsOfNames : (core::nativeGuid Riid, pString RgszNames, unsigned CNames, unsigned Lcid, integer Rgdispid [out]).

predicates
    privateInvoke : (integer DispidMember, core::nativeGuid Riid, unsigned Lcid, core::unsigned16 WFlags, comDomains::comDispParams Pdispparams,
        comDomains::variant PvarResult [out], unsigned PuArgErr [out]).

predicates
    iADsExtension_native : () -> iADsExtension_native Native.

end interface iADsExtension_import
