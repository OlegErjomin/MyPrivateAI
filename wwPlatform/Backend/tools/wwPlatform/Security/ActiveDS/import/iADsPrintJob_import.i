/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintJob_import supports iADs_import

properties
    hostPrintQueue : string (o).

properties
    user : string (o).

properties
    userPath : string (o).

properties
    timeSubmitted : comDomains::oleDate (o).

properties
    totalPages : integer (o).

properties
    size : integer (o).

properties
    description : string.

properties
    priority : integer.

properties
    startTime : comDomains::oleDate.

properties
    untilTime : comDomains::oleDate.

properties
    notify : string.

properties
    notifyPath : string.

predicates
    iADsPrintJob_native : () -> iADsPrintJob_native Native.

end interface iADsPrintJob_import
