/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsNetAddress_import : iADsNetAddress_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsNetAddress_native Interface).

predicates
    newOrNull : (iADsNetAddress_native Interface) -> iADsNetAddress_import Value.

constructors
    new : (iADsNetAddress_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsNetAddress_native Interface, comMemory::memoryFlag Release) -> iADsNetAddress_import Value.

end class iADsNetAddress_import
