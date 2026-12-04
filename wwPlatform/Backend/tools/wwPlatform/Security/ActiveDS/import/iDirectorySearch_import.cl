/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iDirectorySearch_import : iDirectorySearch_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iDirectorySearch_native Interface).

predicates
    newOrNull : (iDirectorySearch_native Interface) -> iDirectorySearch_import Value.

constructors
    new : (iDirectorySearch_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iDirectorySearch_native Interface, comMemory::memoryFlag Release) -> iDirectorySearch_import Value.

end class iDirectorySearch_import
