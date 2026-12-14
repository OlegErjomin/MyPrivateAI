/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsAcl_import : iADsAcl_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsAcl_native Interface).

predicates
    newOrNull : (iADsAcl_native Interface) -> iADsAcl_import Value.

constructors
    new : (iADsAcl_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsAcl_native Interface, comMemory::memoryFlag Release) -> iADsAcl_import Value.

end class iADsAcl_import
