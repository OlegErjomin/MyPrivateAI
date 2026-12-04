/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsDNWithBinary_import : iADsDNWithBinary_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsDNWithBinary_native Interface).

predicates
    newOrNull : (iADsDNWithBinary_native Interface) -> iADsDNWithBinary_import Value.

constructors
    new : (iADsDNWithBinary_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsDNWithBinary_native Interface, comMemory::memoryFlag Release) -> iADsDNWithBinary_import Value.

end class iADsDNWithBinary_import
