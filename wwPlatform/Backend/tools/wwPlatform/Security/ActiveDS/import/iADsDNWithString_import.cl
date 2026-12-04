/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsDNWithString_import : iADsDNWithString_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsDNWithString_native Interface).

predicates
    newOrNull : (iADsDNWithString_native Interface) -> iADsDNWithString_import Value.

constructors
    new : (iADsDNWithString_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsDNWithString_native Interface, comMemory::memoryFlag Release) -> iADsDNWithString_import Value.

end class iADsDNWithString_import
