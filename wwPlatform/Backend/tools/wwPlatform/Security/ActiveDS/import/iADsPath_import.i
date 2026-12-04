/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPath_import supports comDispInterface

properties
    type : integer.

properties
    volumeName : string.

properties
    path : string.

predicates
    iADsPath_native : () -> iADsPath_native Native.

end interface iADsPath_import
