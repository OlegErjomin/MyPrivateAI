/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsObjectOptions_import supports comDispInterface

predicates
    getOption : (integer LnOption) -> comDomains::variant PvValue.

predicates
    setOption : (integer LnOption, comDomains::variant VValue).

predicates
    iADsObjectOptions_native : () -> iADsObjectOptions_native Native.

end interface iADsObjectOptions_import
