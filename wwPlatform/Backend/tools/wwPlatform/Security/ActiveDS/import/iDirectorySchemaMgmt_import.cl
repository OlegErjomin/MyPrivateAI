/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iDirectorySchemaMgmt_import : iDirectorySchemaMgmt_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iDirectorySchemaMgmt_native Interface).

predicates
    newOrNull : (iDirectorySchemaMgmt_native Interface) -> iDirectorySchemaMgmt_import Value.

constructors
    new : (iDirectorySchemaMgmt_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iDirectorySchemaMgmt_native Interface, comMemory::memoryFlag Release) -> iDirectorySchemaMgmt_import Value.

end class iDirectorySchemaMgmt_import
