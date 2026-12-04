/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsObjectOptions_impl
    open activeds_types

predicates
    iADsObjectOptions_getOption : (integer LnOption) -> comDomains::variant PvValue.

predicates
    iADsObjectOptions_setOption : (integer LnOption, comDomains::variant VValue).

end interface iADsObjectOptions_impl
