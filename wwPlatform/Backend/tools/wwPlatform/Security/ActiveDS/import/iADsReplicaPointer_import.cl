/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class iADsReplicaPointer_import : iADsReplicaPointer_import

constructors
    newComponent : (comDomains::nativeClassID ComponentClassID).

constructors
    newQuery : (comInterface InterfaceToQuery).

constructors
    new : (iADsReplicaPointer_native Interface).

predicates
    newOrNull : (iADsReplicaPointer_native Interface) -> iADsReplicaPointer_import Value.

constructors
    new : (iADsReplicaPointer_native Interface, comMemory::memoryFlag Release).

predicates
    newOrNull : (iADsReplicaPointer_native Interface, comMemory::memoryFlag Release) -> iADsReplicaPointer_import Value.

end class iADsReplicaPointer_import
