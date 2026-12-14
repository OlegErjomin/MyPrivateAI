/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSecurityDescriptor_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB8C787CA, 0x9BDD, 0x11D0, 0x85, 0x2C, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {B8C787CA-9BDD-11D0-852C-00C04FD8D503}

predicates
    revision_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    revision_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    control_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    control_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    owner_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    owner_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    ownerDefaulted_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    ownerDefaulted_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    group_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    group_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    groupDefaulted_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    groupDefaulted_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    discretionaryAcl_get : (iDispatch Retval [out]) -> core::hResult HResult language stdcall.

predicates
    discretionaryAcl_put : (iDispatch Retval) -> core::hResult HResult language stdcall.

predicates
    daclDefaulted_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    daclDefaulted_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    systemAcl_get : (iDispatch Retval [out]) -> core::hResult HResult language stdcall.

predicates
    systemAcl_put : (iDispatch Retval) -> core::hResult HResult language stdcall.

predicates
    saclDefaulted_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    saclDefaulted_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    copySecurityDescriptor : (iDispatch PpSecurityDescriptor [out]) -> core::hResult HResult language stdcall.

end interface iADsSecurityDescriptor_native
