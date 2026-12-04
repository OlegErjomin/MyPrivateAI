/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSession_import supports iADs_import

properties
    user : string (o).

properties
    userPath : string (o).

properties
    computer : string (o).

properties
    computerPath : string (o).

properties
    connectTime : integer (o).

properties
    idleTime : integer (o).

predicates
    iADsSession_native : () -> iADsSession_native Native.

end interface iADsSession_import
