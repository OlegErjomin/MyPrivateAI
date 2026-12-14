/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsMembers_import : iADsMembers_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsMembers_native Interface).

predicates
    newOrNull : (iADsMembers_native Interface) -> iADsMembers_import Value.

constructors
    new : (iADsMembers_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsMembers_native Interface, comMemory::memoryFlag Release) -> iADsMembers_import Value.

end class iADsMembers_import
