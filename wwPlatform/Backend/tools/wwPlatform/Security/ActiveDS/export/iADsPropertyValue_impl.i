/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsPropertyValue_impl
    open activeds_types

predicates
    iADsPropertyValue_clear : ().

predicates
    iADsPropertyValue_aDsType_get : () -> integer Retval.

predicates
    iADsPropertyValue_aDsType_put : (integer Retval).

predicates
    iADsPropertyValue_dNString_get : () -> string Retval.

predicates
    iADsPropertyValue_dNString_put : (string Retval).

predicates
    iADsPropertyValue_caseExactString_get : () -> string Retval.

predicates
    iADsPropertyValue_caseExactString_put : (string Retval).

predicates
    iADsPropertyValue_caseIgnoreString_get : () -> string Retval.

predicates
    iADsPropertyValue_caseIgnoreString_put : (string Retval).

predicates
    iADsPropertyValue_printableString_get : () -> string Retval.

predicates
    iADsPropertyValue_printableString_put : (string Retval).

predicates
    iADsPropertyValue_numericString_get : () -> string Retval.

predicates
    iADsPropertyValue_numericString_put : (string Retval).

predicates
    iADsPropertyValue_boolean_get : () -> integer Retval.

predicates
    iADsPropertyValue_boolean_put : (integer Retval).

predicates
    iADsPropertyValue_integer_get : () -> integer Retval.

predicates
    iADsPropertyValue_integer_put : (integer Retval).

predicates
    iADsPropertyValue_octetString_get : () -> comDomains::variant Retval.

predicates
    iADsPropertyValue_octetString_put : (comDomains::variant Retval).

predicates
    iADsPropertyValue_securityDescriptor_get : () -> iDispatch Retval.

predicates
    iADsPropertyValue_securityDescriptor_put : (iDispatch Retval).

predicates
    iADsPropertyValue_largeInteger_get : () -> iDispatch Retval.

predicates
    iADsPropertyValue_largeInteger_put : (iDispatch Retval).

predicates
    iADsPropertyValue_uTCTime_get : () -> comDomains::oleDate Retval.

predicates
    iADsPropertyValue_uTCTime_put : (comDomains::oleDate Retval).

end interface iADsPropertyValue_impl
