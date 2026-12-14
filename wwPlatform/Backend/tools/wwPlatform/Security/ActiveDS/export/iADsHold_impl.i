/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsHold_impl
    open activeds_types

predicates
    iADsHold_objectName_get : () -> string Retval.

predicates
    iADsHold_objectName_put : (string Retval).

predicates
    iADsHold_amount_get : () -> integer Retval.

predicates
    iADsHold_amount_put : (integer Retval).

end interface iADsHold_impl
