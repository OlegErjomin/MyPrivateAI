/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsProperty_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xC8F93DD3, 0x4AE0, 0x11CF, 0x9E, 0x73, 0x00, 0xAA, 0x00, 0x4A, 0x56, 0x91).
    % {C8F93DD3-4AE0-11CF-9E73-00AA004A5691}

predicates
    oid_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    oid_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    syntax_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    syntax_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    maxRange_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxRange_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    minRange_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    minRange_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    multiValued_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    multiValued_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    qualifiers : (iADsCollection_native PpQualifiers [out]) -> core::hResult HResult language stdcall.

end interface iADsProperty_native
