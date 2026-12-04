/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsEmail_import supports comDispInterface

properties
    type : integer.

properties
    address : string.

predicates
    iADsEmail_native : () -> iADsEmail_native Native.

end interface iADsEmail_import
