/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPropertyValue_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x79FA9AD0, 0xA97C, 0x11D0, 0x85, 0x34, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {79FA9AD0-A97C-11D0-8534-00C04FD8D503}

predicates
    clear : () -> core::hResult HResult language stdcall.

predicates
    aDsType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aDsType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    dNString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    dNString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    caseExactString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    caseExactString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    caseIgnoreString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    caseIgnoreString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    printableString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    printableString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    numericString_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    numericString_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    boolean_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    boolean_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    integer_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    integer_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    octetString_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    octetString_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    securityDescriptor_get : (iDispatch Retval [out]) -> core::hResult HResult language stdcall.

predicates
    securityDescriptor_put : (iDispatch Retval) -> core::hResult HResult language stdcall.

predicates
    largeInteger_get : (iDispatch Retval [out]) -> core::hResult HResult language stdcall.

predicates
    largeInteger_put : (iDispatch Retval) -> core::hResult HResult language stdcall.

predicates
    uTCTime_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    uTCTime_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

end interface iADsPropertyValue_native
