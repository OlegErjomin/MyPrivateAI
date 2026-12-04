/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsClass_import : iADsClass_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsClass_native Interface).

predicates
    newOrNull : (iADsClass_native Interface) -> iADsClass_import Value.

constructors
    new : (iADsClass_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsClass_native Interface, comMemory::memoryFlag Release) -> iADsClass_import Value.

end class iADsClass_import
