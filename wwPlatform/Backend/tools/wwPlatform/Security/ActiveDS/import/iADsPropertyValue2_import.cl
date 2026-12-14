/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPropertyValue2_import : iADsPropertyValue2_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPropertyValue2_native Interface).

predicates
    newOrNull : (iADsPropertyValue2_native Interface) -> iADsPropertyValue2_import Value.

constructors
    new : (iADsPropertyValue2_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPropertyValue2_native Interface, comMemory::memoryFlag Release) -> iADsPropertyValue2_import Value.

end class iADsPropertyValue2_import
