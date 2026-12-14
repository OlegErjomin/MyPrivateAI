/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iDirectoryObject_import : iDirectoryObject_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iDirectoryObject_native Interface).

predicates
    newOrNull : (iDirectoryObject_native Interface) -> iDirectoryObject_import Value.

constructors
    new : (iDirectoryObject_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iDirectoryObject_native Interface, comMemory::memoryFlag Release) -> iDirectoryObject_import Value.

end class iDirectoryObject_import
