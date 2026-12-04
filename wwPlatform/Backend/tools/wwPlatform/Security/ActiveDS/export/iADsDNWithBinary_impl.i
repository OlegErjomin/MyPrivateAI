/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsDNWithBinary_impl
    open activeds_types

predicates
    iADsDNWithBinary_binaryValue_get : () -> comDomains::variant Retval.

predicates
    iADsDNWithBinary_binaryValue_put : (comDomains::variant Retval).

predicates
    iADsDNWithBinary_dNString_get : () -> string Retval.

predicates
    iADsDNWithBinary_dNString_put : (string Retval).

end interface iADsDNWithBinary_impl
