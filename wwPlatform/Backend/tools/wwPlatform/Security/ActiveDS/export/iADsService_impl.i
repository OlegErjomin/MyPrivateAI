/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsService_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsService_hostComputer_get : () -> string Retval.

predicates
    iADsService_hostComputer_put : (string Retval).

predicates
    iADsService_displayName_get : () -> string Retval.

predicates
    iADsService_displayName_put : (string Retval).

predicates
    iADsService_version_get : () -> string Retval.

predicates
    iADsService_version_put : (string Retval).

predicates
    iADsService_serviceType_get : () -> integer Retval.

predicates
    iADsService_serviceType_put : (integer Retval).

predicates
    iADsService_startType_get : () -> integer Retval.

predicates
    iADsService_startType_put : (integer Retval).

predicates
    iADsService_path_get : () -> string Retval.

predicates
    iADsService_path_put : (string Retval).

predicates
    iADsService_startupParameters_get : () -> string Retval.

predicates
    iADsService_startupParameters_put : (string Retval).

predicates
    iADsService_errorControl_get : () -> integer Retval.

predicates
    iADsService_errorControl_put : (integer Retval).

predicates
    iADsService_loadOrderGroup_get : () -> string Retval.

predicates
    iADsService_loadOrderGroup_put : (string Retval).

predicates
    iADsService_serviceAccountName_get : () -> string Retval.

predicates
    iADsService_serviceAccountName_put : (string Retval).

predicates
    iADsService_serviceAccountPath_get : () -> string Retval.

predicates
    iADsService_serviceAccountPath_put : (string Retval).

predicates
    iADsService_dependencies_get : () -> comDomains::variant Retval.

predicates
    iADsService_dependencies_put : (comDomains::variant Retval).

end interface iADsService_impl
