/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsDeleteOps_import : iADsDeleteOps_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsDeleteOps_native Interface).

predicates
    newOrNull : (iADsDeleteOps_native Interface) -> iADsDeleteOps_import Value.

constructors
    new : (iADsDeleteOps_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsDeleteOps_native Interface, comMemory::memoryFlag Release) -> iADsDeleteOps_import Value.

end class iADsDeleteOps_import
