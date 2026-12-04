/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsGroup_import : iADsGroup_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsGroup_native Interface).

predicates
    newOrNull : (iADsGroup_native Interface) -> iADsGroup_import Value.

constructors
    new : (iADsGroup_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsGroup_native Interface, comMemory::memoryFlag Release) -> iADsGroup_import Value.

end class iADsGroup_import
