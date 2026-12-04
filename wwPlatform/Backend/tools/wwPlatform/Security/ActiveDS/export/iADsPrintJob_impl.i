/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPrintJob_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsPrintJob_hostPrintQueue_get : () -> string Retval.

predicates
    iADsPrintJob_user_get : () -> string Retval.

predicates
    iADsPrintJob_userPath_get : () -> string Retval.

predicates
    iADsPrintJob_timeSubmitted_get : () -> comDomains::oleDate Retval.

predicates
    iADsPrintJob_totalPages_get : () -> integer Retval.

predicates
    iADsPrintJob_size_get : () -> integer Retval.

predicates
    iADsPrintJob_description_get : () -> string Retval.

predicates
    iADsPrintJob_description_put : (string Retval).

predicates
    iADsPrintJob_priority_get : () -> integer Retval.

predicates
    iADsPrintJob_priority_put : (integer Retval).

predicates
    iADsPrintJob_startTime_get : () -> comDomains::oleDate Retval.

predicates
    iADsPrintJob_startTime_put : (comDomains::oleDate Retval).

predicates
    iADsPrintJob_untilTime_get : () -> comDomains::oleDate Retval.

predicates
    iADsPrintJob_untilTime_put : (comDomains::oleDate Retval).

predicates
    iADsPrintJob_notify_get : () -> string Retval.

predicates
    iADsPrintJob_notify_put : (string Retval).

predicates
    iADsPrintJob_notifyPath_get : () -> string Retval.

predicates
    iADsPrintJob_notifyPath_put : (string Retval).

end interface iADsPrintJob_impl
