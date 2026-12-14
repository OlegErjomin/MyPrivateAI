/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsO_import : iADsO_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsO_native Interface).

predicates
    newOrNull : (iADsO_native Interface) -> iADsO_import Value.

constructors
    new : (iADsO_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsO_native Interface, comMemory::memoryFlag Release) -> iADsO_import Value.

end class iADsO_import
