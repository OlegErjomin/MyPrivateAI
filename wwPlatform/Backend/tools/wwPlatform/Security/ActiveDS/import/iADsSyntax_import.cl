/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsSyntax_import : iADsSyntax_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsSyntax_native Interface).

predicates
    newOrNull : (iADsSyntax_native Interface) -> iADsSyntax_import Value.

constructors
    new : (iADsSyntax_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsSyntax_native Interface, comMemory::memoryFlag Release) -> iADsSyntax_import Value.

end class iADsSyntax_import
