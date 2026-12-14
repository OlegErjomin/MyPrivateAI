/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsUser_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x3E37E320, 0x17E2, 0x11CF, 0xAB, 0xC4, 0x02, 0x60, 0x8C, 0x9E, 0x75, 0x53).
    % {3E37E320-17E2-11CF-ABC4-02608C9E7553}

predicates
    badLoginAddress_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    badLoginCount_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lastLogin_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lastLogoff_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lastFailedLogin_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordLastChanged_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    description_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    division_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    division_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    department_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    department_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    employeeID_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    employeeID_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    fullName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    fullName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    firstName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    firstName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    lastName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    lastName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    otherName_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    otherName_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    namePrefix_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    namePrefix_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    nameSuffix_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    nameSuffix_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    title_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    title_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    manager_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    manager_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    telephoneHome_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    telephoneHome_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    telephoneMobile_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    telephoneMobile_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    telephoneNumber_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    telephoneNumber_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    telephonePager_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    telephonePager_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    faxNumber_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    faxNumber_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    officeLocations_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    officeLocations_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    postalAddresses_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    postalAddresses_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    postalCodes_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    postalCodes_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    seeAlso_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    seeAlso_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    accountDisabled_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    accountDisabled_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    accountExpirationDate_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    accountExpirationDate_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    graceLoginsAllowed_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    graceLoginsAllowed_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    graceLoginsRemaining_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    graceLoginsRemaining_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    isAccountLocked_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    isAccountLocked_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    loginHours_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    loginHours_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    loginWorkstations_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    loginWorkstations_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    maxLogins_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxLogins_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    maxStorage_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    maxStorage_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    passwordExpirationDate_get : (comDomains::oleDate Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordExpirationDate_put : (comDomains::oleDate Retval) -> core::hResult HResult language stdcall.

predicates
    passwordMinimumLength_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordMinimumLength_put : (integer Retval) -> core::hResult HResult language stdcall.

predicates
    passwordRequired_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    passwordRequired_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    requireUniquePassword_get : (comDomains::comBoolean Retval [out]) -> core::hResult HResult language stdcall.

predicates
    requireUniquePassword_put : (comDomains::comBoolean Retval) -> core::hResult HResult language stdcall.

predicates
    emailAddress_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    emailAddress_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    homeDirectory_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    homeDirectory_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    languages_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    languages_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    profile_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    profile_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    loginScript_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    loginScript_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    picture_get : (comDomains::comVariant Retval) -> core::hResult HResult language stdcall.

predicates
    picture_put : (comDomains::comVariant Retval [byVal]) -> core::hResult HResult language stdcall.

predicates
    homePage_get : (comDomains::bstr Retval [out]) -> core::hResult HResult language stdcall.

predicates
    homePage_put : (comDomains::bstr Retval) -> core::hResult HResult language stdcall.

predicates
    groups : (iADsMembers_native PpGroups [out]) -> core::hResult HResult language stdcall.

predicates
    setPassword : (comDomains::bstr NewPassword) -> core::hResult HResult language stdcall.

predicates
    changePassword : (comDomains::bstr BstrOldPassword, comDomains::bstr BstrNewPassword) -> core::hResult HResult language stdcall.

end interface iADsUser_native
