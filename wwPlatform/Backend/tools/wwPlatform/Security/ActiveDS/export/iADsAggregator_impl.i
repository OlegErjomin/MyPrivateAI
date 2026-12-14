/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsAggregator_impl
    open activeds_types

predicates
    iADsAggregator_connectAsAggregator : (iUnknown PAggregatee).

predicates
    iADsAggregator_disconnectAsAggregator : ().

end interface iADsAggregator_impl
