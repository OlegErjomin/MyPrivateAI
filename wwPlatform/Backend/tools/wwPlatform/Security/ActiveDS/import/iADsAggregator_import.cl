/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsAggregator_import : iADsAggregator_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsAggregator_native Interface).

predicates
    newOrNull : (iADsAggregator_native Interface) -> iADsAggregator_import Value.

constructors
    new : (iADsAggregator_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsAggregator_native Interface, comMemory::memoryFlag Release) -> iADsAggregator_import Value.

end class iADsAggregator_import
