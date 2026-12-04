/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsAccessControlEntry_import : iADsAccessControlEntry_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsAccessControlEntry_native Interface).

predicates
    newOrNull : (iADsAccessControlEntry_native Interface) -> iADsAccessControlEntry_import Value.

constructors
    new : (iADsAccessControlEntry_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsAccessControlEntry_native Interface, comMemory::memoryFlag Release) -> iADsAccessControlEntry_import Value.

end class iADsAccessControlEntry_import
