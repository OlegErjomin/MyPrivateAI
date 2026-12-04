/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsFaxNumber_impl
    open activeds_types

predicates
    iADsFaxNumber_telephoneNumber_get : () -> string Retval.

predicates
    iADsFaxNumber_telephoneNumber_put : (string Retval).

predicates
    iADsFaxNumber_parameters_get : () -> comDomains::variant Retval.

predicates
    iADsFaxNumber_parameters_put : (comDomains::variant Retval).

end interface iADsFaxNumber_impl
