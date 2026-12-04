/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsCaseIgnoreList_import : iADsCaseIgnoreList_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsCaseIgnoreList_native Interface).

predicates
    newOrNull : (iADsCaseIgnoreList_native Interface) -> iADsCaseIgnoreList_import Value.

constructors
    new : (iADsCaseIgnoreList_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsCaseIgnoreList_native Interface, comMemory::memoryFlag Release) -> iADsCaseIgnoreList_import Value.

end class iADsCaseIgnoreList_import
