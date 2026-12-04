/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPrintQueueOperations_import : iADsPrintQueueOperations_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPrintQueueOperations_native Interface).

predicates
    newOrNull : (iADsPrintQueueOperations_native Interface) -> iADsPrintQueueOperations_import Value.

constructors
    new : (iADsPrintQueueOperations_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPrintQueueOperations_native Interface, comMemory::memoryFlag Release) -> iADsPrintQueueOperations_import Value.

end class iADsPrintQueueOperations_import
