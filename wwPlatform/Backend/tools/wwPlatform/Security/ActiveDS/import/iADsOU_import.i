/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsOU_import supports iADs_import

properties
    description : string.

properties
    localityName : string.

properties
    postalAddress : string.

properties
    telephoneNumber : string.

properties
    faxNumber : string.

properties
    seeAlso : comDomains::variant.

properties
    businessCategory : string.

predicates
    iADsOU_native : () -> iADsOU_native Native.

end interface iADsOU_import
