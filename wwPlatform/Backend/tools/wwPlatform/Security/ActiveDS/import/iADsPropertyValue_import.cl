/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPropertyValue_import : iADsPropertyValue_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPropertyValue_native Interface).

predicates
    newOrNull : (iADsPropertyValue_native Interface) -> iADsPropertyValue_import Value.

constructors
    new : (iADsPropertyValue_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPropertyValue_native Interface, comMemory::memoryFlag Release) -> iADsPropertyValue_import Value.

end class iADsPropertyValue_import
