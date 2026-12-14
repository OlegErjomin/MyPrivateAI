% Copyright PDC

namespace wwPlatform

interface userStoreSupport

constants
    encryptionAlgMD5 = 0. % crypt_native::calg_md5
    encryptionAlgSHA512 = 1. % crypt_native::calg_sha_512
    pbkdf2 = 2. % PBKDF2 with bcrypt_sha256_algorithm
    newestEncryptionAlg = 2.

properties from userStore
    enablePasswordReset,
    enablePasswordRetrieval,
    minRequiredNonAlphanumericCharacters,
    minRequiredPasswordLength,
    maxInvalidPasswordAttempts,
    passwordAttemptWindow,
    passwordFormat,
    requiresUniqueEmail

predicates from userStore
    addUserCreateListener,
    addBeforeUserDeleteListener,
    addUserDeleteListener,
    addUserUpdateListener,
    addUserAnyUpdateListener,
    addUserGroupCreateListener,
    addUserGroupBeforeDeleteListener,
    addUserGroupDeleteListener,
    addUserGroupUpdateListener,
    addUserGroupsUpdateListener

predicates
    decryptPassword : (string Encrypted, integer EncryptionAlg) -> string PW.
    encryptPassword : (string PW, integer EncryptionAlg = newestEncryptionAlg) -> string Encrypted.
    notifyUserCreate : (odbcConnection ODBCConnection, integer UserID, string DisplayName, integer CurrentUser).
    notifyUserDelete : (odbcConnection ODBCConnection, integer UserID, integer CurrentUser).
    notifyBeforeUserDelete : (odbcConnection ODBCConnection, integer UserID, integer CurrentUser).
    notifyUserUpdate : (odbcConnection ODBCConnection, integer UserID, string OldName, string NewName).
    notifyUserAnyUpdate : (odbcConnection ODBCConnection, integer UserID).
    notifyUserGroupsUpdate : (odbcConnection ODBCConnection).
    notifyUserGroupUpdate : (odbcConnection ODBCConnection, integer UserGroup).
    notifyUserGroupBeforeDelete : (odbcConnection ODBCConnection, integer UserGroup).
    notifyUserGroupDelete : (odbcConnection ODBCConnection, integer UserGroup).
    notifyUserGroupCreate : (odbcConnection ODBCConnection, integer UserGroup).
    getNewestEncryptionAlg : () -> integer EncryptionAlgorithm.

end interface userStoreSupport
