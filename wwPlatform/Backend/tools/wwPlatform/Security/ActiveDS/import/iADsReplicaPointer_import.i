/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsReplicaPointer_import supports comDispInterface

properties
    serverName : string.

properties
    replicaType : integer.

properties
    replicaNumber : integer.

properties
    count : integer.

properties
    replicaAddressHints : comDomains::variant.

predicates
    iADsReplicaPointer_native : () -> iADsReplicaPointer_native Native.

end interface iADsReplicaPointer_import
