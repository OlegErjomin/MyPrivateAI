/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsClass_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xC8F93DD0, 0x4AE0, 0x11CF, 0x9E, 0x73, 0x00, 0xAA, 0x00, 0x4A, 0x56, 0x91).
    % {C8F93DD0-4AE0-11CF-9E73-00AA004A5691}

predicates
    primaryInterface_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    clsid_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    clsid_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    oid_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    oid_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    abstract_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    abstract_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    auxiliary_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    auxiliary_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    mandatoryProperties_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    mandatoryProperties_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    optionalProperties_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    optionalProperties_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    namingProperties_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    namingProperties_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    derivedFrom_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    derivedFrom_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    auxDerivedFrom_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    auxDerivedFrom_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    possibleSuperiors_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    possibleSuperiors_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    containment_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    containment_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    container_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    container_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    helpFileName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    helpFileName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    helpFileContext_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    helpFileContext_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    qualifiers : (iADsCollection_native PpQualifiers [out]) -> core::hResult HResult language stdcall.

end interface iADsClass_native
