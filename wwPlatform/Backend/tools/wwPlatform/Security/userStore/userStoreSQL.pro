% Copyright PDC
%
% @detail
%     UserStoreSQL manage a table of userlogins in the SQL database
% @end

namespace wwPlatform

implement userStoreSQL inherits userStoreSupport
    open core, appsettings, pfc\log, dbManagement

%facts
%    customUserTokenValidator : boolean := false.
%=====================================================================================================
% user operations handling
%=====================================================================================================
class facts
    userCache : mapM{integer UserID, user User} := mapM_redBlack_cas::new().
    userBelongsToGroupsDirectlyCache : mapM{integer User, integer* Groups} := mapM_redBlack_cas::new().
    userBelongsToGroupsCache : mapM{integer User, integer* Groups} := mapM_redBlack_cas::new().

class predicates
    onUserChange : (odbcConnection, integer UserID).
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
    onUserUpdate : (odbcConnection, integer UserID, string OldName, string NewName).
    % REVISIT: AG: onUserGroupChange : (odbcConnection, integer Group).
    onUserGroupsChange : (odbcConnection).
    clearGroupMembershipCaches : ().

% Both membership caches are keyed by *user*, but membership is changed through predicates keyed by
% *group* (setGroupMembers, deleteGroup) and by the recursive nesting of one group inside another. A
% group change therefore invalidates the cached list of every user who is transitively a member, which
% cannot be worked out from the group id alone without re-reading what was just deleted. Membership
% changes are rare administrative operations, so both caches are flushed wholesale - precise eviction
% here would be wrong for nested groups, and wrong in the direction of not revoking a privilege.
clauses
    clearGroupMembershipCaches() :-
        userBelongsToGroupsDirectlyCache:clear(),
        userBelongsToGroupsCache:clear().

/* REVISIT: AG:
clauses
    onUserGroupChange(_, _) :-
        clearGroupMembershipCaches().
*/
clauses
    onUserGroupsChange(_) :-
        clearGroupMembershipCaches().

clauses
    % called when another app instance/server updates user table
    clearCache(_) :-
        userCache:clear(),
        clearGroupMembershipCaches().

clauses
    onUserChange(_, UserID) :-
        userCache:removeKey(UserID),
        userBelongsToGroupsDirectlyCache:removeKey(UserID),
        userBelongsToGroupsCache:removeKey(UserID).

clauses
    onUserDelete(_, UserID, _) :-
        userCache:removeKey(UserID),
        userBelongsToGroupsDirectlyCache:removeKey(UserID),
        userBelongsToGroupsCache:removeKey(UserID).

clauses
    onUserUpdate(_, UserID, _, _) :-
        userCache:removeKey(UserID),
        userBelongsToGroupsDirectlyCache:removeKey(UserID),
        userBelongsToGroupsCache:removeKey(UserID).

%=====================================================================================================
%    Initialization
%=====================================================================================================
class facts
    welcome_email_template : string := "<p></p>".
    welcome_new_pw_email_template : string := "<p></p>".
    approve_new_device_email_template : string := "<p></p>".
    signature : string := "<p></p>".
    notification_new_device_email_template : string := "<p></p>".
    logininfo_email_template : string := "<p></p>".
    password_reset_email_template : string := "<p></p>".
    replyEmail : string := "".
    testEmail : string := "".
    public_url : string := "".
    % Was erroneous, and is only ever assigned by setServiceURL from the Referer header of a request to
    % /api/ (wwInitialization::authorizerPred). A browser sets it by accident, because the app fires
    % /api/ calls that 401 before anyone logs in and the assignment happens before the token check - so
    % on an API-only client, or behind a proxy that strips Referer, the first login reached this fact
    % unset and died with "Single fact 'service_url' has no value". Reading it now yields "" instead,
    % which degrades the link in a notification email rather than denying the login that triggered it.
    % Set Authentication/VVRealURL to give those links a real base URL; sendEmailToUser warns if unset.
    service_url : string := "".

clauses
    new(ODBCConnection, _ServiceURL) :-
        log::write(log::debug, "Init userStoreSQL"),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        % Peer modules that cache anything derived from group membership (appPermissions, dirPermissions,
        % menu, objXRefMap, dataPermissions) all listen on wwUserGroups. This module cached membership
        % itself and did not, so a membership change on another server never reached these two caches.
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUserGroups, onUserGroupsChange),
        addUserAnyUpdateListener(onUserChange),
        addUserDeleteListener(onUserDelete),
        addUserUpdateListener(onUserUpdate),
        % Membership is mutated through setGroupsForUser, setGroupMembers and deleteGroup. Only the
        % second of those evicted anything, and only for the users its one-directional list::difference
        % happened to name, so removing a user from a group left that group's permissions in force for
        % the life of the process - across re-authentication, since the staleness is server state.
        /*REVISIT: AG: it seems unnucessary (also, blocks transactions)
        addUserGroupUpdateListener(onUserGroupChange),
        addUserGroupDeleteListener(onUserGroupChange),
        addUserGroupsUpdateListener(onUserGroupsChange),
        */
        addUserGroupBeforeDeleteListener(deleteGroupWithMembers),
        mailSupport::init(ODBCConnection),
        appSettings::register(ODBCConnection,
            [
                setting("Authentication/VVRealURL", str([default(""), maxlength(1024), apply({ (_, Val) :- public_url := Val })]),
                    layout("email", "EMail",
                        help(twolineelem("Public site address used in email links"),
                            "The address users reach this site on from outside. Set it when a reverse proxy sits in front of the server, otherwise links in emails point at the internal host name. For example https://www.pdc.com/onedashboard"))),
                setting("Authentication/ReplyEmail",
                    str([default("SupportMail@domain.suffix"), maxlength(1024), apply({ (_, Val) :- replyEmail := Val })]),
                    layout("email", "EMail",
                        help(inlineelem("Sender and reply-to address", 200, ""),
                            "Address all site email is sent from, and where replies arrive. It must be one the mail server accepts as a sender."))),
                setting("Mail Templates/WelcomeNewPWEmail",
                    edit(
                        [
                            default(welcome_new_pw_email_template),
                            optlist("editHtmlMarkup", ["true"]),
                            apply({ (_, Val) :- welcome_new_pw_email_template := Val })
                        ]),
                    layout("email", "EMail",
                        help(twolineelem("Email: welcome new user"),
                            "Sent when an account is created. It carries the link the user follows to set a password, which expires after the new-user invitation period."))),
                setting("Mail Templates/PasswordResetEmail",
                    edit(
                        [
                            default(password_reset_email_template),
                            optlist("editHtmlMarkup", ["true"]),
                            apply({ (_, Val) :- password_reset_email_template := Val })
                        ]),
                    layout("email", "EMail",
                        help(twolineelem("Email: password reset"),
                            "Sent when a user asks to reset their password. It carries the reset link and the number of minutes it stays valid."))),
                setting("Mail Templates/ApproveNewDevice",
                    edit(
                        [
                            default(approve_new_device_email_template),
                            optlist("editHtmlMarkup", ["true"]),
                            apply({ (_, Val) :- approve_new_device_email_template := Val })
                        ]),
                    layout("email", "EMail",
                        help(twolineelem("Email: approve a new device"),
                            "Sent when a sign-in from an unrecognised browser needs confirming. Used only while new-device approval is on."))),
                setting("Mail Templates/NotifyNewDevice",
                    edit(
                        [
                            default(notification_new_device_email_template),
                            optlist("editHtmlMarkup", ["true"]),
                            apply({ (_, Val) :- notification_new_device_email_template := Val })
                        ]),
                    layout("email", "EMail",
                        help(twolineelem("Email: new device signed in"),
                            "Sent to tell a user their account was used from an unrecognised browser. Used only while new-device notification is on."))),
                setting("Mail Templates/01Signature",
                    edit([default(signature), optlist("editHtmlMarkup", ["true"]), apply({ (_, Val) :- signature := Val })]),
                    layout("email", "EMail",
                        help(twolineelem("Email signature"),
                            "Appended to every message this site sends, so it only has to be written once rather than in each template."))),
                setting("Authentication/UseEmailAsLogin", bool([default(true)]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Users sign in with their email address"),
                            "On: the email address is the user name. Off: a separate login name is used and the email address is only for notifications."))),
                setting("Authentication/NewDeviceNeedsApproval", bool([default(false)]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Require approval for sign-in from a new device"),
                            "The first sign-in from an unrecognised browser must be confirmed from a link sent by email before it is allowed. Browsers marked as internal are exempt."))),
                setting("Authentication/NewDeviceNeedsApprovalOnlyNotify", bool([default(true)]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Email the user when a new device signs in"),
                            "Sends a notification, with no approval needed, the first time an unrecognised browser signs in. Independent of the approval setting above."))),
                /* DELETED:
                setting("Authentication/AdminCanEnterPW", bool([default(true)]),
                    layout("authentication", "Authentication", onelineelem("Administrator can enter password"))),
                */
                setting("Authentication/PWMustHaveMixedLetterCase", bool([default(false)]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Passwords must mix upper and lower case"),
                            "Checked when a password is created or changed. Existing passwords are not re-checked."))),
                setting("Authentication/PWMustHaveNumbersAndLetters", bool([default(false)]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Passwords must contain both letters and digits"),
                            "Checked when a password is created or changed. Existing passwords are not re-checked."))),
                setting("Authentication/PWMinLength", int([default(8), min(1), max(64)]),
                    layout("authentication", "Authentication",
                        help(inlineelem("Minimum password length (characters)", 200, ""),
                            "Shortest password accepted when one is created or changed. It also sets the length of passwords the system generates. 1 to 64; default 8."))),
                setting("Authentication/PWLoginTime", int([default(21), min(1), max(30)]),
                    layout("authentication", "Authentication",
                        help(inlineelem("New-user invitation valid for (days)", 200, "days"),
                            "How long the link in the welcome email that lets a new user set a password keeps working. After that they need a new invitation. 1 to 30 days; default 21."))),
                setting("Authentication/PWResetTime", int([default(5), min(1), max(60)]),
                    layout("authentication", "Authentication",
                        help(inlineelem("Password-reset link valid for (minutes)", 200, "minutes"),
                            "How long the link in the password-reset email keeps working. The same number is written into the email text. 1 to 60 minutes; default 5.")))
            ]).

%=====================================================================================================
%    Create a New User
%=====================================================================================================
constants
    sql_CreateUser : string = @"INSERT INTO wwUsers
            (loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm)
            VALUES (?,?,?,?,?,?,?,?)".
    sql_CreateUserSystemVersioned : string = @"INSERT INTO wwUsers
            (loweredLogin,displayName,loweredEmail,password,isActive,isLockedOut,createDate,algorithm, SysUser)
            VALUES (?,?,?,?,?,?,?,?,?)".

clauses
    createUser(ODBCConnection, CurrentUser, DisplayName, Login, Email, Password, SendEmail, CheckPassword, CheckDisplayName, InsertToEveryoneGroup) =
            UserId :-
        LoweredLogin = string::toLowerCase(Login),
        LoweredEmail = string::toLowerCase(Email),
        IsLockedOut = false,
        IsActive = true,
        checkNameLength(DisplayName),
        checkNameLength(Login),
        if CheckPassword = true then
            checkPasswordRequirements(Password)
        end if,
        if UserID = getDeactivatedUserId(ODBCConnection, DisplayName, LoweredLogin, LoweredEmail, CheckDisplayName) then
            updateUser(ODBCConnection, CurrentUser, UserID, DisplayName, LoweredLogin, LoweredEmail, Password, CheckPassword, IsActive, IsLockedout,
                true),
            if true = SendEmail and User = tryGetUserByName(ODBCConnection, LoweredLogin) then
                sendEmailToUser(ODBCConnection, User, newuser, CurrentUser)
            end if
        else
            if CheckDisplayName = true then
                errorIfDisplayNameExists(ODBCConnection, DisplayName)
            end if,
            errorIfLoweredLoginExists(ODBCConnection, LoweredLogin),
            errorIfLoweredMailExists(ODBCConnection, LoweredEmail),
            if true = SendEmail then
                checkNameLength(Email)
            end if,
            PWToStore = encryptPassword(Password),
            EncryptionAlgorithm = getNewestEncryptionAlg(),
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
                ODBCConnection:execCommand(sql_CreateUserSystemVersioned,
                    [
                        string(LoweredLogin),
                        string(DisplayName),
                        string(LoweredEmail),
                        string(PWToStore),
                        odbc_bool2int(IsActive),
                        odbc_bool2int(IsLockedOut),
                        gmtTimeValue(Now),
                        integer(EncryptionAlgorithm),
                        integer(CurrentUser)
                    ])
            else
                ODBCConnection:execCommand(sql_CreateUser,
                    [
                        string(LoweredLogin),
                        string(DisplayName),
                        string(LoweredEmail),
                        string(PWToStore),
                        odbc_bool2int(IsActive),
                        odbc_bool2int(IsLockedOut),
                        gmtTimeValue(Now),
                        integer(EncryptionAlgorithm)
                    ])
            end if,
            if User = tryGetUserByName(ODBCConnection, LoweredLogin) then
            else
                serviceException::userError("Unknown User: ", DisplayName)
            end if,
            if InsertToEveryoneGroup = true then
                addUserToGroupEveryone(ODBCConnection, User:id, CurrentUser)
            end if,
            notifyUserCreate(ODBCConnection, User:id, DisplayName, CurrentUser),
            if true = SendEmail then
                sendEmailToUser(ODBCConnection, User, newuser, CurrentUser)
            end if,
            UserID = User:id
        end if.

%=====================================================================================================
% updateUser
%=====================================================================================================
constants
    sql_updateUser : string = "UPDATE wwUsers SET displayName=?,loweredLogin=?,loweredEmail=?,isActive=?,isLockedOut=? WHERE userId=?".
    sql_updateUserSystemVersioned : string =
        "UPDATE wwUsers SET displayName=?,loweredLogin=?,loweredEmail=?,isActive=?,isLockedOut=?,SysUser=? WHERE userId=?".
    sql_updateUserEx : string = @"UPDATE wwUsers SET displayName=?,loweredLogin=?,loweredEmail=?,isActive=?,isLockedOut=?,password=?,lastPasswordChangeDate=?,
        algorithm=? WHERE userId=?".
    sql_updateUserExSystemVersioned : string = @"UPDATE wwUsers SET displayName=?,loweredLogin=?,loweredEmail=?,isActive=?,isLockedOut=?,password=?,lastPasswordChangeDate=?,
        algorithm=?, SysUser=? WHERE userId=?".

clauses
    updateUser(ODBCConnection, CurrentUser, UserID, DisplayName, Login, Email, Password, UpdatePassword, IsActive, IsLockedout, SkipCheck) :-
        OldUser = getUserById(ODBCConnection, UserID),
        checkNameLength(DisplayName),
        checkNameLength(Login),
        checkNameLength(Email),
        LoweredLogin = string::toLowerCase(Login),
        LoweredEmail = string::toLowerCase(Email),
        if SkipCheck = false then
            if OldUser:displayName >< DisplayName then
                errorIfDisplayNameExists(ODBCConnection, DisplayName)
            end if,
            if OldUser:eMail >< LoweredEmail and LoweredEmail <> "" then
                errorIfLoweredMailExists(ODBCConnection, LoweredEmail)
            end if,
            if OldUser:login >< LoweredLogin then
                errorIfLoweredLoginExists(ODBCConnection, LoweredLogin)
            end if
        end if,
        ParamList =
            varM{value*}::new([string(DisplayName), string(LoweredLogin), string(LoweredEmail), odbc_bool2int(IsActive), odbc_bool2int(IsLockedOut)]),
        if true = UpdatePassword then
            checkPasswordRequirements(Password),
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            ParamList:value :=
                list::append(ParamList:value, [string(encryptPassword(Password)), gmtTimeValue(Now), integer(getNewestEncryptionAlg())]),
            if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
                SQLCommand = sql_updateUserExSystemVersioned,
                ParamList:value := list::append(ParamList:value, [integer(CurrentUser)])
            else
                SQLCommand = sql_updateUserEx
            end if
        elseif dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            SQLCommand = sql_updateUserSystemVersioned,
            ParamList:value := list::append(ParamList:value, [integer(CurrentUser)])
        else
            SQLCommand = sql_updateUser
        end if,
        ParamList:value := list::append(ParamList:value, [integer(UserID)]),
        ODBCConnection:execCommand(SQLCommand, ParamList:value),
        notifyUserUpdate(ODBCConnection, UserID, OldUser:displayName, DisplayName).

constants
    sql_UpdateUserEMail = "UPDATE wwUsers SET loweredEmail=? WHERE userId=?".
    sql_UpdateUserEMailSystemVersioned = "UPDATE wwUsers SET loweredEmail=?,SysUser=? WHERE userId=?".
    sql_UpdateUserLogin = "UPDATE wwUsers SET loweredLogin=? WHERE userId=?".
    sql_UpdateUserLoginSystemVersioned = "UPDATE wwUsers SET loweredLogin=?, SysUser=? WHERE userId=?".
    sql_UpdateUserDisplayName = "UPDATE wwUsers SET displayName=? WHERE userId=?".
    sql_UpdateUserDisplayNameSystemVersioned = "UPDATE wwUsers SET displayName=?,SysUser=? WHERE userId=?".
    sql_UpdateUserIsActive = "UPDATE wwUsers SET IsActive=? WHERE userId=?".
    sql_UpdateUserIsActiveSystemVersioned = "UPDATE wwUsers SET IsActive=?,SysUser=? WHERE userId=?".

clauses
    updateUserEmail(ODBCConnection, UserID, Email, CurrentUser) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_UpdateUserEMailSystemVersioned, [string(Email), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_UpdateUserEMail, [string(Email), integer(UserID)])
        end if,
        notifyUserUpdate(ODBCConnection, UserID, "", "").

clauses
    updateUserLogin(ODBCConnection, UserID, Login, CurrentUser) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_UpdateUserLoginSystemVersioned, [string(Login), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_UpdateUserLogin, [string(Login), integer(UserID)])
        end if,
        notifyUserUpdate(ODBCConnection, UserID, "", "").

clauses
    updateUserName(ODBCConnection, UserID, Name, CurrentUser) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_UpdateUserDisplayNameSystemVersioned, [string(Name), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_UpdateUserDisplayName, [string(Name), integer(UserID)])
        end if,
        notifyUserUpdate(ODBCConnection, UserID, "", "").

clauses
    updateUserActive(ODBCConnection, UserID, IsActive, CurrentUser, GroupNumber) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_UpdateUserIsActiveSystemVersioned, [integer(IsActive), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_UpdateUserIsActive, [integer(IsActive), integer(UserID)])
        end if,
        if IsActive = 0 then
            deleteMemberFromAllGroups(ODBCConnection, UserID)
        else
            GroupMembers = getGroupMembers(ODBCConnection, GroupNumber),
            if not(UserID in GroupMembers) then
                setGroupMembers(ODBCConnection, GroupNumber, [UserID | GroupMembers], CurrentUser)
            end if
        end if,
        notifyUserUpdate(ODBCConnection, UserID, "", "").

%=====================================================================================================
% deleteUser
%=====================================================================================================
constants
    sql_DeleteUser : string = "UPDATE wwUsers SET isActive=0 WHERE userId=?".
    sql_DeleteUserSystemVersioned : string = "UPDATE wwUsers SET isActive=0,SysUser=? WHERE userId=?".

clauses
    deleteUser(ODBCConnection, UserID, CurrentUser) :-
        checkUserExist(ODBCConnection, UserID),
        if UserID = CurrentUser then
            serviceException::userError("User is not allowed to delete itself")
        end if,
        notifyBeforeUserDelete(ODBCConnection, UserID, CurrentUser),
        deleteMemberFromAllGroups(ODBCConnection, UserID),
        notifyUserDelete(ODBCConnection, UserID, CurrentUser),
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_DeleteUserSystemVersioned, [integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_DeleteUser, [integer(UserID)])
        end if.

/********************************************************************
    tryValidateUser
*********************************************************************/
constants
    sql_tryValidateUser : string = @"SELECT userId,password,displayName,algorithm FROM wwUsers WHERE loweredLogin=? AND isActive=1 AND isLockedOut=0".
    sql_tryValidateUserByEMailAlso : string =
        @"SELECT userId,password,displayName, algorithm FROM wwUsers WHERE (loweredLogin=? OR loweredEmail=?) AND isActive=1 AND isLockedOut=0".

clauses
    tryValidateUser(_Request, ODBCConnection, Login, Password) = tuple(UserID, DisplayName) :-
        UseEMailAsLogin = toTerm(appsettings::getKeyValue("Authentication/UseEmailAsLogin")),
        LoweredLoginStr = string::toLowerCase(Login),
        LoweredLogin = string(LoweredLoginStr),
        if true = UseEMailAsLogin then
            Stmt = ODBCConnection:execDirect(sql_tryValidateUserByEMailAlso, [LoweredLogin, LoweredLogin])
        else
            Stmt = ODBCConnection:execDirect(sql_tryValidateUser, [LoweredLogin])
        end if,
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024),
                Stmt:bindCol_string(3, 1024)
            end if,
            if Stmt:fetch() and PasswordHash = Stmt:getColumnValue_string(2) and EncryptionAlg = Stmt:getColumnValue_integer(4) and
                GivenPW = encryptPassword(Password, EncryptionAlg) and
                (PasswordHash = GivenPW or passwordValidation::password_validate(Password, PasswordHash))
            then
                UserID = Stmt:getColumnValue_integer(1),
                DisplayName = Stmt:getColumnValue_string(3)
            else
                if Login <> "" and Password <> "" then
                    checkLoginHistory(LoweredLoginStr, time::getCurrentGmtTimeValue())
                end if,
                fail
            end if
        finally
            Stmt:free()
        end try.

/********************************************************************
    tryGetUserByLogin
*********************************************************************/
constants
    sql_tryGetUserByLogin : string = @"SELECT userId FROM wwUsers WHERE loweredLogin=? AND isActive=1 AND isLockedOut=0".
    sql_tryGetUserByEMailAlso : string = @"SELECT userId FROM wwUsers WHERE (loweredLogin=? OR loweredEmail=?) AND isActive=1 AND isLockedOut=0".

clauses
    tryGetUserByLogin(ODBCConnection, Login) = UserID :-
        UseEMailAsLogin = toTerm(appsettings::getKeyValue("Authentication/UseEmailAsLogin")),
        LoweredLoginStr = string::toLowerCase(Login),
        LoweredLogin = string(LoweredLoginStr),
        if true = UseEMailAsLogin then
            Stmt = ODBCConnection:execDirect(sql_tryGetUserByEMailAlso, [LoweredLogin, LoweredLogin])
        else
            Stmt = ODBCConnection:execDirect(sql_tryGetUserByLogin, [LoweredLogin])
        end if,
        try
            if Stmt:fetch() then
                UserID = Stmt:getColumnValue_integer(1)
            else
                fail
            end if
        finally
            Stmt:free()
        end try.

/********************************************************************
    isNewDevice
*********************************************************************/
clauses
    isNewDevice(ODBCConnection, Fingerprint, UserID, DevName, IsBrowserInternal) = IsNewDevice :-
        NewDeviceNeedsNotification = toTerm(appsettings::getKeyValue("Authentication/NewDeviceNeedsApprovalOnlyNotify")),
        if noRecordForUserID(ODBCConnection, UserID) then
            % Add new device without approval
            addNewDevice(ODBCConnection, Fingerprint, UserID, "", DevName, true),
            if NewDeviceNeedsNotification = true then
                % This is the notify-only path, and the device was just added as approved above, so the
                % login is meant to proceed. Without this the send failure propagated and denied the
                % login outright - the user was refused access because an informational email could not
                % be sent. It is the first login of every account that takes this branch, so with SMTP
                % unreachable no account could sign in for the first time at all. The sibling branch
                % below already swallowed the same failure; only this one did not.
                try
                    User = getUserById(ODBCConnection, UserID),
                    sendEmailToUser(ODBCConnection, User, notifynewdevice, UserID, Fingerprint, DevName)
                catch TraceId do
                    log::writef(log::error, "Could not send the new-device notification for user %; the login is allowed to continue. %", UserID,
                        exceptionDump::dumpToString(TraceId))
                end try
            end if,
            IsNewDevice = false
        elseif isDeviceApproved(ODBCConnection, Fingerprint, UserID, DevName) then
            IsNewDevice = false
        else
            NewDeviceNeedsApproval = toTerm(appsettings::getKeyValue("Authentication/NewDeviceNeedsApproval")),
            % Add new device and send Email/SMS with token to  the user
            if noRecordForDevice(ODBCConnection, Fingerprint, UserID) then
                IsDeviceApproved = if IsBrowserInternal = true or NewDeviceNeedsApproval = false then true else false end if,
                addNewDevice(ODBCConnection, Fingerprint, UserID, "", DevName, IsDeviceApproved)
            end if,
            if IsBrowserInternal = true then
                IsNewDevice = false
            else
                try
                    User = getUserById(ODBCConnection, UserID),
                    if NewDeviceNeedsApproval = true then
                        sendEmailToUser(ODBCConnection, User, approvenewdevice, UserID, Fingerprint)
                    elseif NewDeviceNeedsNotification = true then
                        sendEmailToUser(ODBCConnection, User, notifynewdevice, UserID, Fingerprint, DevName)
                    end if
                catch _ do
                    succeed
                end try,
                IsNewDevice = NewDeviceNeedsApproval
            end if
        end if.

constants
    sql_noRecordForUserID = @"SELECT count(*) FROM wwNewDevices WHERE UserID=?".

class predicates
    noRecordForUserID : (odbcConnection ODBCConnection, integer UserID) determ.
clauses
    noRecordForUserID(ODBCConnection, UserID) :-
        ServerType = getServerType(ODBCConnection),
        Stmt = ODBCConnection:execDirect(sql_noRecordForUserID, [integer(UserID)]),
        try
            if ServerType = oracle then
                Stmt:bindCol_integer(1)
            end if,
            Stmt:fetch(),
            if ServerType = postgreSql then
                0 = Stmt:getColumnValue_integer64(1)
            else
                0 = Stmt:getColumnValue_integer(1)
            end if
        finally
            Stmt:free()
        end try.

constants
    sql_noRecordForDevice = @"SELECT count(*) FROM wwNewDevices WHERE UserID=? AND Fingerprint=?".
    sql_noRecordForDeviceOracle = @"SELECT count(*) FROM wwNewDevices WHERE UserID=:Param01 AND to_char(Fingerprint)=:Param02".

class predicates
    noRecordForDevice : (odbcConnection ODBCConnection, string Fingerprint, integer UserID) determ.
clauses
    noRecordForDevice(ODBCConnection, Fingerprint, UserID) :-
        ServerType = getServerType(ODBCConnection),
        if ServerType = oracle then
            Stmt = ODBCConnection:execDirect(sql_noRecordForDeviceOracle, [integer(UserID), string(Fingerprint)])
        else
            Stmt = ODBCConnection:execDirect(sql_noRecordForDevice, [integer(UserID), string(Fingerprint)])
        end if,
        try
            if ServerType = oracle then
                Stmt:bindCol_integer(1)
            end if,
            Stmt:fetch(),
            0 = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try.

constants
    sql_AddNewDevice = @"INSERT INTO wwNewDevices(UserID, Fingerprint, Time, Token, DeviceName, Approved)
        VALUES(?,?,?,?,?,?)".

class predicates
    addNewDevice : (odbcConnection ODBCConnection, string Fingerprint, integer UserID, string Token, string DevName, boolean Approved).
clauses
    addNewDevice(ODBCConnection, Fingerprint, UserID, Token, DevName, Approved) :-
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ODBCConnection:execCommand(sql_AddNewDevice,
            [
                integer(UserID),
                string(Fingerprint),
                gmtTimeValue(time::getCurrentGmtTimeValue()),
                string(Token),
                string(DevName),
                odbc_bool2int(Approved)
            ]).

constants
    sql_GetApproved = @"SELECT Approved, DeviceName FROM wwNewDevices WHERE UserID=? AND Fingerprint=?".
    sql_GetApprovedOracle = @"SELECT Approved, DeviceName FROM wwNewDevices WHERE UserID=:Param01 AND to_char(Fingerprint)=:Param02".
    sql_UpdateDevName = @"UPDATE wwNewDevices SET DeviceName=? WHERE UserID=? and Fingerprint=?".
    sql_UpdateDevNameOracle = @"UPDATE wwNewDevices SET DeviceName=:Param01 WHERE UserID=:Param02 and to_char(Fingerprint)=:Param03".

class predicates
    isDeviceApproved : (odbcConnection ODBCConnection, string Fingerprint, integer UserID, string DevName) determ.
clauses
    isDeviceApproved(ODBCConnection, Fingerprint, UserID, DevName) :-
        ServerType = getServerType(ODBCConnection),
        if ServerType = oracle then
            Stmt = ODBCConnection:execDirect(sql_GetApprovedOracle, [integer(UserID), string(Fingerprint)])
        else
            Stmt = ODBCConnection:execDirect(sql_GetApproved, [integer(UserID), string(Fingerprint)])
        end if,
        try
            if ServerType = oracle then
                Stmt:bindCol_boolean(1),
                Stmt:bindCol_string(2, 102400)
            end if,
            Stmt:fetch(),
            Approved = Stmt:getColumnValue_boolean(1),
            DeviceName = Stmt:getColumnValue_string(2),
            if true = Approved and DevName <> DeviceName then
                if ServerType = oracle then
                    ODBCConnection:execCommand(sql_UpdateDevNameOracle, [string(DevName), integer(UserID), string(Fingerprint)])
                else
                    ODBCConnection:execCommand(sql_UpdateDevName, [string(DevName), integer(UserID), string(Fingerprint)])
                end if
            end if,
            Approved = true
        finally
            Stmt:free()
        end try.

constants
    sql_GetTokenTime = @"SELECT Time FROM wwNewDevices WHERE Token=? AND Fingerprint=?".
    sql_GetTokenTimeOracle = @"SELECT Time FROM wwNewDevices WHERE to_char(Token)=:Param01 AND to_char(Fingerprint)=:Param02".
    sql_UpdateDevice = @"UPDATE wwNewDevices SET Approved=1 WHERE Token=? AND Fingerprint=?".
    sql_UpdateDeviceOracle = @"UPDATE wwNewDevices SET Approved=1 WHERE to_char(Token)=:Param01 AND to_char(Fingerprint)=:Param02".
    numberOfMinutes = 5.
    twoMinutesInTicks = 60 * numberOfMinutes * oneSecond.

clauses
    approveDevice(ODBCConnection, Fingerprint, Token) :-
        ServerType = getServerType(ODBCConnection),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        if ServerType = oracle then
            Stmt = ODBCConnection:execDirect(sql_GetTokenTimeOracle, [string(Token), string(Fingerprint)])
        else
            Stmt = ODBCConnection:execDirect(sql_GetTokenTime, [string(Token), string(Fingerprint)])
        end if,
        try
            if Stmt:fetch() then
                TokenTime = Stmt:getColumnValue_gmtTimeValue(1),
                Now = time::getCurrentGmtTimeValue(),
                if Now < TokenTime + twoMinutesInTicks then
                    if ServerType = oracle then
                        ODBCConnection:execCommand(sql_UpdateDeviceOracle, [string(Token), string(Fingerprint)])
                    else
                        ODBCConnection:execCommand(sql_UpdateDevice, [string(Token), string(Fingerprint)])
                    end if
                else
                    serviceException::userErrorF("Try to login again and approve device within % minutes", numberOfMinutes)
                end if
            else
                serviceException::userError("New computer/browser was used to approve. Try to login again and approve on the same computer/browser.")
            end if
        finally
            Stmt:free()
        end try.

% TODO:
clauses
    tryLogoutUser(_, _) = userStore::noAction.

/********************************************************************
    checkLoginHistory
*********************************************************************/
constants
    oneSecondDelay = 1000.
    oneMinuteDelay = 1000000.
    maxNumberOfLoginPerMinute = 10.
    oneMinuteInTicks = 60 * oneSecond.

class facts
    loginCache : mapM{string Login, gmtTimeValue* Time} := mapM_redBlack_cas::new().

class predicates
    checkLoginHistory : (string Login, gmtTimeValue Time).
clauses
    checkLoginHistory(Login, Time) :-
        PreviousLoginTimes = if PrevLoginTimes = loginCache:tryGet(Login) then PrevLoginTimes else [] end if,
        LogInTimesList = [Time | PreviousLoginTimes],
        LastMinuteLoginTimeList =
            [ T ||
                T in LogInTimesList,
                T >= Time - oneMinuteInTicks
            ],
        log::writef(log::info, "Login failed for '%s'", Login),
        loginCache:set(Login, LastMinuteLoginTimeList),
        Delay = if list::length(LastMinuteLoginTimeList) > maxNumberOfLoginPerMinute then oneMinuteDelay else oneSecondDelay end if,
        multiThread_native::sleep(Delay).

/*************************************************************************
    getUserName, called from dir and ws manager
*************************************************************************/
constants
    sql_GetUserNameByID : string = "SELECT displayName FROM wwUsers WHERE userId=?".

clauses
    getUserName(ODBCConnection, UserID) = UserName :-
        if User = userCache:tryGet(UserID) then
            UserName = User:displayName
        else
            Stmt = ODBCConnection:execDirect(sql_GetUserNameByID, [integer(UserID)]),
            try
                if oracle = getServerType(ODBCConnection) then
                    Stmt:bindCol_string(1, 1024)
                end if,
                if Stmt:fetch() then
                    UserName = Stmt:getColumnValue_string(1)
                else
                    UserName = "<deleted user>"
                end if
            finally
                Stmt:free()
            end try
        end if.

/*************************************************************************
    getUserById
*************************************************************************/
constants
    sql_GetUserByID : string = "SELECT %s FROM wwUsers WHERE userId=?".

clauses
    getUserById(ODBCConnection, UserID) = User :-
        if User = userCache:tryGet(UserID) then
        else
            Stmt = ODBCConnection:execDirect(string::format(sql_GetUserByID, commonUserProperties), [integer(UserID)]),
            try
                if not(Stmt:fetch()) then
                    raise_ErrorUnknownUserID(UserID)
                end if,
                User = getCommonUserProperties(Stmt),
                userCache:set(UserID, User)
            finally
                Stmt:free()
            end try
        end if.

/*************************************************************************
    GetUserByEmail
*************************************************************************/
constants
    sql_GetUserByEMail : string = "SELECT %s FROM wwUsers WHERE loweredEmail= ?".

clauses
    tryGetUserByEmail(ODBCConnection, EMail, OnlyActive) = User :-
        SQL = if true = OnlyActive then string::concat(sql_GetUserByEMail, " AND isActive=1") else sql_GetUserByEMail end if,
        Stmt = ODBCConnection:execDirect(string::format(SQL, commonUserProperties), [string(string::toLowerCase(EMail))]),
        try
            Stmt:fetch(),
            User = getCommonUserProperties(Stmt)
        finally
            Stmt:free()
        end try.

/*************************************************************************
    GetUserByEmailOrLogin
*************************************************************************/
constants
    sql_GetUserByEMailOrLogin : string = "SELECT %s FROM wwUsers WHERE (loweredLogin=? OR loweredEmail=?)".

clauses
    tryGetUserByEmailOrLogin(ODBCConnection, EMail, OnlyActive) = User :-
        SQL = if true = OnlyActive then string::concat(sql_GetUserByEMailOrLogin, " AND isActive=1") else sql_GetUserByEMailOrLogin end if,
        LoweredEmail = string::toLowerCase(EMail),
        Stmt = ODBCConnection:execDirect(string::format(SQL, commonUserProperties), [string(LoweredEmail), string(LoweredEmail)]),
        try
            Stmt:fetch(),
            User = getCommonUserProperties(Stmt)
        finally
            Stmt:free()
        end try.

/*************************************************************************
    GetUserByLoginName
*************************************************************************/
constants
    sql_GetUserByLoginName : string = "SELECT %s FROM wwUsers WHERE loweredLogin= ?".

clauses
    tryGetUserByName(_ODBCConnection, userStore::systemUserName) = User :-
        !,
        User = user::new(),
        User:id := userStore::systemUser.

    tryGetUserByName(ODBCConnection, Name) = User :-
        Stmt = ODBCConnection:execDirect(string::format(sql_GetUserByLoginName, commonUserProperties), [string(string::toLowerCase(Name))]),
        try
            Stmt:fetch(),
            User = getCommonUserProperties(Stmt)
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    Find a list Users by Name or EMail
%=====================================================================================================
constants
    sql_GetUserByLoginLike : string = "SELECT % FROM wwUsers WHERE loweredLogin LIKE ?".
    sql_GetUserByEmailLike : string = "SELECT % FROM wwUsers WHERE loweredEmail LIKE ?".

clauses
    findUsersByLogin(ODBCConnection, LoginToMatch) = findUsersLike(ODBCConnection, sql_GetUserByLoginLike, LoginToMatch).

    findUsersByEMail(ODBCConnection, EMailToMatch) = findUsersLike(ODBCConnection, sql_GetUserByEmailLike, EMailToMatch).

class predicates
    findUsersLike : (odbcConnection, string SqlTemplate, string Criteria) -> user*.
clauses
    findUsersLike(ODBCConnection, SQL, Criteria) = UL :-
        Stmt = ODBCConnection:execDirect(string::format(SQL, commonUserProperties), [string(Criteria)]),
        try
            UL = [ getCommonUserProperties(Stmt) || Stmt:fetch_nd() ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    get all users
%=====================================================================================================
constants
    sql_GetAllUsers : string = "SELECT % FROM wwUsers".
    sql_filterActive = " WHERE isActive=1".

clauses
    getAllUsers(ODBCConnection, IncludeInactive) = List :-
        SQLString1 = string::format(sql_GetAllUsers, commonUserProperties),
        SQL = if IncludeInactive = false then string::concat(SQLString1, sql_filterActive) else SQLString1 end if,
        Stmt = ODBCConnection:execDirect(SQL),
        try
            List = [ getCommonUserProperties(Stmt) || Stmt:fetch_nd() ]
        finally
            Stmt:free()
        end try.

/*************************************************************************
    getAllUsersWithNames
*************************************************************************/
constants
    sql_getAllUsersWithNames : string = "SELECT userId,displayName FROM wwUsers WHERE isActive=1".

clauses
    getAllUsersWithNames(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_getAllUsersWithNames),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024)
            end if,
            List =
                [ tuple(Id, Name) ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2)
                ]
        finally
            Stmt:free()
        end try.

/*************************************************************************
    getAllUsers
*************************************************************************/
constants
    sql_getAllUserIDs : string = "SELECT userId FROM wwUsers WHERE isActive=1".

clauses
    getAllUsers(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_getAllUserIDs),
        try
            List =
                [ Id ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    lookupUserNames
%=====================================================================================================
constants
    sql_lookupUserNames : string = "SELECT userId,displayName FROM wwUsers where isActive=1 AND userId IN (%) ORDER BY displayName".

clauses
    lookupUserNames(_, []) = [] :-
        !.

    lookupUserNames(ODBCConnection, UserList) = List :-
        SQLINPUTLIST = [ integer(User) || User in UserList ],
        QuestionmarkList = tools::getNQuestionMarks(list::length(SQLINPUTLIST)),
        Stmt = ODBCConnection:execDirect(string::format(sql_lookupUserNames, QuestionmarkList), SQLINPUTLIST),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024)
            end if,
            List =
                [ tuple(Id, Name) ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% getCommonUserProperties
%=====================================================================================================
constants
    commonUserProperties : string = @"userId,loweredLogin,loweredEmail,displayName,isActive,isLockedOut,
        createDate,lastLoginDate,lastPasswordChangeDate,lastLockoutDate,lastAccessDate".

class predicates
    getCommonUserProperties : (odbcStatement Stmt) -> user.
clauses
    getCommonUserProperties(Stmt) = User :-
        User = user::new(),
        User:id := Stmt:getColumnValue_integer(1),
        LoginValue = Stmt:getColumnValue(2),
        if LoginValue = core::string(Login) then
        elseif LoginValue = core::string8(V) then
            Login = string8::fromUtf8(V)
        else
            Login = ""
        end if,
        User:login := Login,
        EmailValue = Stmt:getColumnValue(3),
        if EmailValue = core::string(Email) then
        elseif EmailValue = core::string8(V1) then
            Email = string8::fromUtf8(V1)
        else
            Email = ""
        end if,
        User:eMail := Email,
        DisplayNameValue = Stmt:getColumnValue(4),
        if DisplayNameValue = core::string(DisplayName) then
        elseif DisplayNameValue = core::string8(V2) then
            DisplayName = string8::fromUtf8(V2)
        else
            DisplayName = ""
        end if,
        User:displayName := DisplayName,
        User:isActive := odbc_int2bool(Stmt:getColumnValue_integer(5)),
        User:isLockedOut := odbc_int2bool(Stmt:getColumnValue_integer(6)),
        User:creationDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 7, 0)),
        User:lastLoginDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 8, 0)),
        User:lastPasswordChangeDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 9, 0)),
        User:lastLockoutDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 10, 0)),
        User:lastAccessTime := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 11, 0)).

class predicates
    getColumnValue_localTimeValue_default : (odbcStatement Stmt, odbc_native::fieldIndex Col, localTimeValue Default) -> localTimeValue Value.
clauses
    getColumnValue_localTimeValue_default(Stmt, Col, Default) = Result :-
        Val = Stmt:getColumnValue(Col),
        if localTimeValue(Result) = Val then
            succeed
        elseif none() = Val then
            Result = Default
        else
            serviceException::internalError()
        end if.

%=====================================================================================================
% changePassword is called when the logged in user changes his PW
%=====================================================================================================
constants
    sql_ChangePassword : string = @"UPDATE wwUsers SET password=?, lastPasswordChangeDate=?,failedPasswordAttemptCount=0,
    algorithm =? WHERE userId=?".
    sql_ChangePasswordSystemVersioned : string =
        @"UPDATE wwUsers SET password=?, lastPasswordChangeDate=?,failedPasswordAttemptCount=0,algorithm =?,SysUser=? WHERE userId=?".

clauses
    changePassword(ODBCConnection, UserID, OldPassword, NewPassword, CurrentUser) :-
        if OldPassword <> "" then
            validateUserPassWord(ODBCConnection, UserID, OldPassword)
        end if,
        checkPasswordRequirements(NewPassword),
        NewEnCrypted = encryptPassword(NewPassword),
        checkDescription(NewEnCrypted),
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        EncryptionAlgorithm = getNewestEncryptionAlg(),
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_ChangePasswordSystemVersioned,
                [string(NewEnCrypted), gmtTimeValue(Now), integer(EncryptionAlgorithm), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_ChangePassword, [string(NewEnCrypted), gmtTimeValue(Now), integer(EncryptionAlgorithm), integer(UserID)])
        end if,
        notifyUserAnyUpdate(ODBCConnection, UserID).

%=====================================================================================================
% generateNewPassword is called by an admin to auto generate a new PW for a user.
%=====================================================================================================
clauses
    generateNewPassword(ODBCConnection, UserID, CurrentUser) :-
        if enablePasswordRetrieval = false then
            serviceException::userError("Mailing PW to user is not allowed")
        end if,
        NewPassword = passWordGenerator::generatePassword(),
        NewEnCrypted = encryptPassword(NewPassword),
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ODBCConnection:execCommand(sql_ChangePassword, [string(NewEnCrypted), gmtTimeValue(Now), integer(getNewestEncryptionAlg()), integer(UserID)]),
        notifyUserAnyUpdate(ODBCConnection, UserID),
        User = getUserById(ODBCConnection, UserID),
        sendEmailToUser(ODBCConnection, User, olduser, CurrentUser).

%=====================================================================================================
% unlockUser
%=====================================================================================================
constants
    sql_UnlockUser : string = "UPDATE wwUsers SET isLockedOut=0,failedPasswordAttemptCount=0 WHERE userId=?".
    sql_UnlockUserSystemVersioned : string = "UPDATE wwUsers SET isLockedOut=0,failedPasswordAttemptCount=0,SysUser=? WHERE userId=?".

clauses
    unlockUser(ODBCConnection, UserID, CurrentUser) :-
        checkUserExist(ODBCConnection, UserID),
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_UnlockUserSystemVersioned, [integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_UnlockUser, [integer(UserID)])
        end if,
        notifyUserAnyUpdate(ODBCConnection, UserID).

%=====================================================================================================
% resetPassword, called from "auth_" when user provides a new PW
%=====================================================================================================
constants
    sql_RetrieveToken : string = "SELECT tokenForPWReset FROM wwUsers WHERE userId=? AND timeStampPWReset>?".

clauses
    resetPassword(ODBCConnection, Email, Token, NewPassword) :-
        checkPasswordRequirements(NewPassword),
        Minutes = toTerm(appsettings::getKeyValue("Authentication/PWResetTime")),
        MinutesBack = time::newFromGMT(time::getCurrentGmtTimeValue()),
        MinutesBack:subtractDuration(duration::new(0, 0, Minutes, 0)),
        resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, MinutesBack).

    setPasswordNewUser(ODBCConnection, Email, Token, NewPassword) :-
        checkPasswordRequirements(NewPassword),
        Days = toTerm(appsettings::getKeyValue("Authentication/PWLoginTime")),
        DaysBack = time::now(),
        DaysBack:subtractDuration(duration::new(Days, 0, 0, 0)),
        resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, DaysBack).

predicates
    resetPasswordByUser : (odbcConnection ODBCConnection, string Email, string Token, string NewPassword, gmtTime TimeOut).
clauses
    resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, TimeOut) :-
        if User = tryGetUserByEmail(ODBCConnection, Email) then
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            Stmt = ODBCConnection:execDirect(sql_RetrieveToken, [integer(User:id), gmtTimeValue(TimeOut:gmtTimeValue)]),
            try
                if not(Stmt:fetch()) then
                    serviceException::userError("Link for Password reset timed out, please request a new link")
                end if,
                StoredTokenValue = Stmt:getColumnValue(1),
                if StoredTokenValue = core::string(StoredToken) then
                elseif StoredTokenValue = core::string8(V) then
                    StoredToken = string8::fromUtf8(V)
                else
                    StoredToken = ""
                end if
            finally
                Stmt:free()
            end try,
            if Token >< StoredToken then
                serviceException::userError("Valid password token is not found")
            end if,
            NewEnCrypted = encryptPassword(NewPassword),
            checkDescription(NewEnCrypted),
            Now = time::getCurrentGmtTimeValue(),
            ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
            ODBCConnection:execCommand(sql_ChangePassword,
                [string(NewEnCrypted), gmtTimeValue(Now), integer(getNewestEncryptionAlg()), integer(User:id)]),
            ODBCConnection:execCommand(sql_CreateTokenForPWReset, [none, none, integer(User:id)]),
            notifyUserAnyUpdate(ODBCConnection, User:id)
        end if.

%=====================================================================================================
% emailPasswordReset; Send an mail, where user can create a new Password
%=====================================================================================================
clauses
    recoverPasswordFromEmail(ODBCConnection, Email, CurrentUser) :-
        if User = tryGetUserByEmailOrLogin(ODBCConnection, Email) then
            sendEmailToUser(ODBCConnection, User, olduser, CurrentUser)
        end if.

    recoverPasswordFromId(ODBCConnection, UserID, CurrentUser) :-
        User = getUserById(ODBCConnection, UserID),
        sendEmailToUser(ODBCConnection, User, olduser, CurrentUser).

clauses
    sendEmailToUser(ODBCConnection, User, NewUser, CurrentUser, Fingerprint, LoginDevice) :-
        Map = mapM_redBlack{string, string}::new(),
        Map:set("DisplayName", User:displayName),
        Map:set("Login", User:login),
        Map:set("Signature", signature),
        Map:set("Device", LoginDevice),
        NormURLFact = if public_url in ["", "null"] then service_url else public_url end if,
        if NormURLFact = "" then
            log::write(log::error,
                "No base URL for email links: Authentication/VVRealURL is unset and no Referer has been seen yet. Links in this email will be relative. Set Authentication/VVRealURL.")
        end if,
        NormURL1 = if '/' = string::tryLastChar(NormURLFact) then NormURLFact else string::concat(NormURLFact, "/") end if,
        NormURL = string::replaceFirst(NormURL1, ":443", ""),
        try
            if enablePasswordRetrieval = true then
                Password = getPassword(ODBCConnection, User:id, getEncryptionAlgorithmForUser(ODBCConnection, User:id)),
                Map:set("Password", Password),
                if NewUser = newuser then
                    mailSupport::sendMessage(welcome_email_template, [User:email], [], replyEmail, "Password Recovery", Map)
                else
                    mailSupport::sendMessage(logininfo_email_template, [User:email], [], replyEmail, "Password Recovery", Map)
                end if
            else
                Token =
                    if NewUser = approvenewdevice then
                        createTokenForNewDeviceApproval(ODBCConnection, User:id, Fingerprint)
                    elseif NewUser = notifynewdevice then
                        createTokenForPWReset(ODBCConnection, User:id, CurrentUser)
                    else
                        createTokenForPWReset(ODBCConnection, User:id, CurrentUser)
                    end if,
                Map:set("BaseURL", NormURL),
                if NewUser = newuser then
                    Map:set("ChangeURL", string::concat(NormURL, "#NewUser/", User:email, "/", Token)),
                    mailSupport::sendMessage(welcome_new_pw_email_template, [User:email], [], replyEmail, "Welcome", Map)
                elseif NewUser = olduser then
                    Map:set("ChangeURL", string::concat(NormURL, "#ResetPW/", User:email, "/", Token)),
                    Map:set("NumberOfMinutes", appsettings::getKeyValue("Authentication/PWResetTime")),
                    mailSupport::sendMessage(password_reset_email_template, [User:email], [], replyEmail, "Password Reset", Map)
                elseif NewUser = approvenewdevice then
                    Map:set("ChangeURL", string::concat(NormURL, "#ApproveDevice/", User:email, "/", Token)),
                    mailSupport::sendMessage(approve_new_device_email_template, [User:email], [], replyEmail, "Approve Login from New Device", Map)
                elseif NewUser = notifynewdevice then
                    Map:set("ChangeURL", string::concat(NormURL, "#ResetPW/", User:email, "/", Token)),
                    Now = time::now(),
                    LoginTime = string::format("%s %s", Now:formatLongDate(), Now:formatTime()),
                    Subject = string::format("New Device Login Detected on Your Account at %s", LoginTime),
                    mailSupport::sendMessage(notification_new_device_email_template, [User:email], [], replyEmail, Subject, Map)
                end if
            end if
        catch _ do
            serviceException::infrastructureError("Email cannot be sent. Check Email settings.")
        end try.

%=====================================================================================================
% createTokenForPWReset
%=====================================================================================================
constants
    sql_CreateTokenForPWReset : string = "UPDATE wwUsers SET tokenForPWReset=?,timeStampPWReset=? WHERE userId=?".
    sql_CreateTokenForPWResetSystemVersioned : string = "UPDATE wwUsers SET tokenForPWReset=?,timeStampPWReset=?,SysUser=? WHERE userId=?".

class predicates
    createTokenForPWReset : (odbcConnection ODBCConnection, integer UserId, integer CurrentUser) -> string Token.
clauses
    createTokenForPWReset(ODBCConnection, UserId, CurrentUser) = Token :-
        Token = generateToken(),
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        if dataSources::isSysUserExists(ODBCConnection, "wwUsers") then
            ODBCConnection:execCommand(sql_CreateTokenForPWResetSystemVersioned,
                [string(Token), gmtTimeValue(Now), integer(CurrentUser), integer(UserID)])
        else
            ODBCConnection:execCommand(sql_CreateTokenForPWReset, [string(Token), gmtTimeValue(Now), integer(UserID)])
        end if.

constants
    sql_CreateTokenForDeviceApproval : string = "UPDATE wwNewDevices SET Token=?, Time=? WHERE userId=? AND Fingerprint=?".

class predicates
    createTokenForNewDeviceApproval : (odbcConnection ODBCConnection, integer UserID, string Fingerprint) -> string Token.
clauses
    createTokenForNewDeviceApproval(ODBCConnection, UserID, Fingerprint) = Token :-
        Token = generateToken(),
        Now = time::getCurrentGmtTimeValue(),
        ODBCConnection:timeFormatter := timeFormatter::new_UTC(),
        ODBCConnection:execCommand(sql_CreateTokenForDeviceApproval, [string(Token), gmtTimeValue(Now), integer(UserID), string(Fingerprint)]).

class predicates
    generateToken : () -> string Token.
clauses
    generateToken() = Token :-
        T1 = cryptography::generateBase64Token(),
        T2 = string::replaceAll(T1, "+", "-"),
        T3 = string::replaceAll(T2, "/", "_"),
        Token = string::replaceAll(T3, "=", ".").

%=====================================================================================================
%=====================================================================================================
%          Group handling
%
% wwUserGroups(Id,Name,Owner,Description)
% wwUserGroupMembers(GroupID,GroupOrUserID)
%=====================================================================================================
%=====================================================================================================
%=====================================================================================================
%    getGroupMembers
%=====================================================================================================
constants
    sql_getGroupMembers : string = "SELECT groupOrUserID FROM wwUserGroupMembers WHERE groupId=?".

clauses
    getGroupMembers(ODBCConnection, GroupID) = MemberList :-
        errorIfGroupNotExist(ODBCConnection, GroupId),
        Stmt = ODBCConnection:execDirect(sql_getGroupMembers, [integer(GroupID)]),
        try
            MemberList =
                [ Member ||
                    Stmt:fetch_nd(),
                    Member = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    setGroupMembers
%=====================================================================================================
constants
    sql_setGroupMembers : string = "INSERT INTO wwUserGroupMembers (groupId,groupOrUserID) VALUES ".
    sql_setGroupMembersSystemVersioned : string = "INSERT INTO wwUserGroupMembers (groupId,groupOrUserID, SysUser) VALUES ".

clauses
    setGroupMembers(ODBCConnection, GroupID, MemberList, CurrentUser) :-
        errorIfGroupNotExist(ODBCConnection, GroupId),
        errorIfCircularReferences(ODBCConnection, GroupId, MemberList),
        errorIfUserDoesNotExist(ODBCConnection, MemberList, GroupID),
        OldMemberList = getGroupMembers(ODBCConnection, GroupId),
        ODBCConnection:execCommand(sql_deleteGroupWithMembers, [integer(GroupID)]),
        if MemberList >< [] then
            SQLServerType = getServerType(ODBCConnection),
            if SQLServerType = ms_sql and dataSources::isSysUserExists(ODBCConnection, "wwUserGroupMembers") then
                GroupMemberPairList =
                    [ integer(X) ||
                        Member in MemberList,
                        (X = GroupID or X = Member or X = CurrentUser)
                    ]
            else
                GroupMemberPairList =
                    [ integer(X) ||
                        Member in MemberList,
                        (X = GroupID or X = Member)
                    ]
            end if,
            insertGroupMembersToDB(ODBCConnection, SQLServerType, GroupMemberPairList)
        end if,
        % Symmetric difference. Choosing one direction by comparing lengths missed every user on the
        % other side of the change: swapping one member for another leaves the lengths equal, so the
        % removed user was never notified and kept whatever the group granted them.
        UsersAddedOrDeleted =
            list::removeDuplicates(list::append(list::difference(OldMemberList, MemberList), list::difference(MemberList, OldMemberList))),
        foreach User in UsersAddedOrDeleted do
            notifyUserAnyUpdate(ODBCConnection, User)
        end foreach,
        notifyUserGroupUpdate(ODBCConnection, GroupID).

class predicates
    insertGroupMembersToDB : (odbcConnection ODBCConnection, sqlServerType SQLServerType, value* Insert).
clauses
    insertGroupMembersToDB(_ODBCConnection, _SQLServerType, []) :-
        !.
    insertGroupMembersToDB(ODBCConnection, SQLServerType, GroupMemberPairList) :-
        if SQLServerType = ms_sql and dataSources::isSysUserExists(ODBCConnection, "wwUserGroupMembers") then
            list::split(3000, GroupMemberPairList, Insert, Rest),
            AddStr = tools::getNCopiesSeparatedWithComma(list::length(Insert) div 3, "(?,?,?)"),
            ODBCConnection:execCommand(string::concat(sql_setGroupMembersSystemVersioned, AddStr), Insert)
        elseif SQLServerType <> oracle then
            % MS-SQL without SysUser, and PostgreSQL: multi-row VALUES
            list::split(2000, GroupMemberPairList, Insert, Rest),
            AddStr = tools::getNCopiesSeparatedWithComma(list::length(Insert) div 2, "(?,?)"),
            ODBCConnection:execCommand(string::concat(sql_setGroupMembers, AddStr), Insert)
        else
            list::split(2000, GroupMemberPairList, Insert, Rest),
            AddStr =
                tools::getNCopiesSeparatedWithStr(list::length(Insert) div 2, " INTO wwUserGroupMembers (groupId,groupOrUserID) VALUES (?,?)", " "),
            ODBCConnection:execCommand(string::concat("INSERT ALL", AddStr, "SELECT * from dual"), Insert)
        end if,
        insertGroupMembersToDB(ODBCConnection, SQLServerType, Rest).

%=====================================================================================================
%    errorIfUserDoesNotExist
%=====================================================================================================
constants
    sql_GetUserCount : string = "SELECT COUNT(*) FROM wwUsers WHERE isActive = 1 and userId in (%s)".

predicates
    errorIfUserDoesNotExist : (odbcConnection, integer* MemberList, integer GroupID).
clauses
    errorIfUserDoesNotExist(ODBCConnection, MemberList, GroupID) :-
        UserIDList =
            [ toString(UserID) ||
                UserID in MemberList,
                UserID > 0
            ],
        Len = list::length(UserIDList),
        if Len > 0 then
            Users = string::concatWithDelimiter(UserIDList, ","),
            SQL = string::format(sql_GetUserCount, Users),
            Stmt = ODBCConnection:execDirect(SQL),
            try
                Stmt:bindCol_integer(1),
                if Stmt:fetch() and N = Stmt:getColumnValue_integer(1) and N = Len then
                else
                    GroupName = getGroupName(ODBCConnection, GroupID),
                    serviceException::frontendError("Not all users exist in group: ", GroupName)
                end if
            finally
                Stmt:free()
            end try
        end if.

%=====================================================================================================
%    deleteGroupWithMembers
%=====================================================================================================
constants
    sql_deleteGroupWithMembers : string = "DELETE FROM wwUserGroupMembers WHERE groupId=?".

predicates
    deleteGroupWithMembers : (odbcConnection, integer GroupId).
clauses
    deleteGroupWithMembers(ODBCConnection, GroupId) :-
        ODBCConnection:execCommand(sql_deleteGroupWithMembers, [integer(GroupID)]),
        notifyUserGroupDelete(ODBCConnection, GroupID).

%=====================================================================================================
%    errorIfCircularReferences
%=====================================================================================================
predicates
    errorIfCircularReferences : (odbcConnection, integer GroupId, integer* MemberList).
clauses
    errorIfCircularReferences(_, _, MemberList) :-
        % If group do not contain groups, there are no circular references!
        if X in MemberList and X < 0 then
            fail
        else
            succeed
        end if,
        !.

    errorIfCircularReferences(ODBCConnection, GroupId, MemberList) :-
        GroupMemberMap = getGroupMemberMap(ODBCConnection),
        errorIfCircularReferences1(GroupId, MemberList, GroupMemberMap).

class predicates
    errorIfCircularReferences1 : (integer GroupId, integer* MemberList, mapM{integer Group, integer* Members}).
clauses
    errorIfCircularReferences1(_, [], _).

    errorIfCircularReferences1(GroupId, [H | T], GroupMemberMap) :-
        if H < 0 then
            if H = -GroupId then
                serviceException::userError("Circular group references are not allowed")
            end if,
            if NewMemberListToCheck = GroupMemberMap:tryGet(-H) then
                errorIfCircularReferences1(GroupId, NewMemberListToCheck, GroupMemberMap)
            else
                errorIfCircularReferences1(GroupId, T, GroupMemberMap)
            end if
        end if,
        errorIfCircularReferences1(GroupId, T, GroupMemberMap).

constants
    sql_getAllGroupMembers : string = "SELECT groupId,groupOrUserID FROM wwUserGroupMembers".

clauses
    getGroupMemberMap(ODBCConnection) = GroupMemberMap :-
        Stmt = ODBCConnection:execDirect(sql_getAllGroupMembers),
        try
            GroupMemberMap = mapM_redBlack::new(),
            foreach Stmt:fetch_nd() do
                Group = Stmt:getColumnValue_integer(1),
                Member = Stmt:getColumnValue_integer(2),
                if OldMemberList = GroupMemberMap:tryGet(Group) then
                    GroupMemberMap:set(Group, [Member | OldMemberList])
                else
                    GroupMemberMap:set(Group, [Member])
                end if
            end foreach
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    getGroupName
%=====================================================================================================
constants
    sql_addUserToGroupEveryone : string = "INSERT INTO wwUserGroupMembers (groupId,groupOrUserID) VALUES (?,?)".
    sql_addUserToGroupEveryoneSystemVersioned : string = "INSERT INTO wwUserGroupMembers (groupId,groupOrUserID,SysUser) VALUES (?,?,?)".

class predicates
    addUserToGroupEveryone : (odbcConnection ODBCConnection, integer UserID, integer CurrentUser).
clauses
    addUserToGroupEveryone(ODBCConnection, UserID, CurrentUser) :-
        if dataSources::isSysUserExists(ODBCConnection, "wwUserGroupMembers") then
            ODBCConnection:execCommand(sql_addUserToGroupEveryoneSystemVersioned, [integer(group_everyone), integer(UserID), integer(CurrentUser)])
        else
            ODBCConnection:execCommand(sql_addUserToGroupEveryone, [integer(group_everyone), integer(UserID)])
        end if.

%=====================================================================================================
%    getGroupName
%=====================================================================================================
constants
    sql_getGroupName : string = "SELECT name FROM wwUserGroups WHERE id=?".

clauses
    getGroupName(ODBCConnection, GroupID) = GroupName :-
        Stmt = ODBCConnection:execDirect(sql_getGroupName, [integer(GroupID)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 1024)
            end if,
            if not(Stmt:fetch()) then
                serviceException::userErrorf("Group ID=% not found", GroupID)
            end if,
            GroupName = Stmt:getColumnValue_string(1)
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    getGroupId
%=====================================================================================================
constants
    sql_getGroupId : string = "SELECT id FROM wwUserGroups WHERE name=?".

clauses
    getGroupId(ODBCConnection, GroupName) = GroupId :-
        Stmt = ODBCConnection:execDirect(sql_getGroupId, [string(GroupName)]),
        try
            if not(Stmt:fetch()) then
                serviceException::userErrorf("Group Name='%' not found", GroupName)
            end if,
            GroupId = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    deleteGroup
%=====================================================================================================
constants
    sql_deleteGroup : string = "DELETE FROM wwUserGroups WHERE id=?".

clauses
    deleteGroup(ODBCConnection, GroupID, CheckUssagebeforeDelete) :-
        if GroupID < firstuserdefgroup then
            serviceException::userErrorf("Predefined groups cannot be deleted")
        end if,
        errorIfGroupNotExist(ODBCConnection, GroupId),
        GroupNameList = getGroupListWithGroupReferences(ODBCConnection, GroupID),
        if list::length(GroupNameList) > 0 then
            serviceException::userErrorf("Error Group member of the Group(s): %", toString(GroupNameList))
        end if,
        notifyUserGroupBeforeDelete(ODBCConnection, GroupID),
        if CheckUssagebeforeDelete = false then
            deleteGroupWithMembers(ODBCConnection, GroupId),
            deleteMemberFromAllGroups(ODBCConnection, -GroupID)
        end if,
        ODBCConnection:execCommand(sql_deleteGroup, [integer(GroupID)]),
        notifyUserGroupDelete(ODBCConnection, GroupID).

constants
    sql_errorIfGroupNotExist : string = "SELECT id FROM wwUserGroups WHERE id=?".

class predicates
    errorIfGroupNotExist : (odbcConnection, integer GroupId).
clauses
    errorIfGroupNotExist(ODBCConnection, GroupId) :-
        Stmt = ODBCConnection:execDirect(sql_errorIfGroupNotExist, [integer(GroupId)]),
        try
            if not(Stmt:fetch()) then
                serviceException::userErrorf("Group Id=% not found", GroupId)
            end if
        finally
            Stmt:free()
        end try.

constants
    sql_getGroupListWithGroupReferences = @"SELECT wwUserGroups.name
                FROM wwUserGroups,wwUserGroupMembers
                WHERE wwUserGroups.id=wwUserGroupMembers.groupId and wwUserGroupMembers.groupOrUserID=?".

class predicates
    getGroupListWithGroupReferences : (odbcConnection, integer GroupId) -> string* GroupNameList.
clauses
    getGroupListWithGroupReferences(ODBCConnection, GroupID) = List :-
        Stmt = ODBCConnection:execDirect(sql_getGroupListWithGroupReferences, [integer(-GroupID)]),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 1024)
            end if,
            List =
                [ GroupName ||
                    Stmt:fetch_nd(),
                    GroupName = Stmt:getColumnValue_string(1)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    createGroup
%=====================================================================================================
constants
    sql_createGroup : string = "INSERT INTO wwUserGroups (name,owner,description) VALUES(?,?,?) ".
    sql_createGroupSystemVersioned : string = "INSERT INTO wwUserGroups (name,owner,description,SysUser) VALUES(?,?,?,?) ".

clauses
    createGroup(ODBCConnection, GroupName, Owner, Description, CurrentUser) = GroupID :-
        checkNameLength(GroupName),
        checkDescription(Description),
        DescriptionNorm = if getServerType(ODBCConnection) <> oracle then Description elseif Description = "" then " " else Description end if,
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwUserGroups") then
                ODBCConnection:execCommand(sql_createGroupSystemVersioned,
                    [string(GroupName), integer(Owner), string(DescriptionNorm), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_createGroup, [string(GroupName), integer(Owner), string(DescriptionNorm)])
            end if,
            GroupID = getGroupId(ODBCConnection, GroupName)
        catch _ do
            serviceException::userError("Group Name exist already")
        end try,
        notifyUserGroupCreate(ODBCConnection, GroupID).

%=====================================================================================================
%    updateGroup
%=====================================================================================================
constants
    sql_updateGroup : string = "UPDATE wwUserGroups SET name=?,owner=?,description=? WHERE id=?".
    sql_updateGroupSystemVersioned : string = "UPDATE wwUserGroups SET name=?,owner=?,description=?,SysUser=? WHERE id=?".

clauses
    updateGroup(ODBCConnection, GroupID, NewGroupName, NewOwner, NewDescription, CurrentUser) :-
        checkNameLength(NewGroupName),
        checkDescription(NewDescription),
        DescriptionNorm =
            if getServerType(ODBCConnection) <> oracle then NewDescription elseif NewDescription = "" then " " else NewDescription end if,
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwUserGroups") then
                ODBCConnection:execCommand(sql_updateGroupSystemVersioned,
                    [string(NewGroupName), integer(NewOwner), string(DescriptionNorm), integer(CurrentUser), integer(GroupID)])
            else
                ODBCConnection:execCommand(sql_updateGroup, [string(NewGroupName), integer(NewOwner), string(DescriptionNorm), integer(GroupID)])
            end if
        catch _ do
            serviceException::userError("Group Name exist already")
        end try.

%=====================================================================================================
%    deleteMemberFromAllGroups
%=====================================================================================================
constants
    sql_deleteMemberFromAllGroups : string = "DELETE FROM wwUserGroupMembers WHERE groupOrUserID=?".

predicates
    deleteMemberFromAllGroups : (odbcConnection ODBCConnection, integer GroupOrUser).
clauses
    deleteMemberFromAllGroups(ODBCConnection, GroupOrUser) :-
        ODBCConnection:execCommand(sql_deleteMemberFromAllGroups, [integer(GroupOrUser)]),
        notifyUserGroupsUpdate(ODBCConnection).

%=====================================================================================================
%    setGroupsForUser
%=====================================================================================================
clauses
    setGroupsForUser(ODBCConnection, User, GroupList, CurrentUser) :-
        deleteMemberFromAllGroups(ODBCConnection, User),
        if GroupList >< [] then
            SQLServerType = getServerType(ODBCConnection),
            if SQLServerType = ms_sql and dataSources::isSysUserExists(ODBCConnection, "wwUserGroupMembers") then
                GroupMemberPairList =
                    [ integer(X) ||
                        Group in GroupList,
                        (X = Group or X = User or X = CurrentUser)
                    ]
            else
                GroupMemberPairList =
                    [ integer(X) ||
                        Group in GroupList,
                        (X = Group or X = User)
                    ]
            end if,
            if SQLServerType = ms_sql and dataSources::isSysUserExists(ODBCConnection, "wwUserGroupMembers") then
                AddStr = tools::getNCopiesSeparatedWithComma(list::length(GroupList), "(?,?,?)"),
                ODBCConnection:execCommand(string::concat(sql_setGroupMembersSystemVersioned, AddStr), GroupMemberPairList)
            elseif SQLServerType <> oracle then
                % MS-SQL without SysUser, and PostgreSQL: multi-row VALUES
                AddStr = tools::getNCopiesSeparatedWithComma(list::length(GroupList), "(?,?)"),
                ODBCConnection:execCommand(string::concat(sql_setGroupMembers, AddStr), GroupMemberPairList)
            else
                AddStr =
                    tools::getNCopiesSeparatedWithStr(list::length(GroupList), " INTO wwUserGroupMembers (groupId,groupOrUserID) VALUES (?,?)", " "),
                ODBCConnection:execCommand(string::concat("INSERT ALL", AddStr, "\nSELECT * from dual"), GroupMemberPairList)
            end if
        end if,
        foreach Group in GroupList do
            notifyUserGroupUpdate(ODBCConnection, Group)
        end foreach.

%=====================================================================================================
%    getGroupsWhereMemberBelongsDirectly
%=====================================================================================================
constants
    sql_lookupGroupForUser : string = "SELECT groupId FROM wwUserGroupMembers WHERE groupOrUserID=?".

clauses
    getGroupsWhereMemberBelongsDirectly(ODBCConnection, User) = GroupList :-
        if GroupList = userBelongsToGroupsDirectlyCache:tryGet(User) then
        else
            Stmt = ODBCConnection:execDirect(sql_lookupGroupForUser, [integer(User)]),
            try
                GroupList =
                    [ Group ||
                        Stmt:fetch_nd(),
                        Group = Stmt:getColumnValue_integer(1)
                    ],
                userBelongsToGroupsDirectlyCache:set(User, GroupList)
            finally
                Stmt:free()
            end try
        end if.

%=====================================================================================================
%    getGroupsWhereMemberBelongs
%=====================================================================================================
constants
    sql_RecursiveLookupGroupForUser : string = "SELECT groupId FROM wwUserGroupMembers WHERE groupOrUserID IN (%)".

clauses
    getGroupsWhereMemberBelongs(ODBCConnection, User) = GroupList :-
        if GroupList = userBelongsToGroupsCache:tryGet(User) then
        else
            InitialGroupList = getGroupsWhereMemberBelongsDirectly(ODBCConnection, User),
            GroupList = recursiveFindGroups(ODBCConnection, [], InitialGroupList),
            userBelongsToGroupsCache:set(User, GroupList)
        end if.

class predicates
    recursiveFindGroups : (odbcConnection ODBCConnection, integer* VisitedGroupList, integer* NewGroupList) -> integer* GroupList.
clauses
    recursiveFindGroups(_, _, []) = [] :-
        !.

    recursiveFindGroups(ODBCConnection, OldVisited, New) = Result :-
        QuestionmarkListNew = tools::getNQuestionMarks(list::length(New)),
        Visited = list::append(New, OldVisited),
        PositiveNew = [ integer(-X) || X in New ],
        Stmt = ODBCConnection:execDirect(string::format(sql_RecursiveLookupGroupForUser, QuestionmarkListNew), PositiveNew),
        try
            FoundFromNew =
                [ NewGroup ||
                    Stmt:fetch_nd(),
                    NewGroup = Stmt:getColumnValue_integer(1),
                    not(NewGroup in Visited)
                ]
        finally
            Stmt:free()
        end try,
        if FoundFromNew = [] then
            Result = Visited
        else
            Result = recursiveFindGroups(ODBCConnection, Visited, FoundFromNew)
        end if.

%=====================================================================================================
%    lookupGroupNames
%=====================================================================================================
constants
    sql_lookupGroupNames : string = "SELECT id,name FROM wwUserGroups where id IN (%) ORDER BY name".

clauses
    lookupGroupNames(_, []) = [] :-
        !.

    lookupGroupNames(ODBCConnection, GroupList) = List :-
        SQLINPUTLIST = [ integer(User) || User in GroupList ],
        QuestionmarkList = tools::getNQuestionMarks(list::length(SQLINPUTLIST)),
        Stmt = ODBCConnection:execDirect(string::format(sql_lookupGroupNames, QuestionmarkList), SQLINPUTLIST),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024)
            end if,
            List =
                [ tuple(Id, Name) ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    getAllGroupsWithNames
%=====================================================================================================
constants
    sql_GetAllGroupsWithNames : string = "SELECT id,name FROM wwUserGroups ORDER BY name".

clauses
    getAllGroupsWithNames(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_GetAllGroupsWithNames),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024)
            end if,
            List =
                [ tuple(Id, Name) ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    getAllGroups
%=====================================================================================================
constants
    sql_GetAllGroups : string = "SELECT id FROM wwUserGroups".

clauses
    getAllGroups(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_GetAllGroups),
        try
            List =
                [ Id ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%    getAllGroupsForEditing
%=====================================================================================================
constants
    sql_getAllGroupsForEditing : string = "SELECT id,name,owner,description FROM wwUserGroups ORDER BY name".

clauses
    getAllGroupsForEditing(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_getAllGroupsForEditing),
        try
            if oracle = getServerType(ODBCConnection) then
                Stmt:bindCol_string(2, 1024),
                Stmt:bindCol_string(4, 102400)
            end if,
            List =
                [ tuple(Id, Name, Owner, Description) ||
                    Stmt:fetch_nd(),
                    Id = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2),
                    Owner = Stmt:getColumnValue_integer(3),
                    Description = Stmt:getColumnValue_string(4)
                ]
        finally
            Stmt:free()
        end try.

%=====================================================================================================
%=====================================================================================================
%          UTILITY Predicates
%=====================================================================================================
%=====================================================================================================
%=====================================================================================================
% checkUserExist
%=====================================================================================================
constants
    sql_CheckUserIDExist : string = "SELECT userId FROM wwUsers WHERE userId=?".

class predicates
    checkUserExist : (odbcconnection, integer UserID).
clauses
    checkUserExist(ODBCConnection, UserID) :-
        Stmt = ODBCConnection:execDirect(sql_CheckUserIDExist, [integer(UserID)]),
        try
            if not(Stmt:fetch()) then
                raise_ErrorUnknownUserID(UserID)
            end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% validateUserPassWord
%=====================================================================================================
constants
    sql_GetPasswordFromUserID : string = @"SELECT password FROM wwUsers WHERE userId=?".

predicates
    validateUserPassWord : (odbcconnection, integer UserID, string PassWord).
clauses
    validateUserPassWord(ODBCConnection, UserID, PassWord) :-
        EncryptionAlgorithm = getEncryptionAlgorithmForUser(ODBCConnection, UserID),
        if EncryptionAlgorithm = userStoreSupport::pbkdf2 then
            PasswordHash = getPassword(ODBCConnection, UserID, EncryptionAlgorithm, false),
            if not(passwordValidation::password_validate(PassWord, PasswordHash)) then
                serviceException::userError("Wrong password")
            end if
        else
            PasswordStored = getPassword(ODBCConnection, UserID, EncryptionAlgorithm),
            if PassWord <> PasswordStored then
                serviceException::userError("Wrong password")
            end if
        end if.

clauses
    getPassword(ODBCConnection, UserID, EncryptionAlg, Decrypt) = Password :-
        Stmt = ODBCConnection:execDirect(sql_GetPasswordFromUserID, [integer(UserID)]),
        try
            if dbManagement::getServerType(ODBCConnection) = dbmanagement::oracle then
                Stmt:bindCol_string(1, 2048)
            end if,
            if not(Stmt:fetch()) then
                raise_ErrorUnknownUserID(UserID)
            end if,
            EncryptedPassword = Stmt:getColumnValue_string(1)
        finally
            Stmt:free()
        end try,
        Password = if Decrypt = true then decryptPassword(EncryptedPassword, EncryptionAlg) else EncryptedPassword end if.

constants
    sql_GetEncryptionAlg : string = @"SELECT algorithm FROM wwUsers WHERE userId=?".

clauses
    getEncryptionAlgorithmForUser(ODBCConnection, UserID) = EncryptionAlgoritm :-
        Stmt = ODBCConnection:execDirect(sql_GetEncryptionAlg, [integer(UserID)]),
        try
            if not(Stmt:fetch()) then
                raise_ErrorUnknownUserID(UserID)
            end if,
            EncryptionAlgoritm = Stmt:getColumnValue_integer(1)
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Pre user creation checks
%=====================================================================================================
predicates
    errorIfLoweredMailExists : (odbcConnection, string EMail).

class predicates
    errorIfDisplayNameExists : (odbcConnection, string DisplayName).
    errorIfLoweredLoginExists : (odbcConnection, string Login).
    checkValueExists : (odbcConnection, string SQL, string ParamValue) determ.
    getIdByDisplayName : (odbcConnection, string DisplayName) -> integer ID.
    getIdByLoweredLogin : (odbcConnection, string Login) -> integer ID.
    getIdByEmail : (odbcConnection, string Email) -> integer ID.
    getRecordId : (odbcConnection, string SQL, string ParamValue) -> integer ID.

constants
    sql_DisplayNameExistsMSSQL : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE displayName=?) THEN 1 ELSE 0 END".
    sql_DisplayNameExistsOracle : string = "select count(*) from dual where exists (SELECT * FROM wwUsers where displayName=?)".
    sql_LoginExistsMSSQL : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE loweredLogin=?) THEN 1 ELSE 0 END".
    sql_LoginExistsOracle : string = "SELECT count(*) from dual where EXISTS(SELECT * FROM wwUsers WHERE loweredLogin=?)".
    sql_EmailExistsMSSQL : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE loweredEmail=?) THEN 1 ELSE 0 END".
    sql_EmailExistsOracle : string = "SELECT count(*) from dual where EXISTS(SELECT * FROM wwUsers WHERE loweredEmail=?)".
    % PostgreSQL: CASE with 1/0 gives an integer column (count(*) would be bigint, which checkValueExists does not match)
    sql_DisplayNameExistsPostgreSql : string = "SELECT CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE displayName=?) THEN 1 ELSE 0 END".
    sql_LoginExistsPostgreSql : string = "SELECT CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE loweredLogin=?) THEN 1 ELSE 0 END".
    sql_EmailExistsPostgreSql : string = "SELECT CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE loweredEmail=?) THEN 1 ELSE 0 END".

constants
    sql_GetUserIdByDisplayName : string = "SELECT userId FROM wwUsers WHERE displayName=? and isActive=0".
    sql_GetUserIdByLogin : string = "SELECT userId FROM wwUsers WHERE loweredLogin=? and isActive=0".
    sql_GetUserIdByEmail : string = "SELECT userId FROM wwUsers WHERE loweredEmail=? and isActive=0".

class predicates
    getDeactivatedUserId : (odbcConnection, string DisplayName, string Login, string Email, boolean CheckDisplayName) -> integer UserId determ.
clauses
    getDeactivatedUserId(ODBCConnection, DisplayName, Login, Email, CheckDisplayName) = ID :-
        if ID1 = getIdByLoweredLogin(ODBCConnection, Login) and ID1 <> -1 then
            ID = ID1
        elseif CheckDisplayName = true and ID2 = getIdByDisplayName(ODBCConnection, DisplayName) and ID2 <> -1 then
            ID = ID2
        elseif ID3 = getIdByEmail(ODBCConnection, Email) and ID3 <> -1 then
            ID = ID3
        else
            fail
        end if.

clauses
    checkValueExists(ODBCConnection, SQL, ParamValue) :-
        Stmt = ODBCConnection:execDirect(SQL, [string(ParamValue)]),
        try
            Stmt:fetch(),
            integer(1) = Stmt:getColumnValue(1)
        finally
            Stmt:free()
        end try.

    errorIfDisplayNameExists(ODBCConnection, DisplayName) :-
        SQL =
            if dbManagement::getServerType(ODBCConnection) = postgreSql then
                sql_DisplayNameExistsPostgreSql
            else
                onsqltyp(sql_DisplayNameExistsMSSQL, sql_DisplayNameExistsOracle)
            end if,
        if checkValueExists(ODBCConnection, SQL, DisplayName) then
            serviceException::userErrorF("User with name '%' already exists.", DisplayName)
        end if.

    errorIfLoweredLoginExists(ODBCConnection, LoweredLogin) :-
        SQL =
            if dbManagement::getServerType(ODBCConnection) = postgreSql then
                sql_LoginExistsPostgreSql
            else
                onsqltyp(sql_LoginExistsMSSQL, sql_LoginExistsOracle)
            end if,
        if checkValueExists(ODBCConnection, SQL, LoweredLogin) then
            serviceException::userError("User with the same Email already exists")
        end if.

    errorIfLoweredMailExists(ODBCConnection, LoweredEMail) :-
        SQL =
            if dbManagement::getServerType(ODBCConnection) = postgreSql then
                sql_EmailExistsPostgreSql
            else
                onsqltyp(sql_EMailExistsMSSQL, sql_EMailExistsOracle)
            end if,
        if requiresUniqueEmail = true and checkValueExists(ODBCConnection, SQL, LoweredEMail) then
            serviceException::userError("eMail exist already")
        end if.

    getIdByDisplayName(ODBCConnection, DisplayName) = getRecordId(ODBCConnection, sql_GetUserIdByDisplayName, DisplayName).
    getIdByLoweredLogin(ODBCConnection, LoweredLogin) = getRecordId(ODBCConnection, sql_GetUserIdByLogin, LoweredLogin).
    getIdByEmail(ODBCConnection, LoweredEMail) = getRecordId(ODBCConnection, sql_GetUserIdByEmail, LoweredEMail).

    getRecordId(ODBCCOnnection, SQL, ParamValue) = ID :-
        Stmt = ODBCConnection:execDirect(SQL, [string(ParamValue)]),
        try
            ID = if Stmt:fetch() then Stmt:getColumnValue_integer(1) else -1 end if
        finally
            Stmt:free()
        end try.

%=====================================================================================================
% Workaround for missing Boolean type in ODBC layer
%=====================================================================================================
class predicates
    odbc_bool2int : (boolean) -> core::value Integer.
    odbc_int2bool : (integer) -> boolean.

clauses
    odbc_bool2int(true) = integer(1).

    odbc_bool2int(false) = integer(0).

    odbc_int2bool(1) = true :-
        !.

    odbc_int2bool(0) = false :-
        !.

    odbc_int2bool(_) = _ :-
        serviceException::internalError().

%=====================================================================================================
% Error reporting in this module
%=====================================================================================================
class predicates
    raise_ErrorUnknownUserID : (integer UserID) erroneous.
clauses
    raise_ErrorUnknownUserID(UserID) :-
        serviceException::userErrorf(string::format("User ID=% not found", UserID)).

%=====================================================================================================
% Check that name not too long for the DB
%=====================================================================================================
constants
    maxNameLength = 100.

class predicates
    checkNameLength : (string Name).
clauses
    checkNameLength(Name) :-
        if Name = "" then
            serviceException::userError("Name cannot be empty")
        end if,
        if string::length(Name) > maxNameLength then
            serviceException::userErrorf("Too long=\"%\", Max=%", Name, maxNameLength)
        end if.

%=====================================================================================================
% Check Password requirements
%=====================================================================================================
class predicates
    checkPasswordRequirements : (string Name).
clauses
    checkPasswordRequirements(Name) :-
        checkPasswordNameLength(Name),
        checkIfPasswordHasMixedLetterCase(Name),
        checkIfPasswordHasNumbersAndLetters(Name).

%=====================================================================================================
% Check that password not too short for the password, not too long for the DB
%=====================================================================================================
class predicates
    checkPasswordNameLength : (string Name).
clauses
    checkPasswordNameLength(Name) :-
        if Name = "" then
            serviceException::userError("Name cannot be empty")
        end if,
        MinLength = appsettings::getKeyValue("Authentication/PWMinLength"),
        if string::length(Name) < toTerm(MinLength) then
            serviceexception::userErrorf("Password length is shorter than required. It should be at least % characters", MinLength)
        end if,
        if string::length(Name) > maxNameLength then
            serviceException::userErrorf("Too long=\"%\", Max=%", Name, maxNameLength)
        end if.

%=====================================================================================================
% Check if password has mixed Letter Case
%=====================================================================================================
class predicates
    checkIfPasswordHasMixedLetterCase : (string Name).
clauses
    checkIfPasswordHasMixedLetterCase(Name) :-
        MustHaveMixedLetterCase = toTerm(appsettings::getKeyValue("Authentication/PWMustHaveMixedLetterCase")),
        if MustHaveMixedLetterCase = true then
            if not(regex::search(@"(?=.*[a-z])(?=.*[A-Z])\w+", Name, _, _)) then
                serviceexception::userError("Password must have mixed letter case")
            end if
        end if.

%=====================================================================================================
% Check if password has numbers and letters
%=====================================================================================================
class predicates
    checkIfPasswordHasNumbersAndLetters : (string Name).
clauses
    checkIfPasswordHasNumbersAndLetters(Name) :-
        MustHaveNumbersAndLetters = toTerm(appsettings::getKeyValue("Authentication/PWMustHaveNumbersAndLetters")),
        if MustHaveNumbersAndLetters = true then
            if not(regex::search(@"\S*(\S*([a-zA-Z]\S*[0-9])|([0-9]\S*[a-zA-Z]))\S*", Name, _, _)) then
                serviceexception::userError("Password must have numbers and letters")
            end if
        end if.

constants
    maxDescriptionLength = 255.

class predicates
    checkDescription : (string Description).
clauses
    checkDescription(Description) :-
        if string::length(Description) > maxDescriptionLength then
            serviceException::userError("Description too long")
        end if.

clauses
    setServiceURL(ServiceURL) :-
        service_url := ServiceURL.

clauses
    getServiceURL() = service_url.

%=====================================================================================================
% Test email sending
%=====================================================================================================
clauses
    testSendEmail(ODBCConnection, UserID, MailServer, ReplyEmail, Authenticate, UserName, Password, SMTPPort) :-
        try
            Map = mapM_redBlack{string, string}::new(),
            User = getUserById(ODBCConnection, UserID),
            mailSupport::sendEmailMessage(testEmail, [User:eMail], [], ReplyEmail, MailServer, Authenticate, UserName, Password, SMTPPort, "Test",
                Map)
        catch TraceId do
            exception::continue_unknown(TraceId)
        end try.

clauses
    tryGetOpenIDConfig() = _ :-
        fail.

%=====================================================================================================
% Import/Export
%=====================================================================================================
clauses
    import(ODBCConnection, ObjectsToImport, Override, CurrentUser) = Messages :-
        Messages = setM_redBlack::new(),
        GroupsWithNames = getAllGroupsWithNames(ODBCConnection),
        ExistingUserID = if CurrentUser = userStore::systemUser then userStore::user_administrator else CurrentUser end if,
        IsGroupFullyProcessed = varM_boolean::new(true),
        foreach json::o(GroupObj) in ObjectsToImport do
            IsGroupFullyProcessed:setTrue,
            GroupName = GroupObj:get_string("name"),
            if tuple(GroupID, GroupName) = list::tryGetMemberEq({ (Test, Elem) :- Elem = tuple(_, Test) }, GroupName, GroupsWithNames) then
                if true = Override then
                    try
                        updateGroup(ODBCConnection, GroupID, GroupName,
                            tryGetUserByLogin(ODBCConnection, GroupObj:get_string("owner")) otherwise ExistingUserID,
                            GroupObj:get_string("description"), ExistingUserID),
                        IsGroupFullyProcessed:setFalse
                    catch Tr1 do
                        Messages:insert(
                            tuple(true, string::format("Failed to update user group: % %", GroupName, exceptionDump::dumpUserMsgToString(Tr1))))
                    end try
                else
                    Messages:insert(tuple(false, string::format("The group % already exists", GroupName)))
                end if
            else
                try
                    GroupID =
                        createGroup(ODBCConnection, GroupName,
                            tryGetUserByLogin(ODBCConnection, GroupObj:get_string("owner")) otherwise ExistingUserID,
                            GroupObj:get_string("description"), ExistingUserID),
                    IsGroupFullyProcessed:setFalse
                catch Tr1 do
                    GroupID = -1,
                    Messages:insert(
                        tuple(true, string::format("Failed to create user group: % %", GroupName, exceptionDump::dumpUserMsgToString(Tr1))))
                end try
            end if,
            if IsGroupFullyProcessed:isFalse then
                OldGroupMembers = getGroupMembers(ODBCConnection, GroupID),
                NewGroupMembers = setM_redBlack::new(OldGroupMembers),
                Users = GroupObj:get_array("users"),
                foreach json::o(UserObj) in Users do
                    Login = UserObj:get_string("login"),
                    DisplayName = UserObj:get_string("displayName"),
                    EMail = UserObj:get_string("email"),
                    IsActive = UserObj:get_boolean("isActive"),
                    IsLockedOut = UserObj:get_boolean("isLockedOut"),
                    %Picture = UserObj:get_string("picture"),
                    Algorithm = UserObj:get_integer("algorithm"),
                    Password = UserObj:get_string("password"),
                    DecryptedPassord = decryptPassword(Password, Algorithm),
                    if UserID = tryGetUserByLogin(ODBCConnection, Login) then
                        if true = Override then
                            try
                                updateUser(ODBCConnection, CurrentUser, UserID, DisplayName, Login, EMail, DecryptedPassord, false, IsActive,
                                    IsLockedOut, false),
                                NewGroupMembers:insert(UserID)
                            catch Tr do
                                Messages:insert(tuple(true, string::format("Failed to update user % %", Login, exceptionDump::dumpToString(Tr))))
                            end try
                        else
                            Messages:insert(tuple(false, string::format("The user with Login % already exists", Login)))
                        end if
                    else
                        try
                            UserID = createUser(ODBCConnection, CurrentUser, DisplayName, Login, EMail, DecryptedPassord, false, false, true, false),
                            NewGroupMembers:insert(UserID)
                        catch Tr do
                            Messages:insert(tuple(true, string::format("Failed to create user % %", Login, exceptionDump::dumpToString(Tr))))
                        end try
                    end if
                end foreach,
                NewGroupMembersList = list::removeDuplicates(NewGroupMembers:asList),
                setGroupMembers(ODBCConnection, GroupID, NewGroupMembersList, CurrentUser)
            end if
        end foreach.

clauses
    export(ODBCConnection, GroupsToExport) = Data :-
        GroupIDs = [ toTerm(Key) || Key = GroupsToExport:getKey_nd() ],
        UserStore = userStoreSQL::new(ODBCConnection, ""),
        SelectedGroups =
            list::filter(UserStore:getAllGroupsForEditing(ODBCConnection),
                { (Elem) :-
                    Elem = tuple(GroupID, _GroupName, _Owner, _Description),
                    list::isMember(GroupID, GroupIds)
                }),
        Data =
            [ json::o(ExportedGroup) ||
                tuple(GroupID, GroupName, OwnerID, Description) in SelectedGroups,
                ExportedGroup = jsonObject::new(),
                ExportedGroup:set_string("name", GroupName),
                ExportedGroup:set_string("description", Description),
                Owner = UserStore:getUserById(ODBCConnection, OwnerID),
                ExportedGroup:set_string("owner", Owner:login),
                json::a(Members) = GroupsToExport:get(toString(GroupID)),
                ExportedGroup:set_array("users",
                    [ json::o(UserObj) ||
                        json::r(MemberID) in Members,
                        UserID = math::floor(MemberID),
                        UserObj = jsonObject::new(),
                        User = UserStore:getUserById(ODBCConnection, UserID),
                        UserObj:set_string("displayName", User:displayName),
                        UserObj:set_string("login", User:login),
                        UserObj:set_string("email", User:eMail),
                        UserObj:set_boolean("isActive", User:isActive),
                        UserObj:set_boolean("isLockedOut", User:isLockedOut),
                        Algorithm = UserStore:getEncryptionAlgorithmForUser(ODBCConnection, UserID),
                        Password = UserStore:getPassWord(ODBCConnection, UserID, Algorithm, false),
                        UserObj:set_integer("algorithm", Algorithm),
                        UserObj:set_string("password", Password)
                    ])
            ].

end implement userStoreSQL
