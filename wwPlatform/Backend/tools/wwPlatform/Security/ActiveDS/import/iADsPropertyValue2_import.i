/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyValue2_import supports comDispInterface

predicates
    getObjectProperty : (memory::pInteger LnADsType) -> comDomains::variant PvProp.

predicates
    putObjectProperty : (integer LnADsType, comDomains::variant VProp).

predicates
    iADsPropertyValue2_native : () -> iADsPropertyValue2_native Native.

end interface iADsPropertyValue2_import
