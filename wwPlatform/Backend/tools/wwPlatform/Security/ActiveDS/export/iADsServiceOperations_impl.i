/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsServiceOperations_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsServiceOperations_status_get : () -> integer Retval.

predicates
    iADsServiceOperations_start : ().

predicates
    iADsServiceOperations_stop : ().

predicates
    iADsServiceOperations_pause : ().

predicates
    iADsServiceOperations_continue : ().

predicates
    iADsServiceOperations_setPassword : (string BstrNewPassword).

end interface iADsServiceOperations_impl
