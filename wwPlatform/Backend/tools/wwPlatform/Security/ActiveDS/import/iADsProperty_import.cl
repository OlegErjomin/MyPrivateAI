/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsProperty_import : iADsProperty_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsProperty_native Interface).

predicates
    newOrNull : (iADsProperty_native Interface) -> iADsProperty_import Value.

constructors
    new : (iADsProperty_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsProperty_native Interface, comMemory::memoryFlag Release) -> iADsProperty_import Value.

end class iADsProperty_import
