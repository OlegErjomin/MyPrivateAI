/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPrintJob_import : iADsPrintJob_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPrintJob_native Interface).

predicates
    newOrNull : (iADsPrintJob_native Interface) -> iADsPrintJob_import Value.

constructors
    new : (iADsPrintJob_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPrintJob_native Interface, comMemory::memoryFlag Release) -> iADsPrintJob_import Value.

end class iADsPrintJob_import
