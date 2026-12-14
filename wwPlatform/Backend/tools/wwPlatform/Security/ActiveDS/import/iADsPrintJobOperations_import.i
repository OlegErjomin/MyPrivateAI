/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintJobOperations_import supports iADs_import

properties
    status : integer (o).

properties
    timeElapsed : integer (o).

properties
    pagesPrinted : integer (o).

properties
    position : integer.

predicates
    pause : ().

predicates
    resume : ().

predicates
    iADsPrintJobOperations_native : () -> iADsPrintJobOperations_native Native.

end interface iADsPrintJobOperations_import
