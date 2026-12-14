/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsAccessControlList_native supports iDispatch

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xB7EE91CC, 0x9BDD, 0x11D0, 0x85, 0x2C, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0x03).
    % {B7EE91CC-9BDD-11D0-852C-00C04FD8D503}

predicates
    aclRevision_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aclRevision_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    aceCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    aceCount_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    addAce : (iDispatch PAccessControlEntry) -> core::hResult HResult language stdcall.

predicates
    removeAce : (iDispatch PAccessControlEntry) -> core::hResult HResult language stdcall.

predicates
    copyAccessList : (iDispatch PpAccessControlList [out]) -> core::hResult HResult language stdcall.

predicates
    predicatenewEnum_get : (iUnknown Retval [out]) -> core::hResult HResult language stdcall.

end interface iADsAccessControlList_native
