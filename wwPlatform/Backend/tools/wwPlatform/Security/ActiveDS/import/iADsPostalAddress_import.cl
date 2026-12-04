/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsPostalAddress_import : iADsPostalAddress_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsPostalAddress_native Interface).

predicates
    newOrNull : (iADsPostalAddress_native Interface) -> iADsPostalAddress_import Value.

constructors
    new : (iADsPostalAddress_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsPostalAddress_native Interface, comMemory::memoryFlag Release) -> iADsPostalAddress_import Value.

end class iADsPostalAddress_import
