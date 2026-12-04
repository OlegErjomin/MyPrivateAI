/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDeleteOps_import supports comDispInterface

predicates
    deleteObject : (integer LnFlags).

predicates
    iADsDeleteOps_native : () -> iADsDeleteOps_native Native.

end interface iADsDeleteOps_import
