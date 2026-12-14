/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsLocality_import : iADsLocality_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsLocality_native Interface).

predicates
    newOrNull : (iADsLocality_native Interface) -> iADsLocality_import Value.

constructors
    new : (iADsLocality_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsLocality_native Interface, comMemory::memoryFlag Release) -> iADsLocality_import Value.

end class iADsLocality_import
