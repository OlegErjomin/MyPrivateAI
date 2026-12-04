/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPropertyList_import : iADsPropertyList_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPropertyList_native Interface).

predicates
    newOrNull : (iADsPropertyList_native Interface) -> iADsPropertyList_import Value.

constructors
    new : (iADsPropertyList_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPropertyList_native Interface, comMemory::memoryFlag Release) -> iADsPropertyList_import Value.

end class iADsPropertyList_import
