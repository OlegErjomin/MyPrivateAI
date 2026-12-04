/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsService_import supports iADs_import

properties
    hostComputer : string.

properties
    displayName : string.

properties
    version : string.

properties
    serviceType : integer.

properties
    startType : integer.

properties
    path : string.

properties
    startupParameters : string.

properties
    errorControl : integer.

properties
    loadOrderGroup : string.

properties
    serviceAccountName : string.

properties
    serviceAccountPath : string.

properties
    dependencies : comDomains::variant.

predicates
    iADsService_native : () -> iADsService_native Native.

end interface iADsService_import
