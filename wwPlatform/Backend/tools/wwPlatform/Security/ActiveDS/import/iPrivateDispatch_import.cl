/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iPrivateDispatch_import : iPrivateDispatch_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iPrivateDispatch_native Interface).

predicates
    newOrNull : (iPrivateDispatch_native Interface) -> iPrivateDispatch_import Value.

constructors
    new : (iPrivateDispatch_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iPrivateDispatch_native Interface, comMemory::memoryFlag Release) -> iPrivateDispatch_import Value.

end class iPrivateDispatch_import
