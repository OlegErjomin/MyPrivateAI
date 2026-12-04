/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsNameTranslate_import : iADsNameTranslate_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsNameTranslate_native Interface).

predicates
    newOrNull : (iADsNameTranslate_native Interface) -> iADsNameTranslate_import Value.

constructors
    new : (iADsNameTranslate_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsNameTranslate_native Interface, comMemory::memoryFlag Release) -> iADsNameTranslate_import Value.

end class iADsNameTranslate_import
