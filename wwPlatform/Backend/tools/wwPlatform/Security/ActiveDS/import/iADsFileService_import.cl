/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsFileService_import : iADsFileService_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsFileService_native Interface).

predicates
    newOrNull : (iADsFileService_native Interface) -> iADsFileService_import Value.

constructors
    new : (iADsFileService_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsFileService_native Interface, comMemory::memoryFlag Release) -> iADsFileService_import Value.

end class iADsFileService_import
