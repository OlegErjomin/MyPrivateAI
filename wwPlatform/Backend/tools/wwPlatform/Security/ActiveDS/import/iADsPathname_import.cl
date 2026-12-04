/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPathname_import : iADsPathname_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPathname_native Interface).

predicates
    newOrNull : (iADsPathname_native Interface) -> iADsPathname_import Value.

constructors
    new : (iADsPathname_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPathname_native Interface, comMemory::memoryFlag Release) -> iADsPathname_import Value.

end class iADsPathname_import
