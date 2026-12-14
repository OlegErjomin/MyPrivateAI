/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsComputer_import : iADsComputer_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsComputer_native Interface).

predicates
    newOrNull : (iADsComputer_native Interface) -> iADsComputer_import Value.

constructors
    new : (iADsComputer_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsComputer_native Interface, comMemory::memoryFlag Release) -> iADsComputer_import Value.

end class iADsComputer_import
