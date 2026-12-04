/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsADSystemInfo_impl
    open activeds_types

predicates
    iADsADSystemInfo_userName_get : () -> string Retval.

predicates
    iADsADSystemInfo_computerName_get : () -> string Retval.

predicates
    iADsADSystemInfo_siteName_get : () -> string Retval.

predicates
    iADsADSystemInfo_domainShortName_get : () -> string Retval.

predicates
    iADsADSystemInfo_domainDNSName_get : () -> string Retval.

predicates
    iADsADSystemInfo_forestDNSName_get : () -> string Retval.

predicates
    iADsADSystemInfo_pDCRoleOwner_get : () -> string Retval.

predicates
    iADsADSystemInfo_schemaRoleOwner_get : () -> string Retval.

predicates
    iADsADSystemInfo_isNativeMode_get : () -> boolean Retval.

predicates
    iADsADSystemInfo_getAnyDCName : () -> string PszDCName.

predicates
    iADsADSystemInfo_getDCSiteName : (string SzServer) -> string PszSiteName.

predicates
    iADsADSystemInfo_refreshSchemaCache : ().

predicates
    iADsADSystemInfo_getTrees : () -> comDomains::variant PvTrees.

end interface iADsADSystemInfo_impl
