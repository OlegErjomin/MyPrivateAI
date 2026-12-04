/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iPrivateUnknown_import : iPrivateUnknown_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iPrivateUnknown_native Interface).

predicates
    newOrNull : (iPrivateUnknown_native Interface) -> iPrivateUnknown_import Value.

constructors
    new : (iPrivateUnknown_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iPrivateUnknown_native Interface, comMemory::memoryFlag Release) -> iPrivateUnknown_import Value.

end class iPrivateUnknown_import
