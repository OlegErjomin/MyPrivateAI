/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsTimestamp_import : iADsTimestamp_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsTimestamp_native Interface).

predicates
    newOrNull : (iADsTimestamp_native Interface) -> iADsTimestamp_import Value.

constructors
    new : (iADsTimestamp_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsTimestamp_native Interface, comMemory::memoryFlag Release) -> iADsTimestamp_import Value.

end class iADsTimestamp_import
