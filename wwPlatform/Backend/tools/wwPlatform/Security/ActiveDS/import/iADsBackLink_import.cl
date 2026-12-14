/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsBackLink_import : iADsBackLink_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsBackLink_native Interface).

predicates
    newOrNull : (iADsBackLink_native Interface) -> iADsBackLink_import Value.

constructors
    new : (iADsBackLink_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsBackLink_native Interface, comMemory::memoryFlag Release) -> iADsBackLink_import Value.

end class iADsBackLink_import
