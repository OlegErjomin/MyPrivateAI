/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsO_import supports iADs_import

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

predicates
    iADsO_native : () -> iADsO_native Native.

end interface iADsO_import
