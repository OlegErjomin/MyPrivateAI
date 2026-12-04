/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsOctetList_import : iADsOctetList_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsOctetList_native Interface).

predicates
    newOrNull : (iADsOctetList_native Interface) -> iADsOctetList_import Value.

constructors
    new : (iADsOctetList_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsOctetList_native Interface, comMemory::memoryFlag Release) -> iADsOctetList_import Value.

end class iADsOctetList_import
