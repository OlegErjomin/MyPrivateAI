/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsTypedName_import : iADsTypedName_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsTypedName_native Interface).

predicates
    newOrNull : (iADsTypedName_native Interface) -> iADsTypedName_import Value.

constructors
    new : (iADsTypedName_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsTypedName_native Interface, comMemory::memoryFlag Release) -> iADsTypedName_import Value.

end class iADsTypedName_import
