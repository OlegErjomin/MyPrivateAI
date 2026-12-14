/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsHold_import supports comDispInterface

properties
    objectName : string.

properties
    amount : integer.

predicates
    iADsHold_native : () -> iADsHold_native Native.

end interface iADsHold_import
