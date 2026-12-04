/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPath_import : iADsPath_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPath_native Interface).

predicates
    newOrNull : (iADsPath_native Interface) -> iADsPath_import Value.

constructors
    new : (iADsPath_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPath_native Interface, comMemory::memoryFlag Release) -> iADsPath_import Value.

end class iADsPath_import
