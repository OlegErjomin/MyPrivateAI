/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPrintQueue_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsPrintQueue_printerPath_get : () -> string Retval.

predicates
    iADsPrintQueue_printerPath_put : (string Retval).

predicates
    iADsPrintQueue_model_get : () -> string Retval.

predicates
    iADsPrintQueue_model_put : (string Retval).

predicates
    iADsPrintQueue_datatype_get : () -> string Retval.

predicates
    iADsPrintQueue_datatype_put : (string Retval).

predicates
    iADsPrintQueue_printProcessor_get : () -> string Retval.

predicates
    iADsPrintQueue_printProcessor_put : (string Retval).

predicates
    iADsPrintQueue_description_get : () -> string Retval.

predicates
    iADsPrintQueue_description_put : (string Retval).

predicates
    iADsPrintQueue_location_get : () -> string Retval.

predicates
    iADsPrintQueue_location_put : (string Retval).

predicates
    iADsPrintQueue_startTime_get : () -> comDomains::oleDate Retval.

predicates
    iADsPrintQueue_startTime_put : (comDomains::oleDate Retval).

predicates
    iADsPrintQueue_untilTime_get : () -> comDomains::oleDate Retval.

predicates
    iADsPrintQueue_untilTime_put : (comDomains::oleDate Retval).

predicates
    iADsPrintQueue_defaultJobPriority_get : () -> integer Retval.

predicates
    iADsPrintQueue_defaultJobPriority_put : (integer Retval).

predicates
    iADsPrintQueue_priority_get : () -> integer Retval.

predicates
    iADsPrintQueue_priority_put : (integer Retval).

predicates
    iADsPrintQueue_bannerPage_get : () -> string Retval.

predicates
    iADsPrintQueue_bannerPage_put : (string Retval).

predicates
    iADsPrintQueue_printDevices_get : () -> comDomains::variant Retval.

predicates
    iADsPrintQueue_printDevices_put : (comDomains::variant Retval).

predicates
    iADsPrintQueue_netAddresses_get : () -> comDomains::variant Retval.

predicates
    iADsPrintQueue_netAddresses_put : (comDomains::variant Retval).

end interface iADsPrintQueue_impl
