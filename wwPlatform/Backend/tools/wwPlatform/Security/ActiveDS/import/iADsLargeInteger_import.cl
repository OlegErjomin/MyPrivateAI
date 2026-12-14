/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsLargeInteger_import : iADsLargeInteger_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsLargeInteger_native Interface).

predicates
    newOrNull : (iADsLargeInteger_native Interface) -> iADsLargeInteger_import Value.

constructors
    new : (iADsLargeInteger_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsLargeInteger_native Interface, comMemory::memoryFlag Release) -> iADsLargeInteger_import Value.

end class iADsLargeInteger_import
