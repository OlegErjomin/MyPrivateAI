/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsServiceOperations_import : iADsServiceOperations_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsServiceOperations_native Interface).

predicates
    newOrNull : (iADsServiceOperations_native Interface) -> iADsServiceOperations_import Value.

constructors
    new : (iADsServiceOperations_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsServiceOperations_native Interface, comMemory::memoryFlag Release) -> iADsServiceOperations_import Value.

end class iADsServiceOperations_import
