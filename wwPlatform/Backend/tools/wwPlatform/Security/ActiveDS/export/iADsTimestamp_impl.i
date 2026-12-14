/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsTimestamp_impl
    open activeds_types

predicates
    iADsTimestamp_wholeSeconds_get : () -> integer Retval.

predicates
    iADsTimestamp_wholeSeconds_put : (integer Retval).

predicates
    iADsTimestamp_eventID_get : () -> integer Retval.

predicates
    iADsTimestamp_eventID_put : (integer Retval).

end interface iADsTimestamp_impl
