/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPostalAddress_import supports comDispInterface

properties
    postalAddress : comDomains::variant.

predicates
    iADsPostalAddress_native : () -> iADsPostalAddress_native Native.

end interface iADsPostalAddress_import
