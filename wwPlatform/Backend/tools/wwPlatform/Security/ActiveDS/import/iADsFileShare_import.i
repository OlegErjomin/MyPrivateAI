/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileShare_import supports iADs_import

properties
    currentUserCount : integer (o).

properties
    description : string.

properties
    hostComputer : string.

properties
    path : string.

properties
    maxUserCount : integer.

predicates
    iADsFileShare_native : () -> iADsFileShare_native Native.

end interface iADsFileShare_import
