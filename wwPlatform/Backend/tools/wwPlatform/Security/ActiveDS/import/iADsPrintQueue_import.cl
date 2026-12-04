/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPrintQueue_import : iADsPrintQueue_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPrintQueue_native Interface).

predicates
    newOrNull : (iADsPrintQueue_native Interface) -> iADsPrintQueue_import Value.

constructors
    new : (iADsPrintQueue_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPrintQueue_native Interface, comMemory::memoryFlag Release) -> iADsPrintQueue_import Value.

end class iADsPrintQueue_import
