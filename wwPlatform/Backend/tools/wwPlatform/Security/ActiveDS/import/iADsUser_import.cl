/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsUser_import : iADsUser_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsUser_native Interface).

predicates
    newOrNull : (iADsUser_native Interface) -> iADsUser_import Value.

constructors
    new : (iADsUser_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsUser_native Interface, comMemory::memoryFlag Release) -> iADsUser_import Value.

end class iADsUser_import
