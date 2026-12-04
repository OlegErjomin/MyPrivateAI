/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsHold_import : iADsHold_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsHold_native Interface).

predicates
    newOrNull : (iADsHold_native Interface) -> iADsHold_import Value.

constructors
    new : (iADsHold_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsHold_native Interface, comMemory::memoryFlag Release) -> iADsHold_import Value.

end class iADsHold_import
