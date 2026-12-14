/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPrintJobOperations_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsPrintJobOperations_status_get : () -> integer Retval.

predicates
    iADsPrintJobOperations_timeElapsed_get : () -> integer Retval.

predicates
    iADsPrintJobOperations_pagesPrinted_get : () -> integer Retval.

predicates
    iADsPrintJobOperations_position_get : () -> integer Retval.

predicates
    iADsPrintJobOperations_position_put : (integer Retval).

predicates
    iADsPrintJobOperations_pause : ().

predicates
    iADsPrintJobOperations_resume : ().

end interface iADsPrintJobOperations_impl
