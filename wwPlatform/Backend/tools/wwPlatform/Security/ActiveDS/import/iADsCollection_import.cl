/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsCollection_import : iADsCollection_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsCollection_native Interface).

predicates
    newOrNull : (iADsCollection_native Interface) -> iADsCollection_import Value.

constructors
    new : (iADsCollection_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsCollection_native Interface, comMemory::memoryFlag Release) -> iADsCollection_import Value.

end class iADsCollection_import
