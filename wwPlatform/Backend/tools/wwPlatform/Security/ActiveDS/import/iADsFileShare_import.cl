/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsFileShare_import : iADsFileShare_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsFileShare_native Interface).

predicates
    newOrNull : (iADsFileShare_native Interface) -> iADsFileShare_import Value.

constructors
    new : (iADsFileShare_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsFileShare_native Interface, comMemory::memoryFlag Release) -> iADsFileShare_import Value.

end class iADsFileShare_import
