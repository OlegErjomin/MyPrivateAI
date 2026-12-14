/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsComputerOperations_import supports iADs_import

predicates
    status : () -> iDispatch PpObject.

predicates
    shutdown : (boolean BReboot).

predicates
    iADsComputerOperations_native : () -> iADsComputerOperations_native Native.

end interface iADsComputerOperations_import
