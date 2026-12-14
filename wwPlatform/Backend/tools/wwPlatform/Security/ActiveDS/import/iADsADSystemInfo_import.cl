/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsADSystemInfo_import : iADsADSystemInfo_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsADSystemInfo_native Interface).

predicates
    newOrNull : (iADsADSystemInfo_native Interface) -> iADsADSystemInfo_import Value.

constructors
    new : (iADsADSystemInfo_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsADSystemInfo_native Interface, comMemory::memoryFlag Release) -> iADsADSystemInfo_import Value.

end class iADsADSystemInfo_import
