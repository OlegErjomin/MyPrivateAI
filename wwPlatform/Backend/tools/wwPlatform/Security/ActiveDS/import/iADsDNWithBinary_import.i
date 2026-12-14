/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDNWithBinary_import supports comDispInterface

properties
    binaryValue : comDomains::variant.

properties
    dNString : string.

predicates
    iADsDNWithBinary_native : () -> iADsDNWithBinary_native Native.

end interface iADsDNWithBinary_import
