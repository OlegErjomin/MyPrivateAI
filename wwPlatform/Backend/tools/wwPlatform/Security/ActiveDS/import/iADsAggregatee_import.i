/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAggregatee_import supports comInterface

predicates
    connectAsAggregatee : (iUnknown POuterUnknown).

predicates
    disconnectAsAggregatee : ().

predicates
    relinquishInterface : (core::nativeGuid Riid).

predicates
    restoreInterface : (core::nativeGuid Riid).

predicates
    iADsAggregatee_native : () -> iADsAggregatee_native Native.

end interface iADsAggregatee_import
