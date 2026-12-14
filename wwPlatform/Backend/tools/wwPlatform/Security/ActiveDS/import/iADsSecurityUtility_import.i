/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSecurityUtility_import supports comDispInterface

predicates
    getSecurityDescriptor : (comDomains::variant VarPath, integer LPathFormat, integer LFormat) -> comDomains::variant PVariant.

predicates
    setSecurityDescriptor : (comDomains::variant VarPath, integer LPathFormat, comDomains::variant VarData, integer LDataFormat).

predicates
    convertSecurityDescriptor : (comDomains::variant VarSD, integer LDataFormat, integer LOutFormat) -> comDomains::variant PResult.

properties
    securityMask : integer.

predicates
    iADsSecurityUtility_native : () -> iADsSecurityUtility_native Native.

end interface iADsSecurityUtility_import
