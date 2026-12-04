/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsWinNTSystemInfo_import supports comDispInterface

properties
    userName : string (o).

properties
    computerName : string (o).

properties
    domainName : string (o).

properties
    pdc : string (o).

predicates
    iADsWinNTSystemInfo_native : () -> iADsWinNTSystemInfo_native Native.

end interface iADsWinNTSystemInfo_import
