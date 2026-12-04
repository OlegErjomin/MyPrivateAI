/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsDNWithString_impl
    open activeds_types

predicates
    iADsDNWithString_stringValue_get : () -> string Retval.

predicates
    iADsDNWithString_stringValue_put : (string Retval).

predicates
    iADsDNWithString_dNString_get : () -> string Retval.

predicates
    iADsDNWithString_dNString_put : (string Retval).

end interface iADsDNWithString_impl
