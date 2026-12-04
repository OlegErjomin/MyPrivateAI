/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFaxNumber_import supports comDispInterface

properties
    telephoneNumber : string.

properties
    parameters : comDomains::variant.

predicates
    iADsFaxNumber_native : () -> iADsFaxNumber_native Native.

end interface iADsFaxNumber_import
