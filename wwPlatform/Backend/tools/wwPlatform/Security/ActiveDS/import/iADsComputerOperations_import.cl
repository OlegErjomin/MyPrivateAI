/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsComputerOperations_import : iADsComputerOperations_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsComputerOperations_native Interface).

predicates
    newOrNull : (iADsComputerOperations_native Interface) -> iADsComputerOperations_import Value.

constructors
    new : (iADsComputerOperations_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsComputerOperations_native Interface, comMemory::memoryFlag Release) -> iADsComputerOperations_import Value.

end class iADsComputerOperations_import
