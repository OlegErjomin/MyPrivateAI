/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsReplicaPointer_impl
    open activeds_types

predicates
    iADsReplicaPointer_serverName_get : () -> string Retval.

predicates
    iADsReplicaPointer_serverName_put : (string Retval).

predicates
    iADsReplicaPointer_replicaType_get : () -> integer Retval.

predicates
    iADsReplicaPointer_replicaType_put : (integer Retval).

predicates
    iADsReplicaPointer_replicaNumber_get : () -> integer Retval.

predicates
    iADsReplicaPointer_replicaNumber_put : (integer Retval).

predicates
    iADsReplicaPointer_count_get : () -> integer Retval.

predicates
    iADsReplicaPointer_count_put : (integer Retval).

predicates
    iADsReplicaPointer_replicaAddressHints_get : () -> comDomains::variant Retval.

predicates
    iADsReplicaPointer_replicaAddressHints_put : (comDomains::variant Retval).

end interface iADsReplicaPointer_impl
