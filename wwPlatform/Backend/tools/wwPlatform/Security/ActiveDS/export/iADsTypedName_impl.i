/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsTypedName_impl
    open activeds_types

predicates
    iADsTypedName_objectName_get : () -> string Retval.

predicates
    iADsTypedName_objectName_put : (string Retval).

predicates
    iADsTypedName_level_get : () -> integer Retval.

predicates
    iADsTypedName_level_put : (integer Retval).

predicates
    iADsTypedName_interval_get : () -> integer Retval.

predicates
    iADsTypedName_interval_put : (integer Retval).

end interface iADsTypedName_impl
