/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsLocality_import supports iADs_import

properties
    description : string.

properties
    localityName : string.

properties
    postalAddress : string.

properties
    seeAlso : comDomains::variant.

predicates
    iADsLocality_native : () -> iADsLocality_native Native.

end interface iADsLocality_import
