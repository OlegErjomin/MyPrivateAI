% Copyright PDC
%
% @detail
%     UserStore manage a table of userlogins in the SQL database
% @end

namespace wwPlatform

implement userStore

facts
    enablePasswordReset : boolean := false.
    enablePasswordRetrieval : boolean := false.
    maxInvalidPasswordAttempts : integer := 3.
    minRequiredNonAlphanumericCharacters : integer := 0.
    minRequiredPasswordLength : integer := 6.
    passwordAttemptWindow : integer := 10.
    passwordFormat : userStorePasswordFormat := encrypted.
    requiresUniqueEmail : boolean := true.
    %customUserTokenValidator : boolean := false.

clauses
    addUserGroupsUpdateListener(_UserGroupsUpdatedListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserGroupUpdateListener(_UserGroupListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserGroupDeleteListener(_UserGroupListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserGroupBeforeDeleteListener(_UserGroupListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserGroupCreateListener(_UserGroupListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserAnyUpdateListener(_UserAnyUpdateListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserUpdateListener(_UserUpdateListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addBeforeUserDeleteListener(_UserdeleteListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserDeleteListener(_UserdeleteListener) :-
        exception::raise_unsupportedPredicate().

clauses
    addUserCreateListener(_UserCreateListener) :-
        exception::raise_unsupportedPredicate().

clauses
    getAllGroupsWithNames(_Connection) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getAllGroups(_Connection) = _ID :-
        exception::raise_unsupportedPredicate().

clauses
    lookupGroupNames(_Connection, _GroupList) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    setGroupsForUser(_ODBCConnection, _UserID, _Groups, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupMemberMap(_OdbcConnection) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupsWhereMemberBelongs(_Connection, _Member) = _GroupList :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupsWhereMemberBelongsDirectly(_Connection, _Member) = _GroupList :-
        exception::raise_unsupportedPredicate().

clauses
    setGroupMembers(_Connection, _GroupID, _MemberList, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupMembers(_Connection, _GroupID) = _MemberList :-
        exception::raise_unsupportedPredicate().

clauses
    getAllGroupsForEditing(_Connection) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupId(_Connection, _GroupName) = _GroupID :-
        exception::raise_unsupportedPredicate().

clauses
    getGroupName(_Connection, _GroupID) = _GroupName :-
        exception::raise_unsupportedPredicate().

clauses
    deleteGroup(_Connection, _GroupID, _CheckUssagebeforeDelete) :-
        exception::raise_unsupportedPredicate().

clauses
    updateGroup(_Connection, _GroupID, _NewGroupName, _NewOwner, _NewDescription, _) :-
        exception::raise_unsupportedPredicate().

clauses
    createGroup(_Connection, _GroupName, _Owner, _Description, _) = _GroupID :-
        exception::raise_unsupportedPredicate().

clauses
    getAllUsers(_Connection, _IncludeInactive) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getAllUsers(_Connection) = _ID :-
        exception::raise_unsupportedPredicate().

clauses
    getAllUsersWithNames(_Connection) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    lookupUserNames(_Connection, _UserList) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    unlockUser(_Connection, _UserID, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    recoverPasswordFromEmail(_Connection, _Email, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    recoverPasswordFromId(_Connection, _UserId, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    generateNewPassword(_Connection, _UserID, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    setPasswordNewUser(_ODBCConnection, _Email, _Token, _NewPassword) :-
        exception::raise_unsupportedPredicate().

clauses
    resetPassword(_ODBCConnection, _Email, _Token, _NewPassword) :-
        exception::raise_unsupportedPredicate().

clauses
    changePassword(_Connection, _UserID, _OldPassword, _NewPassword, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    findUsersByLogin(_Connection, _LoginToMatch) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    findUsersByEmail(_Connection, _EmailToMatch) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    tryGetUserByEmail(_Connection, _Email, _OnlyActive) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    tryGetUserByEmailOrLogin(_Connection, _Email, _OnlyActive) = _ :-
        exception::raise_unsupportedPredicate().

%clauses
%    tryValidateUserToken(_Request, _TokenB64) = _ :-
%        exception::raise_unsupportedPredicate().
clauses
    getUserById(_Connection, _UserID) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    tryGetUserByName(_Connection, _UserDisplayName) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getUserName(_Connection, _UserID) = _UserDisplayName :-
        exception::raise_unsupportedPredicate().

clauses
    deleteUser(_Connection, _UserID, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    tryLogoutUser(_Request, _Token) = _ClientAction :-
        exception::raise_unsupportedPredicate().

clauses
    tryValidateUser(_Request, _Connection, _Login, _PassWord) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    updateUser(_Connection, _CurrentUser, _UserID, _DisplayName, _Login, _Email, _Password, _UpdatePassword, _IsActive, _IsLockedOut, _SkipCheck) :-
        exception::raise_unsupportedPredicate().

clauses
    updateUserLogin(_Connection, _UserID, _Login, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    updateUserEmail(_Connection, _UserID, _Email, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    updateUserName(_Connection, _UserID, _Name, _CurrentUser) :-
        exception::raise_unsupportedPredicate().

clauses
    updateUserActive(_Connection, _UserID, _Active, _CurrentUser, _) :-
        exception::raise_unsupportedPredicate().

clauses
    createUser(_Connection, _CurrentUser, _DisplayName, _Login, _Email, _Password, _SendEMail, _CheckPassword, _CheckDisplayName, _AddToEveryoneGroup) =
            _UserID :-
        exception::raise_unsupportedPredicate().

clauses
    testSendEmail(_Connection, _UserID, _, _, _, _, _, _) :-
        exception::raise_unsupportedPredicate().

clauses
    sendEmailToUser(_OdbcConnection, _User, _NewUser, _CurrentUser, _Fingerprint, _LoginDevice) :-
        exception::raise_unsupportedPredicate().

clauses
    getPassWord(_, _, _, _) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    getEncryptionAlgorithmForUser(_, _) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    setServiceURL(_) :-
        exception::raise_unsupportedPredicate().

clauses
    getServiceURL() = _ :-
        exception::raise_unsupportedPredicate().

clauses
    tryGetUserByLogin(_, _) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    isNewDevice(_, _, _, _, _) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    approveDevice(_, _, _) :-
        exception::raise_unsupportedPredicate().

clauses
    tryGetOpenIDConfig() = _ :-
        exception::raise_unsupportedPredicate().

clauses
    clearCache(_) :-
        exception::raise_unsupportedPredicate().

clauses
    import(_, _, _, _) = _ :-
        exception::raise_unsupportedPredicate().

clauses
    export(_, _) = _ :-
        exception::raise_unsupportedPredicate().

end implement userStore
