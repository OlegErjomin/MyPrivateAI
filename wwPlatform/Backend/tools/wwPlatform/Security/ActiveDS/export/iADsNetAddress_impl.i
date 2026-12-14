/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsNetAddress_impl
    open activeds_types

predicates
    iADsNetAddress_addressType_get : () -> integer Retval.

predicates
    iADsNetAddress_addressType_put : (integer Retval).

predicates
    iADsNetAddress_address_get : () -> comDomains::variant Retval.

predicates
    iADsNetAddress_address_put : (comDomains::variant Retval).

end interface iADsNetAddress_impl
