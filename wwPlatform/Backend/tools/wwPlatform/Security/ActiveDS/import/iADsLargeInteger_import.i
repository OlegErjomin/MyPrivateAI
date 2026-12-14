/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsLargeInteger_import supports comDispInterface

properties
    highPart : integer.

properties
    lowPart : integer.

predicates
    iADsLargeInteger_native : () -> iADsLargeInteger_native Native.

end interface iADsLargeInteger_import
