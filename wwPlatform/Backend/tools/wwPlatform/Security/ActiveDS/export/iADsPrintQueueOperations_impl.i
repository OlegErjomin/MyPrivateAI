/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPrintQueueOperations_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsPrintQueueOperations_status_get : () -> integer Retval.

predicates
    iADsPrintQueueOperations_printJobs : () -> iADsCollection_native PObject.

predicates
    iADsPrintQueueOperations_pause : ().

predicates
    iADsPrintQueueOperations_resume : ().

predicates
    iADsPrintQueueOperations_purge : ().

end interface iADsPrintQueueOperations_impl
