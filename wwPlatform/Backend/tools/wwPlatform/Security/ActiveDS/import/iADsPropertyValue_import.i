/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyValue_import supports comDispInterface

predicates
    clear : ().

properties
    aDsType : integer.

properties
    dNString : string.

properties
    caseExactString : string.

properties
    caseIgnoreString : string.

properties
    printableString : string.

properties
    numericString : string.

properties
    boolean : integer.

properties
    integer : integer.

properties
    octetString : comDomains::variant.

properties
    securityDescriptor : iDispatch.

properties
    largeInteger : iDispatch.

properties
    uTCTime : comDomains::oleDate.

predicates
    iADsPropertyValue_native : () -> iADsPropertyValue_native Native.

end interface iADsPropertyValue_import
