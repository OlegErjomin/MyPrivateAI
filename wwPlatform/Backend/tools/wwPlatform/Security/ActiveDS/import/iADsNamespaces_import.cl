/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsNamespaces_import : iADsNamespaces_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsNamespaces_native Interface).

predicates
    newOrNull : (iADsNamespaces_native Interface) -> iADsNamespaces_import Value.

constructors
    new : (iADsNamespaces_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsNamespaces_native Interface, comMemory::memoryFlag Release) -> iADsNamespaces_import Value.

end class iADsNamespaces_import
