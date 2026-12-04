/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintQueueOperations_import supports iADs_import

properties
    status : integer (o).

predicates
    printJobs : () -> iADsCollection_import PObject.

predicates
    pause : ().

predicates
    resume : ().

predicates
    purge : ().

predicates
    iADsPrintQueueOperations_native : () -> iADsPrintQueueOperations_native Native.

end interface iADsPrintQueueOperations_import
