/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsServiceOperations_import supports iADs_import

properties
    status : integer (o).

predicates
    start : ().

predicates
    stop : ().

predicates
    pause : ().

predicates
    continue : ().

predicates
    setPassword : (string BstrNewPassword).

predicates
    iADsServiceOperations_native : () -> iADsServiceOperations_native Native.

end interface iADsServiceOperations_import
