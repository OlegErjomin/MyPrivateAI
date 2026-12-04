/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPropertyEntry_import : iADsPropertyEntry_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPropertyEntry_native Interface).

predicates
    newOrNull : (iADsPropertyEntry_native Interface) -> iADsPropertyEntry_import Value.

constructors
    new : (iADsPropertyEntry_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPropertyEntry_native Interface, comMemory::memoryFlag Release) -> iADsPropertyEntry_import Value.

end class iADsPropertyEntry_import
