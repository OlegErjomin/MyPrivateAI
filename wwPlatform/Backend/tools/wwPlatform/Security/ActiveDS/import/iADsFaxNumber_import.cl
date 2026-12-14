/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsFaxNumber_import : iADsFaxNumber_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsFaxNumber_native Interface).

predicates
    newOrNull : (iADsFaxNumber_native Interface) -> iADsFaxNumber_import Value.

constructors
    new : (iADsFaxNumber_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsFaxNumber_native Interface, comMemory::memoryFlag Release) -> iADsFaxNumber_import Value.

end class iADsFaxNumber_import
