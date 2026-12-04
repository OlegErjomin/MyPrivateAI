/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsOU_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xA2F733B8, 0xEFFE, 0x11CF, 0x8A, 0xBC, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {A2F733B8-EFFE-11CF-8ABC-00C04FD8D503}

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    localityName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    localityName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    postalAddress_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    postalAddress_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    telephoneNumber_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    telephoneNumber_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    faxNumber_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    faxNumber_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    seeAlso_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    seeAlso_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    businessCategory_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    businessCategory_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsOU_native
