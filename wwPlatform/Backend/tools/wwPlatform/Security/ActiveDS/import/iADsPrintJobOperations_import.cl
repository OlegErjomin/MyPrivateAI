/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPrintJobOperations_import : iADsPrintJobOperations_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPrintJobOperations_native Interface).

predicates
    newOrNull : (iADsPrintJobOperations_native Interface) -> iADsPrintJobOperations_import Value.

constructors
    new : (iADsPrintJobOperations_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPrintJobOperations_native Interface, comMemory::memoryFlag Release) -> iADsPrintJobOperations_import Value.

end class iADsPrintJobOperations_import
