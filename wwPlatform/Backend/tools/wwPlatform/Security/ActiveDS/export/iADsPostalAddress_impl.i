/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPostalAddress_impl
    open activeds_types

predicates
    iADsPostalAddress_postalAddress_get : () -> comDomains::variant Retval.

predicates
    iADsPostalAddress_postalAddress_put : (comDomains::variant Retval).

end interface iADsPostalAddress_impl
