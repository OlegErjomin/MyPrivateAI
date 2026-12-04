/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyEntry_import supports comDispInterface

predicates
    clear : ().

properties
    name : string.

properties
    aDsType : integer.

properties
    controlCode : integer.

properties
    values : comDomains::variant.

predicates
    iADsPropertyEntry_native : () -> iADsPropertyEntry_native Native.

end interface iADsPropertyEntry_import
