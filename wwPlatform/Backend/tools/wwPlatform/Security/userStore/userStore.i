% Copyright PDC
%
% @short
% Represents the User account store.
%
% @detail
% This interface represent the abstract user store, such as SQL  database or Active Directory, and at the first look, is similar to ASP.NET membership.
% @end

namespace wwPlatform

interface userStore
    open core, json

constants
    user_administrator : integer = 1.
    firstuserdefuser = 2.
    group_everyone : integer = 1.
    group_administrators : integer = 2.
    firstuserdefgroup = 3.
    systemUser : integer = 0.
    systemUserName : string = "systemUser".

domains
    userStorePasswordFormat = clear; encrypted; hashed.

domains
    clientAction =
        noAction;
        redirect(string URL).

properties
    enablePasswordReset : boolean.
    % Can users Reset their Passwords through an email sendt to them?
    enablePasswordRetrieval : boolean.
    % Can Users have their PW emailed to them?
    minRequiredNonAlphanumericCharacters : integer.
    % The minimum number of special characters that must be present in a valid password.
    minRequiredPasswordLength : integer.
    %The minimum length required for a password.
    maxInvalidPasswordAttempts : integer.
    %The number of invalid password or passwordanswer attempts allowed before the membership user is locked out.
    passwordAttemptWindow : integer.
    % The number of minutes in which a maximum number of invalid password or passwordanswer attempts are allowed before the user is locked out
    passwordFormat : userStorePasswordFormat.
    % The format for storing passwords in the user store.
    requiresUniqueEmail : boolean.
    %  Indicates whether the membership provider is conﬁgured to require a unique e-mail address for each user name.
    %customUserTokenValidator : boolean.
    % Indicates that user store provides custom user token validator. For example using Staffplan service refresh JWT method.

domains
    usermode = newuser; olduser; approvenewdevice; notifynewdevice.

predicates
    sendEmailToUser : (odbcconnection, user User, usermode NewUser, integer CurrentUser, string Fingerprint = "", string LoginDevice = "").

predicates
    createUser : (odbcConnection Connection, integer CurrentUser, string DisplayName, string Login, string Email, string Password, boolean SendEMail,
        boolean CheckPassword, boolean CheckDisplayName = true, boolean InsertToEveryoneGroup = true) -> integer UserID.
    updateUser : (odbcConnection Connection, integer CurrentUser, integer UserID, string DisplayName, string Login, string Email, string Password,
        boolean UpdatePassword, boolean IsActive, boolean IsLockedOut, boolean SkipCheck = false).
    updateUserEmail : (odbcConnection Connection, integer UserID, string Email, integer CurrentUser).
    updateUserLogin : (odbcConnection Connection, integer UserID, string Login, integer CurrentUser).
    updateUserName : (odbcConnection Connection, integer UserID, string Name, integer CurrentUser).
    updateUserActive : (odbcConnection Connection, integer UserID, integer Active, integer CurrentUser, integer GroupNumber).
    tryValidateUser : (httpRequest Request, odbcConnection Connection, string Login, string PassWord) -> tuple{integer UserID, string DisplayName}
        determ.
    tryLogoutUser : (httpRequest Request, string Token) -> clientAction determ.
    deleteUser : (odbcConnection Connection, integer UserID, integer CurrentUser).
    getUserName : (odbcConnection Connection, integer UserID) -> string UserDisplayName.
    tryGetUserByName : (odbcConnection Connection, string UserLoginName) -> user determ.
    getUserById : (odbcConnection Connection, integer UserID) -> user.
    tryGetUserByEmail : (odbcConnection Connection, string Email, boolean OnlyActive = true) -> user determ.
    tryGetUserByEmailOrLogin : (odbcConnection Connection, string Email, boolean OnlyActive = true) -> user determ.
    findUsersByEmail : (odbcConnection Connection, string EmailToMatch) -> user*.
    findUsersByLogin : (odbcConnection Connection, string LoginToMatch) -> user*.
    changePassword : (odbcConnection Connection, integer UserID, string OldPassword, string NewPassword, integer CurrentUser).
    resetPassword : (odbcConnection ODBCConnection, string Email, string Token, string NewPassword).
    setPasswordNewUser : (odbcConnection ODBCConnection, string Email, string Token, string NewPassword).
    generateNewPassword : (odbcConnection Connection, integer UserID, integer CurrentUser).
    recoverPasswordFromId : (odbcConnection Connection, integer UserId, integer CurrentUser).
    recoverPasswordFromEmail : (odbcConnection Connection, string Email, integer CurrentUser).
    unlockUser : (odbcConnection Connection, integer UserID, integer CurrentUser).
    lookupUserNames : (odbcConnection Connection, integer* UserList) -> tuple{integer ID, string Name}*.
    getAllUsersWithNames : (odbcConnection Connection) -> tuple{integer ID, string Name}*.
    getAllUsers : (odbcConnection Connection) -> integer* ID.
    getAllUsers : (odbcConnection Connection, boolean IncludeInactive) -> user*.
    createGroup : (odbcConnection Connection, string GroupName, integer Owner, string Description, integer CurrentUser) -> integer GroupID.
    updateGroup : (odbcConnection Connection, integer GroupID, string NewGroupName, integer NewOwner, string NewDescription, integer CurrentUser).
    deleteGroup : (odbcConnection Connection, integer GroupID, boolean CheckUssagebeforeDelete).
    getGroupName : (odbcConnection Connection, integer GroupID) -> string GroupName.
    getGroupId : (odbcConnection Connection, string GroupName) -> integer GroupID.
    getAllGroupsForEditing : (odbcConnection Connection) -> tuple{integer GroupID, string GroupName, integer Owner, string Description}*.
    getGroupMembers : (odbcConnection Connection, integer GroupID) -> integer* MemberList.
    setGroupMembers : (odbcConnection Connection, integer GroupID, integer* MemberList, integer CurrentUser).
    getGroupsWhereMemberBelongsDirectly : (odbcConnection Connection, integer Member) -> integer* GroupList.
    getGroupsWhereMemberBelongs : (odbcConnection Connection, integer Member) -> integer* GroupList.
    getGroupMemberMap : (odbcConnection) -> mapM{integer Group, integer* Members}.
    setGroupsForUser : (odbcConnection ODBCConnection, integer UserID, integer* Groups, integer CurrentUser).
    lookupGroupNames : (odbcConnection Connection, integer* GroupList) -> tuple{integer ID, string Name}*.
    getAllGroups : (odbcConnection Connection) -> integer* ID.
    getAllGroupsWithNames : (odbcConnection Connection) -> tuple{integer ID, string Name}*.
    testSendEmail : (odbcConnection Connection, integer UserID, string MailServer, string ReplyEmail, boolean Authenticate, string UserName,
        string Password, integer SMTPPort).
    getPassWord : (odbcconnection, integer UserID, integer EncryptionAlg, boolean Decrypt = true) -> string PassWord.
    getEncryptionAlgorithmForUser : (odbcConnection, integer UserID) -> integer EncryptionAlgoritm.
    setServiceURL : (string ServiceURL).
    getServiceURL : () -> string ServiceURL.
    tryGetUserByLogin : (odbcConnection Connection, string Login) -> integer UserID determ.
    isNewDevice : (odbcConnection, string Fingerprint, integer UserID, string DevName, boolean InternalBrowser) -> boolean NewDevice.
    approveDevice : (odbcConnection, string Fingerprint, string Token).
    %tryValidateUserToken : (httpRequest, string Token) -> tuple{integer UserID, unsigned ExpiresIn} determ.
    %tryRefreshUserToken : (httpRequest, string Token) -> string NewToken determ.
    tryGetOpenIDConfig : () -> json::jsonValue OpenIDConfg determ.
    clearCache : (odbcConnection).
    import : (odbcConnection, json::jsonValue* ObjectsToImport, boolean Override, integer UserID) -> setM{tuple{boolean Error, string Msg}} MsgList.
    export : (odbcConnection, jsonObject ObjectToExport) -> json::jsonValue*.

domains
    userCreateListener = predicate{odbcConnection, integer UserID, string DisplayName, integer CurrentUser}.
    userdeleteListener = predicate{odbcConnection, integer UserID, integer CurrentUser}.
    userUpdateListener = predicate{odbcConnection, integer UserID, string OldName, string NewName}.
    userAnyUpdateListener = predicate{odbcConnection, integer UserID}.
    userGroupListener = predicate{odbcConnection, integer Group}.
    userGroupsUpdatedListener = predicate{odbcConnection}.

predicates
    addUserCreateListener : (userCreateListener).
    addUserDeleteListener : (userDeleteListener).
    addBeforeUserDeleteListener : (userDeleteListener).
    addUserUpdateListener : (userUpdateListener).
    addUserAnyUpdateListener : (userAnyUpdateListener).
    addUserGroupCreateListener : (userGroupListener).
    addUserGroupBeforeDeleteListener : (userGroupListener).
    addUserGroupDeleteListener : (userGroupListener).
    addUserGroupUpdateListener : (userGroupListener).
    addUserGroupsUpdateListener : (userGroupsUpdatedListener).

end interface userStore
