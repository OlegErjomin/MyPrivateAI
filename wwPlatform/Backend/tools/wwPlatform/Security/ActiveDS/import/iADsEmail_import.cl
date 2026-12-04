/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsEmail_import : iADsEmail_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsEmail_native Interface).

predicates
    newOrNull : (iADsEmail_native Interface) -> iADsEmail_import Value.

constructors
    new : (iADsEmail_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsEmail_native Interface, comMemory::memoryFlag Release) -> iADsEmail_import Value.

end class iADsEmail_import
