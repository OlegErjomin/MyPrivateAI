/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsOctetList_impl
    open activeds_types

predicates
    iADsOctetList_octetList_get : () -> comDomains::variant Retval.

predicates
    iADsOctetList_octetList_put : (comDomains::variant Retval).

end interface iADsOctetList_impl
