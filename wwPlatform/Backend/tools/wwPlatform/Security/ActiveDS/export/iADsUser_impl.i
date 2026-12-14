/********************************************************************************

                    Copyright © Prolog Development Center

********************************************************************************/

interface iADsUser_impl
    supports iADs_impl
    open activeds_types

predicates
    iADsUser_badLoginAddress_get : () -> string Retval.

predicates
    iADsUser_badLoginCount_get : () -> integer Retval.

predicates
    iADsUser_lastLogin_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_lastLogoff_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_lastFailedLogin_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_passwordLastChanged_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_description_get : () -> string Retval.

predicates
    iADsUser_description_put : (string Retval).

predicates
    iADsUser_division_get : () -> string Retval.

predicates
    iADsUser_division_put : (string Retval).

predicates
    iADsUser_department_get : () -> string Retval.

predicates
    iADsUser_department_put : (string Retval).

predicates
    iADsUser_employeeID_get : () -> string Retval.

predicates
    iADsUser_employeeID_put : (string Retval).

predicates
    iADsUser_fullName_get : () -> string Retval.

predicates
    iADsUser_fullName_put : (string Retval).

predicates
    iADsUser_firstName_get : () -> string Retval.

predicates
    iADsUser_firstName_put : (string Retval).

predicates
    iADsUser_lastName_get : () -> string Retval.

predicates
    iADsUser_lastName_put : (string Retval).

predicates
    iADsUser_otherName_get : () -> string Retval.

predicates
    iADsUser_otherName_put : (string Retval).

predicates
    iADsUser_namePrefix_get : () -> string Retval.

predicates
    iADsUser_namePrefix_put : (string Retval).

predicates
    iADsUser_nameSuffix_get : () -> string Retval.

predicates
    iADsUser_nameSuffix_put : (string Retval).

predicates
    iADsUser_title_get : () -> string Retval.

predicates
    iADsUser_title_put : (string Retval).

predicates
    iADsUser_manager_get : () -> string Retval.

predicates
    iADsUser_manager_put : (string Retval).

predicates
    iADsUser_telephoneHome_get : () -> comDomains::variant Retval.

predicates
    iADsUser_telephoneHome_put : (comDomains::variant Retval).

predicates
    iADsUser_telephoneMobile_get : () -> comDomains::variant Retval.

predicates
    iADsUser_telephoneMobile_put : (comDomains::variant Retval).

predicates
    iADsUser_telephoneNumber_get : () -> comDomains::variant Retval.

predicates
    iADsUser_telephoneNumber_put : (comDomains::variant Retval).

predicates
    iADsUser_telephonePager_get : () -> comDomains::variant Retval.

predicates
    iADsUser_telephonePager_put : (comDomains::variant Retval).

predicates
    iADsUser_faxNumber_get : () -> comDomains::variant Retval.

predicates
    iADsUser_faxNumber_put : (comDomains::variant Retval).

predicates
    iADsUser_officeLocations_get : () -> comDomains::variant Retval.

predicates
    iADsUser_officeLocations_put : (comDomains::variant Retval).

predicates
    iADsUser_postalAddresses_get : () -> comDomains::variant Retval.

predicates
    iADsUser_postalAddresses_put : (comDomains::variant Retval).

predicates
    iADsUser_postalCodes_get : () -> comDomains::variant Retval.

predicates
    iADsUser_postalCodes_put : (comDomains::variant Retval).

predicates
    iADsUser_seeAlso_get : () -> comDomains::variant Retval.

predicates
    iADsUser_seeAlso_put : (comDomains::variant Retval).

predicates
    iADsUser_accountDisabled_get : () -> boolean Retval.

predicates
    iADsUser_accountDisabled_put : (boolean Retval).

predicates
    iADsUser_accountExpirationDate_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_accountExpirationDate_put : (comDomains::oleDate Retval).

predicates
    iADsUser_graceLoginsAllowed_get : () -> integer Retval.

predicates
    iADsUser_graceLoginsAllowed_put : (integer Retval).

predicates
    iADsUser_graceLoginsRemaining_get : () -> integer Retval.

predicates
    iADsUser_graceLoginsRemaining_put : (integer Retval).

predicates
    iADsUser_isAccountLocked_get : () -> boolean Retval.

predicates
    iADsUser_isAccountLocked_put : (boolean Retval).

predicates
    iADsUser_loginHours_get : () -> comDomains::variant Retval.

predicates
    iADsUser_loginHours_put : (comDomains::variant Retval).

predicates
    iADsUser_loginWorkstations_get : () -> comDomains::variant Retval.

predicates
    iADsUser_loginWorkstations_put : (comDomains::variant Retval).

predicates
    iADsUser_maxLogins_get : () -> integer Retval.

predicates
    iADsUser_maxLogins_put : (integer Retval).

predicates
    iADsUser_maxStorage_get : () -> integer Retval.

predicates
    iADsUser_maxStorage_put : (integer Retval).

predicates
    iADsUser_passwordExpirationDate_get : () -> comDomains::oleDate Retval.

predicates
    iADsUser_passwordExpirationDate_put : (comDomains::oleDate Retval).

predicates
    iADsUser_passwordMinimumLength_get : () -> integer Retval.

predicates
    iADsUser_passwordMinimumLength_put : (integer Retval).

predicates
    iADsUser_passwordRequired_get : () -> boolean Retval.

predicates
    iADsUser_passwordRequired_put : (boolean Retval).

predicates
    iADsUser_requireUniquePassword_get : () -> boolean Retval.

predicates
    iADsUser_requireUniquePassword_put : (boolean Retval).

predicates
    iADsUser_emailAddress_get : () -> string Retval.

predicates
    iADsUser_emailAddress_put : (string Retval).

predicates
    iADsUser_homeDirectory_get : () -> string Retval.

predicates
    iADsUser_homeDirectory_put : (string Retval).

predicates
    iADsUser_languages_get : () -> comDomains::variant Retval.

predicates
    iADsUser_languages_put : (comDomains::variant Retval).

predicates
    iADsUser_profile_get : () -> string Retval.

predicates
    iADsUser_profile_put : (string Retval).

predicates
    iADsUser_loginScript_get : () -> string Retval.

predicates
    iADsUser_loginScript_put : (string Retval).

predicates
    iADsUser_picture_get : () -> comDomains::variant Retval.

predicates
    iADsUser_picture_put : (comDomains::variant Retval).

predicates
    iADsUser_homePage_get : () -> string Retval.

predicates
    iADsUser_homePage_put : (string Retval).

predicates
    iADsUser_groups : () -> iADsMembers_native PpGroups.

predicates
    iADsUser_setPassword : (string NewPassword).

predicates
    iADsUser_changePassword : (string BstrOldPassword, string BstrNewPassword).

end interface iADsUser_impl
