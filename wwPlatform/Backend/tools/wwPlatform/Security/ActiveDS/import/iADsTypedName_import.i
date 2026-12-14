/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsTypedName_import supports comDispInterface

properties
    objectName : string.

properties
    level : integer.

properties
    interval : integer.

predicates
    iADsTypedName_native : () -> iADsTypedName_native Native.

end interface iADsTypedName_import
