/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsComputerOperations_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsComputerOperations_status : () -> iDispatch PpObject.

predicates
    iADsComputerOperations_shutdown : (boolean BReboot).

end interface iADsComputerOperations_impl
