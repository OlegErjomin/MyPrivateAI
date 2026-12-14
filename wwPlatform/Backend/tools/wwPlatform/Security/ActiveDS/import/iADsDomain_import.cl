/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsDomain_import : iADsDomain_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsDomain_native Interface).

predicates
    newOrNull : (iADsDomain_native Interface) -> iADsDomain_import Value.

constructors
    new : (iADsDomain_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsDomain_native Interface, comMemory::memoryFlag Release) -> iADsDomain_import Value.

end class iADsDomain_import
