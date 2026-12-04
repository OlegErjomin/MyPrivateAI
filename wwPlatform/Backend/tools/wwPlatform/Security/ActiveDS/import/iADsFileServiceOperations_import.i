/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileServiceOperations_import supports iADsServiceOperations_import

predicates
    sessions : () -> iADsCollection_import PpSessions.

predicates
    resources : () -> iADsCollection_import PpResources.

predicates
    iADsFileServiceOperations_native : () -> iADsFileServiceOperations_native Native.

end interface iADsFileServiceOperations_import
