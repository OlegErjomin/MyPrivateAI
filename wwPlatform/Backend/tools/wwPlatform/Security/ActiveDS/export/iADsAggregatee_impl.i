/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsAggregatee_impl
    open activeds_types

predicates
    iADsAggregatee_connectAsAggregatee : (iUnknown POuterUnknown).

predicates
    iADsAggregatee_disconnectAsAggregatee : ().

predicates
    iADsAggregatee_relinquishInterface : (core::nativeGuid Riid).

predicates
    iADsAggregatee_restoreInterface : (core::nativeGuid Riid).

end interface iADsAggregatee_impl
