/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsMembers_impl
    open activeds_types

predicates
    iADsMembers_count_get : () -> integer PlCount.

predicates
    iADsMembers_predicatenewEnum_get : () -> iUnknown PpEnumerator.

predicates
    iADsMembers_filter_get : () -> comDomains::variant PvFilter.

predicates
    iADsMembers_filter_put : (comDomains::variant PvFilter).

end interface iADsMembers_impl
