/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADs_import : iADs_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADs_native Interface).

predicates
    newOrNull : (iADs_native Interface) -> iADs_import Value.

constructors
    new : (iADs_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADs_native Interface, comMemory::memoryFlag Release) -> iADs_import Value.

end class iADs_import
