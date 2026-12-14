/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsContainer_import : iADsContainer_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsContainer_native Interface).

predicates
    newOrNull : (iADsContainer_native Interface) -> iADsContainer_import Value.

constructors
    new : (iADsContainer_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsContainer_native Interface, comMemory::memoryFlag Release) -> iADsContainer_import Value.

end class iADsContainer_import
