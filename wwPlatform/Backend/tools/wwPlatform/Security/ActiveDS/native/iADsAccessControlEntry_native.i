/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAccessControlEntry_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB4F3A14C, 0x9BDD, 0x11D0, 0x85, 0x2C, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {B4F3A14C-9BDD-11D0-852C-00C04FD8D503}

predicates
    accessMask_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    accessMask_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    aceType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aceType_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    aceFlags_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aceFlags_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    flags_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    flags_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    objectType_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    objectType_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    inheritedObjectType_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    inheritedObjectType_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    trustee_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    trustee_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

end interface iADsAccessControlEntry_native
