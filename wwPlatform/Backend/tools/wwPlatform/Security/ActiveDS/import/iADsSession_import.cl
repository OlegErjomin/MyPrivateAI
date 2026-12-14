/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsSession_import : iADsSession_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsSession_native Interface).

predicates
    newOrNull : (iADsSession_native Interface) -> iADsSession_import Value.

constructors
    new : (iADsSession_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsSession_native Interface, comMemory::memoryFlag Release) -> iADsSession_import Value.

end class iADsSession_import
