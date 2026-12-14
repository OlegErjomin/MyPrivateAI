/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsTimestamp_import supports comDispInterface

properties
    wholeSeconds : integer.

properties
    eventID : integer.

predicates
    iADsTimestamp_native : () -> iADsTimestamp_native Native.

end interface iADsTimestamp_import
