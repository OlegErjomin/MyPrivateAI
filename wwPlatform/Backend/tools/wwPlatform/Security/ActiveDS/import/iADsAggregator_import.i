/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAggregator_import supports comInterface

predicates
    connectAsAggregator : (iUnknown PAggregatee).

predicates
    disconnectAsAggregator : ().

predicates
    iADsAggregator_native : () -> iADsAggregator_native Native.

end interface iADsAggregator_import
