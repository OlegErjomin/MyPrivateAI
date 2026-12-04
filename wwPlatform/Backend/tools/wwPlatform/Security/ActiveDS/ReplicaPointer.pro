/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement replicaPointer inherits iADsReplicaPointer_import

clauses
    get_IADsReplicaPointer_import() = This.

clauses
    new() :-
        iADsReplicaPointer_import::newComponent(componentClassID).

end implement replicaPointer
