/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsEmail_impl
    open activeds_types

predicates
    iADsEmail_type_get : () -> integer Retval.

predicates
    iADsEmail_type_put : (integer Retval).

predicates
    iADsEmail_address_get : () -> string Retval.

predicates
    iADsEmail_address_put : (string Retval).

end interface iADsEmail_impl
