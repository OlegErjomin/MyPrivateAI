/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsADSystemInfo_import supports comDispInterface

properties
    userName : string (o).

properties
    computerName : string (o).

properties
    siteName : string (o).

properties
    domainShortName : string (o).

properties
    domainDNSName : string (o).

properties
    forestDNSName : string (o).

properties
    pDCRoleOwner : string (o).

properties
    schemaRoleOwner : string (o).

properties
    isNativeMode : boolean (o).

predicates
    getAnyDCName : () -> string PszDCName.

predicates
    getDCSiteName : (string SzServer) -> string PszSiteName.

predicates
    refreshSchemaCache : ().

predicates
    getTrees : () -> comDomains::variant PvTrees.

predicates
    iADsADSystemInfo_native : () -> iADsADSystemInfo_native Native.

end interface iADsADSystemInfo_import
