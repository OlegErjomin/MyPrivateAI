/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsObjectOptions_import : iADsObjectOptions_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsObjectOptions_native Interface).

predicates
    newOrNull : (iADsObjectOptions_native Interface) -> iADsObjectOptions_import Value.

constructors
    new : (iADsObjectOptions_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsObjectOptions_native Interface, comMemory::memoryFlag Release) -> iADsObjectOptions_import Value.

end class iADsObjectOptions_import
