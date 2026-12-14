/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsDomain_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsDomain_isWorkgroup_get : () -> boolean Retval.

predicates
    iADsDomain_minPasswordLength_get : () -> integer Retval.

predicates
    iADsDomain_minPasswordLength_put : (integer Retval).

predicates
    iADsDomain_minPasswordAge_get : () -> integer Retval.

predicates
    iADsDomain_minPasswordAge_put : (integer Retval).

predicates
    iADsDomain_maxPasswordAge_get : () -> integer Retval.

predicates
    iADsDomain_maxPasswordAge_put : (integer Retval).

predicates
    iADsDomain_maxBadPasswordsAllowed_get : () -> integer Retval.

predicates
    iADsDomain_maxBadPasswordsAllowed_put : (integer Retval).

predicates
    iADsDomain_passwordHistoryLength_get : () -> integer Retval.

predicates
    iADsDomain_passwordHistoryLength_put : (integer Retval).

predicates
    iADsDomain_passwordAttributes_get : () -> integer Retval.

predicates
    iADsDomain_passwordAttributes_put : (integer Retval).

predicates
    iADsDomain_autoUnlockInterval_get : () -> integer Retval.

predicates
    iADsDomain_autoUnlockInterval_put : (integer Retval).

predicates
    iADsDomain_lockoutObservationInterval_get : () -> integer Retval.

predicates
    iADsDomain_lockoutObservationInterval_put : (integer Retval).

end interface iADsDomain_impl
