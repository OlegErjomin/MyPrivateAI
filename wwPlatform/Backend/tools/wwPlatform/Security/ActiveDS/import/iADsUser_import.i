/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsUser_import supports iADs_import

properties
    badLoginAddress : string (o).

properties
    badLoginCount : integer (o).

properties
    lastLogin : comDomains::oleDate (o).

properties
    lastLogoff : comDomains::oleDate (o).

properties
    lastFailedLogin : comDomains::oleDate (o).

properties
    passwordLastChanged : comDomains::oleDate (o).

properties
    description : string.

properties
    division : string.

properties
    department : string.

properties
    employeeID : string.

properties
    fullName : string.

properties
    firstName : string.

properties
    lastName : string.

properties
    otherName : string.

properties
    namePrefix : string.

properties
    nameSuffix : string.

properties
    title : string.

properties
    manager : string.

properties
    telephoneHome : comDomains::variant.

properties
    telephoneMobile : comDomains::variant.

properties
    telephoneNumber : comDomains::variant.

properties
    telephonePager : comDomains::variant.

properties
    faxNumber : comDomains::variant.

properties
    officeLocations : comDomains::variant.

properties
    postalAddresses : comDomains::variant.

properties
    postalCodes : comDomains::variant.

properties
    seeAlso : comDomains::variant.

properties
    accountDisabled : boolean.

properties
    accountExpirationDate : comDomains::oleDate.

properties
    graceLoginsAllowed : integer.

properties
    graceLoginsRemaining : integer.

properties
    isAccountLocked : boolean.

properties
    loginHours : comDomains::variant.

properties
    loginWorkstations : comDomains::variant.

properties
    maxLogins : integer.

properties
    maxStorage : integer.

properties
    passwordExpirationDate : comDomains::oleDate.

properties
    passwordMinimumLength : integer.

properties
    passwordRequired : boolean.

properties
    requireUniquePassword : boolean.

properties
    emailAddress : string.

properties
    homeDirectory : string.

properties
    languages : comDomains::variant.

properties
    profile : string.

properties
    loginScript : string.

properties
    picture : comDomains::variant.

properties
    homePage : string.

predicates
    groups : () -> iADsMembers_import PpGroups.

predicates
    setPassword : (string NewPassword).

predicates
    changePassword : (string BstrOldPassword, string BstrNewPassword).

predicates
    iADsUser_native : () -> iADsUser_native Native.

end interface iADsUser_import
