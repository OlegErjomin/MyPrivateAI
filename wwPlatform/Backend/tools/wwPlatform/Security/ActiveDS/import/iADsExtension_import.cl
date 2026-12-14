/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsExtension_import : iADsExtension_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsExtension_native Interface).

predicates
    newOrNull : (iADsExtension_native Interface) -> iADsExtension_import Value.

constructors
    new : (iADsExtension_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsExtension_native Interface, comMemory::memoryFlag Release) -> iADsExtension_import Value.

end class iADsExtension_import
