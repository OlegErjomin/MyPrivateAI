/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsFileServiceOperations_import : iADsFileServiceOperations_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsFileServiceOperations_native Interface).

predicates
    newOrNull : (iADsFileServiceOperations_native Interface) -> iADsFileServiceOperations_import Value.

constructors
    new : (iADsFileServiceOperations_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsFileServiceOperations_native Interface, comMemory::memoryFlag Release) -> iADsFileServiceOperations_import Value.

end class iADsFileServiceOperations_import
