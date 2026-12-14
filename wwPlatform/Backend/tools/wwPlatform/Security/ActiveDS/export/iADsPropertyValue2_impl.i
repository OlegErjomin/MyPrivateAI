/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPropertyValue2_impl
    open activeds_types

predicates
    iADsPropertyValue2_getObjectProperty : (memory::pInteger LnADsType) -> comDomains::variant PvProp.

predicates
    iADsPropertyValue2_putObjectProperty : (integer LnADsType, comDomains::variant VProp).

end interface iADsPropertyValue2_impl
