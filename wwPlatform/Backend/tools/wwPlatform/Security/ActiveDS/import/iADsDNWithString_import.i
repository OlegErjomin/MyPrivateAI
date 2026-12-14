/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDNWithString_import supports comDispInterface

properties
    stringValue : string.

properties
    dNString : string.

predicates
    iADsDNWithString_native : () -> iADsDNWithString_native Native.

end interface iADsDNWithString_import
