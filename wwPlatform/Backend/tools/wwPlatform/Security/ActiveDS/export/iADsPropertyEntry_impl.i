/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPropertyEntry_impl
    open activeds_types

predicates
    iADsPropertyEntry_clear : ().

predicates
    iADsPropertyEntry_name_get : () -> string Retval.

predicates
    iADsPropertyEntry_name_put : (string Retval).

predicates
    iADsPropertyEntry_aDsType_get : () -> integer Retval.

predicates
    iADsPropertyEntry_aDsType_put : (integer Retval).

predicates
    iADsPropertyEntry_controlCode_get : () -> integer Retval.

predicates
    iADsPropertyEntry_controlCode_put : (integer Retval).

predicates
    iADsPropertyEntry_values_get : () -> comDomains::variant Retval.

predicates
    iADsPropertyEntry_values_put : (comDomains::variant Retval).

end interface iADsPropertyEntry_impl
