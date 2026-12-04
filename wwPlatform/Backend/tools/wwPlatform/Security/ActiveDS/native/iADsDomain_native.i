/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsDomain_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x00E4C220, 0xFD16, 0x11CE, 0xAB, 0xC4, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {00E4C220-FD16-11CE-ABC4-02608C9E7553}

predicates
    isWorkgroup_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    minPasswordLength_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    minPasswordLength_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    minPasswordAge_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    minPasswordAge_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    maxPasswordAge_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxPasswordAge_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    maxBadPasswordsAllowed_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxBadPasswordsAllowed_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    passwordHistoryLength_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordHistoryLength_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    passwordAttributes_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordAttributes_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    autoUnlockInterval_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    autoUnlockInterval_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    lockoutObservationInterval_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lockoutObservationInterval_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsDomain_native
