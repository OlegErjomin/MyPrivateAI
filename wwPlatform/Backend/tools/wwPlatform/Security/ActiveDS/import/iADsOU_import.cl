/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsOU_import : iADsOU_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsOU_native Interface).

predicates
    newOrNull : (iADsOU_native Interface) -> iADsOU_import Value.

constructors
    new : (iADsOU_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsOU_native Interface, comMemory::memoryFlag Release) -> iADsOU_import Value.

end class iADsOU_import
