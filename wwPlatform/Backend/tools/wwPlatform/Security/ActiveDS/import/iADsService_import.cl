/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsService_import : iADsService_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsService_native Interface).

predicates
    newOrNull : (iADsService_native Interface) -> iADsService_import Value.

constructors
    new : (iADsService_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsService_native Interface, comMemory::memoryFlag Release) -> iADsService_import Value.

end class iADsService_import
