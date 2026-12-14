/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsSecurityUtility_impl
    open activeds_types

predicates
    iADsSecurityUtility_getSecurityDescriptor : (comDomains::variant VarPath, integer LPathFormat, integer LFormat)
     -> comDomains::variant PVariant.

predicates
    iADsSecurityUtility_setSecurityDescriptor : (
        comDomains::variant VarPath,
        integer LPathFormat,
        comDomains::variant VarData,
        integer LDataFormat).

predicates
    iADsSecurityUtility_convertSecurityDescriptor : (comDomains::variant VarSD, integer LDataFormat, integer LOutFormat)
     -> comDomains::variant PResult.

predicates
    iADsSecurityUtility_securityMask_get : () -> integer Retval.

predicates
    iADsSecurityUtility_securityMask_put : (integer Retval).

end interface iADsSecurityUtility_impl
