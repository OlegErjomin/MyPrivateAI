/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsSession_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsSession_user_get : () -> string Retval.

predicates
    iADsSession_userPath_get : () -> string Retval.

predicates
    iADsSession_computer_get : () -> string Retval.

predicates
    iADsSession_computerPath_get : () -> string Retval.

predicates
    iADsSession_connectTime_get : () -> integer Retval.

predicates
    iADsSession_idleTime_get : () -> integer Retval.

end interface iADsSession_impl
