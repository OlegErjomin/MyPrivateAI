/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsResource_import supports iADs_import

properties
    user : string (o).

properties
    userPath : string (o).

properties
    path : string (o).

properties
    lockCount : integer (o).

predicates
    iADsResource_native : () -> iADsResource_native Native.

end interface iADsResource_import
