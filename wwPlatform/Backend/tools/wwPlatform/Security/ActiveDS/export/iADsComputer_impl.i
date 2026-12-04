/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsComputer_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsComputer_computerID_get : () -> string Retval.

predicates
    iADsComputer_site_get : () -> string Retval.

predicates
    iADsComputer_description_get : () -> string Retval.

predicates
    iADsComputer_description_put : (string Retval).

predicates
    iADsComputer_location_get : () -> string Retval.

predicates
    iADsComputer_location_put : (string Retval).

predicates
    iADsComputer_primaryUser_get : () -> string Retval.

predicates
    iADsComputer_primaryUser_put : (string Retval).

predicates
    iADsComputer_owner_get : () -> string Retval.

predicates
    iADsComputer_owner_put : (string Retval).

predicates
    iADsComputer_division_get : () -> string Retval.

predicates
    iADsComputer_division_put : (string Retval).

predicates
    iADsComputer_department_get : () -> string Retval.

predicates
    iADsComputer_department_put : (string Retval).

predicates
    iADsComputer_role_get : () -> string Retval.

predicates
    iADsComputer_role_put : (string Retval).

predicates
    iADsComputer_operatingSystem_get : () -> string Retval.

predicates
    iADsComputer_operatingSystem_put : (string Retval).

predicates
    iADsComputer_operatingSystemVersion_get : () -> string Retval.

predicates
    iADsComputer_operatingSystemVersion_put : (string Retval).

predicates
    iADsComputer_model_get : () -> string Retval.

predicates
    iADsComputer_model_put : (string Retval).

predicates
    iADsComputer_processor_get : () -> string Retval.

predicates
    iADsComputer_processor_put : (string Retval).

predicates
    iADsComputer_processorCount_get : () -> string Retval.

predicates
    iADsComputer_processorCount_put : (string Retval).

predicates
    iADsComputer_memorySize_get : () -> string Retval.

predicates
    iADsComputer_memorySize_put : (string Retval).

predicates
    iADsComputer_storageCapacity_get : () -> string Retval.

predicates
    iADsComputer_storageCapacity_put : (string Retval).

predicates
    iADsComputer_netAddresses_get : () -> comDomains::variant Retval.

predicates
    iADsComputer_netAddresses_put : (comDomains::variant Retval).

end interface iADsComputer_impl
