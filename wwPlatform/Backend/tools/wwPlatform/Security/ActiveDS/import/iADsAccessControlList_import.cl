/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsAccessControlList_import : iADsAccessControlList_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsAccessControlList_native Interface).

predicates
    newOrNull : (iADsAccessControlList_native Interface) -> iADsAccessControlList_import Value.

constructors
    new : (iADsAccessControlList_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsAccessControlList_native Interface, comMemory::memoryFlag Release) -> iADsAccessControlList_import Value.

end class iADsAccessControlList_import
