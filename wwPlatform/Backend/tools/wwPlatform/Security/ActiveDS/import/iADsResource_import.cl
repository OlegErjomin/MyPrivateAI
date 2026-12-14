/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsResource_import : iADsResource_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsResource_native Interface).

predicates
    newOrNull : (iADsResource_native Interface) -> iADsResource_import Value.

constructors
    new : (iADsResource_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsResource_native Interface, comMemory::memoryFlag Release) -> iADsResource_import Value.

end class iADsResource_import
