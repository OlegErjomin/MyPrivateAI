/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsOpenDSObject_import : iADsOpenDSObject_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsOpenDSObject_native Interface).

predicates
    newOrNull : (iADsOpenDSObject_native Interface) -> iADsOpenDSObject_import Value.

constructors
    new : (iADsOpenDSObject_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsOpenDSObject_native Interface, comMemory::memoryFlag Release) -> iADsOpenDSObject_import Value.

end class iADsOpenDSObject_import
