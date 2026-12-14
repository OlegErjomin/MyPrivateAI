/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsSecurityUtility_import : iADsSecurityUtility_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsSecurityUtility_native Interface).

predicates
    newOrNull : (iADsSecurityUtility_native Interface) -> iADsSecurityUtility_import Value.

constructors
    new : (iADsSecurityUtility_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsSecurityUtility_native Interface, comMemory::memoryFlag Release) -> iADsSecurityUtility_import Value.

end class iADsSecurityUtility_import
