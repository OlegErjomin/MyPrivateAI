/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsAggregatee_import : iADsAggregatee_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsAggregatee_native Interface).

predicates
    newOrNull : (iADsAggregatee_native Interface) -> iADsAggregatee_import Value.

constructors
    new : (iADsAggregatee_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsAggregatee_native Interface, comMemory::memoryFlag Release) -> iADsAggregatee_import Value.

end class iADsAggregatee_import
