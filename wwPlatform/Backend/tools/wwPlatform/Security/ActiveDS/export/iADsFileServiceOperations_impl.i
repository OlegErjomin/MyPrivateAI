/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsFileServiceOperations_impl
    supports iADsServiceOperations_impl
    open activeds_types

predicates
    iADsFileServiceOperations_sessions : () -> iADsCollection_native PpSessions.

predicates
    iADsFileServiceOperations_resources : () -> iADsCollection_native PpResources.

end interface iADsFileServiceOperations_impl
