% Copyright Prolog Development Center A/S.
%
% @detail
%     UserStoreSQL manage a table of userlogins in the SQL database
% @end

namespace security

implement userStoreMSSQL inherits userStore
    open core

facts
%    beginOfTime : localtimevalue  := uncheckedConvert(localtimevalue,0).

%=====================================================================================================
%    Create a New User
%=====================================================================================================
constants
    sql_CreateUser : string =
@"INSERT INTO wwUsers
            (LoweredLogin,DisplayName,LoweredEmail,Password,IsActive,IsLockedOut,CreateDate)
            VALUES (?,?,?,?,?,?,?)".

clauses
    createUser(ODBCConnection, DisplayName, Login, Email, Password, BaseUrl) = UserID :-
        checkNameLength(DisplayName),
        checkNameLength(Login),
        checkNameLength(Email),
        checkNameLength(Password),
        LoweredLogin = string::toLowerCase(Login),
        LoweredEmail = string::toLowerCase(Email),
        IsLockedOut = false,
        IsActive = true,
        errorIfDisplayNameExists(ODBCConnection, DisplayName),
        errorIfLoweredMailExists(ODBCConnection, LoweredEmail),
        errorIfLoweredLoginExists(ODBCConnection, LoweredLogin),
        PWToStore = encryptPassword(Password),
        CreateDate = uncheckedConvert(localtimevalue, gmttime::getCurrentGmtTimeValue()),
        ODBCConnection:execCommand(sql_CreateUser,
            [
                string(LoweredLogin),
                string(DisplayName),
                string(LoweredEmail),
                string(PWToStore),
                odbc_bool2int(IsActive),
                odbc_bool2int(IsLockedOut),
                localTimeValue(CreateDate)
            ]),
        User = getUserByEMail(ODBCConnection, Email),
        UserID = User:id,
        addUserToGroupEveryone(ODBCConnection, User:id),
        webWorkspace\wSManager::createHomeDirIfNotExist(ODBCConnection, User:id, DisplayName, 0),
        eMailPWResetToUser(ODBCConnection, User, BaseUrl, newuser).

%=====================================================================================================
% updateUser
%=====================================================================================================
constants
    sql_updateUser : string = "UPDATE wwUsers SET DisplayName=?,LoweredLogin=?,LoweredEmail=?,IsActive=?,IsLockedOut=? WHERE UserID=?".

clauses
    updateUser(ODBCConnection, UserID, DisplayName, Login, Email, IsActive, IsLockedout) :-
        OldUser = getUserById(ODBCConnection, UserID),
        checkNameLength(DisplayName),
        checkNameLength(Login),
        checkNameLength(Email),
        LoweredLogin = string::toLowerCase(Login),
        LoweredEmail = string::toLowerCase(Email),
        if OldUser:displayName >< DisplayName then
            errorIfDisplayNameExists(ODBCConnection, DisplayName)
        end if,
        if OldUser:eMail >< LoweredEmail then
            errorIfLoweredMailExists(ODBCConnection, LoweredEmail)
        end if,
        if OldUser:login >< LoweredLogin then
            errorIfLoweredLoginExists(ODBCConnection, LoweredLogin)
        end if,
        ODBCConnection:execCommand(sql_updateUser,
            [string(DisplayName), string(LoweredLogin), string(LoweredEmail), odbc_bool2int(IsActive), odbc_bool2int(IsLockedOut), integer(UserID)]),
        if IsActive = false or IsLockedOut = true then
            userTokenStore::deleteAllTokensForUser(ODBCConnection, UserID)
        end if,
        if OldUser:displayName >< DisplayName then
            webWorkspace\wsmanager::renameHomeDirIfPossible(ODBCConnection, UserID, OldUser:displayName, DisplayName)
        end if.

%=====================================================================================================
% deleteUser
%=====================================================================================================
constants
    sql_DeleteUser : string = "DELETE FROM wwUsers WHERE UserID=?".

clauses
    deleteUser(ODBCConnection, UserID, CurrentUser) :-
        checkUserExist(ODBCConnection, UserID),
        ODBCConnection:execCommand(sql_DeleteUser, [integer(UserID)]),
        userTokenStore::deleteAllTokensForUser(ODBCConnection, UserID),
        webWorkspace\wsmanager::delRecentForUser(ODBCConnection, UserID),
        webWorkspace\wsmanager::delFavoritesForUser(ODBCConnection, UserID),
        webWorkspace\dirmanager::removeAllMemberPermissions(ODBCConnection, UserID),
        permissions::removeUserOrGroup(ODBCConnection, UserID),
        deleteMemberFromAllGroups(ODBCConnection, UserID),
        webWorkspace\wsmanager::delHomeDir(ODBCConnection, UserID, CurrentUser).

/********************************************************************
    tryValidateUser
*********************************************************************/
constants
    sql_tryValidateUser : string = @"SELECT UserID,Password,DisplayName,IsActive,IsLockedOut FROM wwUsers WHERE LoweredLogin=?".

clauses
    tryValidateUser(_Request, ODBCConnection, Login, Password) = tuple(UserID, DisplayName) :-
        GivenPW = encryptPassword(Password),
        Stmt = ODBCConnection:execDirect(sql_tryValidateUser, [string(string::toLowerCase(Login))]),
        Stmt:fetch(),
        PasswordStored = Stmt:getColumnValue_string(2),
        PasswordStored = GivenPW,
        IsActive = odbc_int2bool(Stmt:getColumnValue_integer(4)),
        IsActive = true,
        IsLockedOut = odbc_int2bool(Stmt:getColumnValue_integer(5)),
        IsLockedOut = false,
        UserID = Stmt:getColumnValue_integer(1),
        DisplayName = Stmt:getColumnValue_string(3).

clauses
    tryLogoutUser(_, _) = security\userStore::noAction.

/*************************************************************************
    getUserName, called from dir and ws manager
*************************************************************************/
constants
    sql_GetUserNameByID : string = "SELECT DisplayName FROM wwUsers WHERE UserID=?".

clauses
    getUserName(ODBCConnection, UserID) = UserName :-
        Stmt = ODBCConnection:execDirect(sql_GetUserNameByID, [integer(UserID)]),
        if Stmt:fetch() then
            UserName = Stmt:getColumnValue_string(1)
        else
            UserName = "<deleted user>"
        end if.

/*************************************************************************
    getUserById
*************************************************************************/
constants
    sql_GetUserByID : string = "SELECT %s FROM wwUsers WHERE UserID=?".

clauses
    getUserById(ODBCConnection, UserID) = User :-
        Stmt = ODBCConnection:execDirect(string::format(sql_GetUserByID, commonUserProperties), [integer(UserID)]),
        if not(Stmt:fetch()) then
            raise_ErrorUnknownUserID(UserID)
        end if,
        User = getCommonUserProperties(Stmt).

/*************************************************************************
    GetUserByEmail
*************************************************************************/
constants
    sql_GetUserByEMail : string = "SELECT %s FROM wwUsers WHERE LoweredEMail= ?".

clauses
    getUserByEmail(ODBCConnection, EMail) = User :-
        Stmt = ODBCConnection:execDirect(string::format(sql_GetUserByEMail, commonUserProperties), [string(string::toLowerCase(EMail))]),
        if not(Stmt:fetch()) then
            serviceException::userError("Unknown eMail: ", EMail)
        end if,
        User = getCommonUserProperties(Stmt).

%=====================================================================================================
%    Find a list Users by Name or EMail
%=====================================================================================================
constants
    sql_GetUserByLoginLike : string = "SELECT % FROM wwUsers WHERE LoweredLogin LIKE ?".
    sql_GetUserByEmailLike : string = "SELECT % FROM wwUsers WHERE LoweredEMail LIKE ?".

clauses
    findUsersByLogin(ODBCConnection, LoginToMatch) = findUsersLike(ODBCConnection, sql_GetUserByLoginLike, LoginToMatch).

    findUsersByEMail(ODBCConnection, EMailToMatch) = findUsersLike(ODBCConnection, sql_GetUserByEmailLike, EMailToMatch).

class predicates
    findUsersLike : (odbcConnection, string SqlTemplate, string Criteria) -> user*.
clauses
    findUsersLike(ODBCConnection, SQL, Criteria) = UL :-
        Stmt = ODBCConnection:execDirect(string::format(SQL, commonUserProperties), [string(Criteria)]),
        UL = [ getCommonUserProperties(Stmt) || Stmt:fetch_nd() ].

%=====================================================================================================
%    get all users
%=====================================================================================================
constants
    sql_GetAllUsers : string = "SELECT % FROM wwUsers".
    sql_filterActice = " WHERE IsActive=1".

clauses
    getAllUsers(ODBCConnection, IncludeInactive) = List :-
        SQLString1 = string::format(sql_GetAllUsers, commonUserProperties),
        SQL = if IncludeInactive = true then string::concat(SQLString1, sql_filterActice) else SQLString1 end if,
        Stmt = ODBCConnection:execDirect(SQL),
        List = [ getCommonUserProperties(Stmt) || Stmt:fetch_nd() ].

/*************************************************************************
    getAllUsersWithNames
*************************************************************************/
constants
    sql_getAllUsersWithNames : string = "SELECT UserID,DisplayName FROM wwUsers WHERE IsActive=1".

clauses
    getAllUsersWithNames(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_getAllUsersWithNames),
        List =
            [ tuple(Id, Name) ||
                Stmt:fetch_nd(),
                Id = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2)
            ].

%=====================================================================================================
%    lookupUserNames
%=====================================================================================================
constants
    sql_lookupUserNames : string = "SELECT UserID,DisplayName FROM wwUsers where IsActive=1 AND UserID IN (%) ORDER BY DisplayName".

clauses
    lookupUserNames(_, []) = [] :-
        !.

    lookupUserNames(ODBCConnection, UserList) = List :-
        SQLINPUTLIST = [ integer(User) || User in UserList ],
        QuestionmarkList = getNQuestionMarks(list::length(SQLINPUTLIST)),
        Stmt = ODBCConnection:execDirect(string::format(sql_lookupUserNames, QuestionmarkList), SQLINPUTLIST),
        List =
            [ tuple(Id, Name) ||
                Stmt:fetch_nd(),
                Id = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2)
            ].

%=====================================================================================================
% getCommonUserProperties
%=====================================================================================================
constants
    commonUserProperties : string =
@"UserID,LoweredLogin,LoweredEMail,DisplayName,IsActive,IsLockedOut,
            CreateDate,LastLoginDate,LastPasswordChangeDate,LastLockoutDate".

class predicates
    getCommonUserProperties : (odbcStatement Stmt) -> user.
clauses
    getCommonUserProperties(Stmt) = User :-
        User = user::new(),
        User:id := Stmt:getColumnValue_integer(1),
        User:login := Stmt:getColumnValue_string(2),
        User:eMail := Stmt:getColumnValue_string(3),
        User:displayName := Stmt:getColumnValue_string(4),
        User:isActive := odbc_int2bool(Stmt:getColumnValue_integer(5)),
        User:isLockedOut := odbc_int2bool(Stmt:getColumnValue_integer(6)),
        User:creationDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 7, 0)),
        User:lastLoginDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 8, 0)),
        User:lastPasswordChangeDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 9, 0)),
        User:lastLockoutDate := convert(gmtTimeValue, getColumnValue_localTimeValue_default(Stmt, 10, 0)).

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
    sql_ChangePassword : string = "UPDATE wwUsers SET Password=?, LastPasswordChangeDate=?,FailedPasswordAttemptCount=0 WHERE UserID=?".

clauses
    changePassword(ODBCConnection, UserID, OldPassword, NewPassword) :-
        validateUserPassWord(ODBCConnection, UserID, OldPassword),
        NewEnCrypted = encryptPassword(NewPassword),
        checkDescription(NewEnCrypted),
        Now = time::now():getTime(),
        ODBCConnection:execCommand(sql_ChangePassword, [string(NewEnCrypted), localTimeValue(Now), integer(UserID)]).

%=====================================================================================================
% generateNewPassword is called by an admin to auto generate a new PW for a user.
%=====================================================================================================
clauses
    generateNewPassword(ODBCConnection, UserID, BaseURL) :-
        if enablePasswordRetrieval = false then
            serviceException::userError("Mailing PW to user is not allowed")
        end if,
        NewPassword = passWordGenerator::generatePassword(),
        NewEnCrypted = encryptPassword(NewPassword),
        Now = time::now():getTime(),
        ODBCConnection:execCommand(sql_ChangePassword, [string(NewEnCrypted), localTimeValue(Now), integer(UserID)]),
        User = getUserById(ODBCConnection, UserID),
        eMailPWResetToUser(ODBCConnection, User, BaseUrl, olduser).

%=====================================================================================================
% unlockUser
%=====================================================================================================
constants
    sql_UnlockUser : string = "UPDATE wwUsers SET isLockedOut=0,FailedPasswordAttemptCount=0 WHERE UserID=?".

clauses
    unlockUser(ODBCConnection, UserID) :-
        checkUserExist(ODBCConnection, UserID),
        ODBCConnection:execCommand(sql_UnlockUser, [integer(UserID)]).

%=====================================================================================================
% resetPassword, called from "auth_" when user provides a new PW
%=====================================================================================================
constants
    sql_RetrieveToken : string = "SELECT TokenForPWReset FROM wwUsers WHERE UserID=? AND TimeStampPWReset>?".

clauses
    resetPassword(ODBCConnection, Email, Token, NewPassword) :-
        OneDayBack = time::now(),
        OneDayBack:subtractInterval(timeInterval::new(1, 0, 0, 0)),
        resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, OneDayBack).

    setPasswordNewUser(ODBCConnection, Email, Token, NewPassword) :-
        TwentyOneDayBack = time::now(),
        TwentyOneDayBack:subtractInterval(timeInterval::new(21, 0, 0, 0)),
        resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, TwentyOneDayBack).

predicates
    resetPasswordByUser : (odbcConnection ODBCConnection, string Email, string Token, string NewPassword, time TimeOut).
clauses
    resetPasswordByUser(ODBCConnection, Email, Token, NewPassword, TimeOut) :-
        User = getUserByEmail(ODBCConnection, Email),
        Stmt = ODBCConnection:execDirect(sql_RetrieveToken, [integer(User:id), localTimeValue(TimeOut:getTime())]),
        if not(Stmt:fetch()) then
            serviceException::userError("Valid password token is not found")
        end if,
        StoredToken = Stmt:getColumnValue_string(1),
        if Token >< StoredToken then
            serviceException::userError("Valid password token is not found")
        end if,
        NewEnCrypted = encryptPassword(NewPassword),
        checkDescription(NewEnCrypted),
        Now = time::now(),
        ODBCConnection:execCommand(sql_ChangePassword, [string(NewEnCrypted), localTimeValue(Now:getTime()), integer(User:id)]),
        ODBCConnection:execCommand(sql_CreateTokenForPWReset, [none, none, integer(User:id)]).

%=====================================================================================================
% emailPasswordReset; Send an mail, where user can create a new Password
%=====================================================================================================
clauses
    recoverPasswordFromEmail(ODBCConnection, Email, BaseURL) :-
        User = getUserByEmail(ODBCConnection, Email),
        eMailPWResetToUser(ODBCConnection, User, BaseURL, olduser).

    recoverPasswordFromId(ODBCConnection, UserID, BaseURL) :-
        User = getUserById(ODBCConnection, UserID),
        eMailPWResetToUser(ODBCConnection, User, BaseURL, olduser).

domains
    usermode = newuser; olduser.

predicates
    eMailPWResetToUser : (odbcconnection, user User, string BaseURL, usermode NewUser).
clauses
    eMailPWResetToUser(ODBCConnection, User, BaseURL, NewUser) :-
        Map = mapM_redBlack{string, string}::new(),
        Map:set("DisplayName", User:displayName),
        Map:set("Login", User:login),
        try
            if enablePasswordRetrieval = true then
                Password = getPassword(ODBCConnection, User:id),
                Map:set("Password", Password),
                if NewUser = newuser then
                    mailSupport::sendMessage(mailSupport::welcome_email_template, [User:email], [], "", "Password Recovery", Map)
                else
                    mailSupport::sendMessage(mailSupport::logininfo_email_template, [User:email], [], "", "Password Recovery", Map)
                end if
            else
                Token = createTokenForPWReset(ODBCConnection, User:id),
                if NewUser = newuser then
                    Map:set("ChangeURL", string::concat(BaseURL, "#NewUser/", User:email, "/", Token)),
                    mailSupport::sendMessage(mailSupport::welcome_new_pw_email_template, [User:email], [], "", "Welcome", Map)
                else
                    Map:set("ChangeURL", string::concat(BaseURL, "#ResetPW/", User:email, "/", Token)),
                    mailSupport::sendMessage(mailSupport::password_reset_email_template, [User:email], [], "", "Password Reset", Map)
                end if
            end if
        catch _TraceId do
            serviceException::infrastructureError("e-mail cannot be sendt")
        end try.

%=====================================================================================================
% createTokenForPWReset
%=====================================================================================================
constants
    sql_CreateTokenForPWReset : string = "UPDATE wwUsers SET TokenForPWReset=?,TimeStampPWReset=? WHERE UserID=?".

class predicates
    createTokenForPWReset : (odbcConnection ODBCConnection, integer UserId) -> string Token.
clauses
    createTokenForPWReset(ODBCConnection, UserId) = Token :-
        T1 = cryptography::generateBase64Token(),
        T2 = string::replaceAll(T1, "+", "-"),
        T3 = string::replaceAll(T2, "/", "_"),
        Token = string::replaceAll(T3, "=", "."),
        Now = time::now():getTime(),
        ODBCConnection:execCommand(sql_CreateTokenForPWReset, [string(Token), localTimeValue(Now), integer(UserID)]).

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
    sql_getGroupMembers : string = "SELECT GroupOrUserID FROM wwUserGroupMembers WHERE GroupID=?".

clauses
    getGroupMembers(ODBCConnection, GroupID) = MemberList :-
        errorIfGroupNotExist(ODBCConnection, GroupId),
        Stmt = ODBCConnection:execDirect(sql_getGroupMembers, [integer(GroupID)]),
        MemberList =
            [ Member ||
                Stmt:fetch_nd(),
                Member = Stmt:getColumnValue_integer(1)
            ].

%=====================================================================================================
%    setGroupMembers
%=====================================================================================================
constants
    sql_setGroupMembers : string = "INSERT INTO wwUserGroupMembers (GroupID,GroupOrUserID) VALUES ".

clauses
    setGroupMembers(ODBCConnection, GroupID, MemberList) :-
        errorIfGroupNotExist(ODBCConnection, GroupId),
        errorIfCircularReferences(ODBCConnection, GroupId, MemberList),
        deleteGroupWithMembers(ODBCConnection, GroupId),
        if MemberList >< [] then
            GroupMemberPairList =
                [ integer(X) ||
                    Member in MemberList,
                    (X = GroupID or X = Member)
                ],
            AddStr = getNCopiesSeparatedWithComma(list::length(MemberList), "(?,?)"),
            ODBCConnection:execCommand(string::concat(sql_setGroupMembers, AddStr), GroupMemberPairList)
        end if,
        permissions::groupsUpdated().

%=====================================================================================================
%    deleteGroupWithMembers
%=====================================================================================================
constants
    sql_deleteGroupWithMembers : string = "DELETE FROM wwUserGroupMembers WHERE GroupID=?".

class predicates
    deleteGroupWithMembers : (odbcConnection, integer GroupId).
clauses
    deleteGroupWithMembers(ODBCConnection, GroupId) :-
        ODBCConnection:execCommand(sql_deleteGroupWithMembers, [integer(GroupID)]).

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
            NewMemnerListToCheck = GroupMemberMap:get(-H),
            errorIfCircularReferences1(GroupId, NewMemnerListToCheck, GroupMemberMap)
        end if,
        errorIfCircularReferences1(GroupId, T, GroupMemberMap).

constants
    sql_getAllGroupMembers : string = "SELECT GroupID,GroupOrUserID FROM wwUserGroupMembers".

clauses
    getGroupMemberMap(ODBCConnection) = GroupMemberMap :-
        Stmt = ODBCConnection:execDirect(sql_getAllGroupMembers),
        GroupMemberMap = mapM_redBlack::new(),
        foreach Stmt:fetch_nd() do
            Group = Stmt:getColumnValue_integer(1),
            Member = Stmt:getColumnValue_integer(2),
            if OldMemberList = GroupMemberMap:tryGet(Group) then
                GroupMemberMap:set(Group, [Member | OldMemberList])
            else
                GroupMemberMap:set(Group, [Member])
            end if
        end foreach.

%=====================================================================================================
%    getGroupName
%=====================================================================================================
constants
    sql_addUserToGroupEveryone : string = "INSERT INTO wwUserGroupMembers (GroupID,GroupOrUserID) VALUES (?,?)".

class predicates
    addUserToGroupEveryone : (odbcConnection ODBCConnection, integer UserID).
clauses
    addUserToGroupEveryone(ODBCConnection, UserID) :-
        ODBCConnection:execCommand(sql_addUserToGroupEveryone, [integer(group_everyone), integer(UserID)]).

%=====================================================================================================
%    getGroupName
%=====================================================================================================
constants
    sql_getGroupName : string = "SELECT Name FROM wwUserGroups WHERE Id=?".

clauses
    getGroupName(ODBCConnection, GroupID) = GroupName :-
        Stmt = ODBCConnection:execDirect(sql_getGroupName, [integer(GroupID)]),
        if not(Stmt:fetch()) then
            serviceException::userErrorf("Group ID=% not found", GroupID)
        end if,
        GroupName = Stmt:getColumnValue_string(1).

%=====================================================================================================
%    getGroupId
%=====================================================================================================
constants
    sql_getGroupId : string = "SELECT Id FROM wwUserGroups WHERE Name=?".

clauses
    getGroupId(ODBCConnection, GroupName) = GroupId :-
        Stmt = ODBCConnection:execDirect(sql_getGroupId, [string(GroupName)]),
        if not(Stmt:fetch()) then
            serviceException::userErrorf("Group Name='%' not found", GroupName)
        end if,
        GroupId = Stmt:getColumnValue_integer(1).

%=====================================================================================================
%    deleteGroup
%=====================================================================================================
constants
    sql_deleteGroup : string = "DELETE FROM wwUserGroups WHERE Id=?".

clauses
    deleteGroup(ODBCConnection, GroupID, CheckUssagebeforeDelete) :-
        if GroupID < firstuserdefgroup then
            serviceException::userErrorf("Predefined groups cannot be deleted")
        end if,
        errorIfGroupNotExist(ODBCConnection, GroupId),
        if CheckUssagebeforeDelete = true then
            DirListWithReferences = webWorkspace\dirmanager::getDirListWithGroupReferences(ODBCConnection, GroupID),
            if list::length(DirListWithReferences) > 0 then
                serviceException::userErrorf("Error Group refered in permissions for the folder(s): %", toString(DirListWithReferences))
            end if,
            GroupNameList = getGroupListWithGroupReferences(ODBCConnection, GroupID),
            if list::length(GroupNameList) > 0 then
                serviceException::userErrorf("Error Group member of the Group(s): %", toString(GroupNameList))
            end if
        else
            deleteGroupWithMembers(ODBCConnection, GroupId),
            deleteMemberFromAllGroups(ODBCConnection, -GroupID)
        end if,
        webWorkspace\dirmanager::removeAllMemberPermissions(ODBCConnection, -GroupID),
        permissions::removeUserOrGroup(ODBCConnection, -GroupID),
        ODBCConnection:execCommand(sql_deleteGroup, [integer(GroupID)]).

constants
    sql_errorIfGroupNotExist : string = "SELECT Id FROM wwUserGroups WHERE Id=?".

class predicates
    errorIfGroupNotExist : (odbcConnection, integer GroupId).
clauses
    errorIfGroupNotExist(ODBCConnection, GroupId) :-
        Stmt = ODBCConnection:execDirect(sql_errorIfGroupNotExist, [integer(GroupId)]),
        if not(Stmt:fetch()) then
            serviceException::userErrorf("Group Id=% not found", GroupId)
        end if.

constants
    sql_getGroupListWithGroupReferences =
@"SELECT wwUserGroups.Name
                FROM wwUserGroups,wwUserGroupMembers
                WHERE wwUserGroups.id=wwUserGroupMembers.GroupID and wwUserGroupMembers.GroupOrUserID=?".

class predicates
    getGroupListWithGroupReferences : (odbcConnection, integer GroupId) -> string* GroupNameList.
clauses
    getGroupListWithGroupReferences(ODBCConnection, GroupID) = List :-
        Stmt = ODBCConnection:execDirect(sql_getGroupListWithGroupReferences, [integer(-GroupID)]),
        List =
            [ GroupName ||
                Stmt:fetch_nd(),
                GroupName = Stmt:getColumnValue_string(1)
            ].

%=====================================================================================================
%    createGroup
%=====================================================================================================
constants
    sql_createGroup : string = "INSERT INTO wwUserGroups (Name,Owner,Description) VALUES(?,?,?) ".

clauses
    createGroup(ODBCConnection, GroupName, Owner, Description) = GroupID :-
        checkNameLength(GroupName),
        checkDescription(Description),
        try
            ODBCConnection:execCommand(sql_createGroup, [string(GroupName), integer(Owner), string(Description)]),
            GroupID = getGroupId(ODBCConnection, GroupName)
        catch _ do
            serviceException::userError("Group Name exist already")
        end try.

%=====================================================================================================
%    updateGroup
%=====================================================================================================
constants
    sql_updateGroup : string = "UPDATE wwUserGroups SET Name=?,Owner=?,Description=? WHERE Id=?".

clauses
    updateGroup(ODBCConnection, GroupID, NewGroupName, NewOwner, NewDescription) :-
        checkNameLength(NewGroupName),
        checkDescription(NewDescription),
        try
            ODBCConnection:execCommand(sql_updateGroup, [string(NewGroupName), integer(NewOwner), string(NewDescription), integer(GroupID)])
        catch _ do
            serviceException::userError("Group Name exist already")
        end try.

%=====================================================================================================
%    deleteMemberFromAllGroups
%=====================================================================================================
constants
    sql_deleteMemberFromAllGroups : string = "DELETE FROM wwUserGroupMembers WHERE GroupOrUserID=?".

class predicates
    deleteMemberFromAllGroups : (odbcConnection ODBCConnection, integer GroupOrUser).
clauses
    deleteMemberFromAllGroups(ODBCConnection, GroupOrUser) :-
        ODBCConnection:execCommand(sql_deleteMemberFromAllGroups, [integer(GroupOrUser)]).

%=====================================================================================================
%    setGroupsForUser
%=====================================================================================================
clauses
    setGroupsForUser(ODBCConnection, User, GroupList) :-
        deleteMemberFromAllGroups(ODBCConnection, User),
        if GroupList >< [] then
            GroupMemberPairList =
                [ integer(X) ||
                    Group in GroupList,
                    (X = Group or X = User)
                ],
            AddStr = getNCopiesSeparatedWithComma(list::length(GroupList), "(?,?)"),
            ODBCConnection:execCommand(string::concat(sql_setGroupMembers, AddStr), GroupMemberPairList)
        end if,
        permissions::groupsUpdated().

%=====================================================================================================
%    getGroupsWhereUserBelongs
%=====================================================================================================
constants
    sql_lookupGroupForUser : string = "SELECT GroupID FROM wwUserGroupMembers WHERE GroupOrUserID=?".

clauses
    getGroupsWhereMemberBelongs(ODBCConnection, User) = GroupList :-
        Stmt = ODBCConnection:execDirect(sql_lookupGroupForUser, [integer(User)]),
        GroupList =
            [ Group ||
                Stmt:fetch_nd(),
                Group = Stmt:getColumnValue_integer(1)
            ].

%=====================================================================================================
%    lookupGroupNames
%=====================================================================================================
constants
    sql_lookupGroupNames : string = "SELECT ID,Name FROM wwUserGroups where ID IN (%) ORDER BY Name".

clauses
    lookupGroupNames(_, []) = [] :-
        !.

    lookupGroupNames(ODBCConnection, GroupList) = List :-
        SQLINPUTLIST = [ integer(User) || User in GroupList ],
        QuestionmarkList = getNQuestionMarks(list::length(SQLINPUTLIST)),
        Stmt = ODBCConnection:execDirect(string::format(sql_lookupGroupNames, QuestionmarkList), SQLINPUTLIST),
        List =
            [ tuple(Id, Name) ||
                Stmt:fetch_nd(),
                Id = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2)
            ].

%=====================================================================================================
%    getAllGroupsWithNames
%=====================================================================================================
constants
    sql_GetAllGroupsWithNames : string = "SELECT ID,Name FROM wwUserGroups ORDER BY Name".

clauses
    getAllGroupsWithNames(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_GetAllGroupsWithNames),
        List =
            [ tuple(Id, Name) ||
                Stmt:fetch_nd(),
                Id = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2)
            ].

%=====================================================================================================
%    getAllGroupsForEditing
%=====================================================================================================
constants
    sql_getAllGroupsForEditing : string = "SELECT ID,Name,Owner,Description FROM wwUserGroups ORDER BY Name".

clauses
    getAllGroupsForEditing(ODBCConnection) = List :-
        Stmt = ODBCConnection:execDirect(sql_getAllGroupsForEditing),
        List =
            [ tuple(Id, Name, Owner, Description) ||
                Stmt:fetch_nd(),
                Id = Stmt:getColumnValue_integer(1),
                Name = Stmt:getColumnValue_string(2),
                Owner = Stmt:getColumnValue_integer(3),
                Description = Stmt:getColumnValue_string(4)
            ].

%=====================================================================================================
%=====================================================================================================
%          UTILITY Predicates
%=====================================================================================================
%=====================================================================================================
%=====================================================================================================
% checkUserExist
%=====================================================================================================
constants
    sql_CheckUserIDExist : string = "SELECT UserID FROM wwUsers WHERE UserID=?".

class predicates
    checkUserExist : (odbcconnection, integer UserID).
clauses
    checkUserExist(ODBCConnection, UserID) :-
        Stmt = ODBCConnection:execDirect(sql_CheckUserIDExist, [integer(UserID)]),
        if not(Stmt:fetch()) then
            raise_ErrorUnknownUserID(UserID)
        end if.

%=====================================================================================================
% validateUserPassWord
%=====================================================================================================
constants
    sql_GetPasswordFromUserID : string = @"SELECT Password FROM wwUsers WHERE UserID=?".

predicates
    validateUserPassWord : (odbcconnection, integer UserID, string PassWord).
clauses
    validateUserPassWord(ODBCConnection, UserID, PassWord) :-
        GivenPW = encryptPassword(Password),
        PasswordStored = getPassword(ODBCConnection, UserID),
        if GivenPW <> PasswordStored then
            serviceException::userError("Wrong password")
        end if.

predicates
    getPassWord : (odbcconnection, integer UserID) -> string PassWord.
clauses
    getPassword(ODBCConnection, UserID) = Password :-
        Stmt = ODBCConnection:execDirect(sql_GetPasswordFromUserID, [integer(UserID)]),
        if not(Stmt:fetch()) then
            raise_ErrorUnknownUserID(UserID)
        end if,
        EncryptedPassword = Stmt:getColumnValue_string(1),
        Password = decryptPassword(EncryptedPassword).

%=====================================================================================================
% Pre user creation checks
%=====================================================================================================
predicates
    errorIfLoweredMailExists : (odbcConnection, string EMail).

class predicates
    errorIfDisplayNameExists : (odbcConnection, string DisplayName).
    errorIfLoweredLoginExists : (odbcConnection, string Login).
    checkValueExists : (odbcConnection, string SQL, string ParamValue) determ.

constants
    sql_DisplayNameExists : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE DisplayName=?) THEN 1 ELSE 0 END".
    sql_LoginExists : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE LoweredLogin=?) THEN 1 ELSE 0 END".
    sql_EmailExists : string = "SELECT RES = CASE WHEN EXISTS(SELECT * FROM wwUsers WHERE LoweredEmail=?) THEN 1 ELSE 0 END".

clauses
    checkValueExists(ODBCConnection, SQL, ParamValue) :-
        Stmt = ODBCConnection:execDirect(SQL, [string(ParamValue)]),
        Stmt:fetch(),
        integer(1) = Stmt:getColumnValue(1).

    errorIfDisplayNameExists(ODBCConnection, DisplayName) :-
        if checkValueExists(ODBCConnection, sql_DisplayNameExists, DisplayName) then
            serviceException::userError(createStatusToString(duplicateDisplayName))
        end if.

    errorIfLoweredLoginExists(ODBCConnection, LoweredLogin) :-
        if checkValueExists(ODBCConnection, sql_LoginExists, LoweredLogin) then
            serviceException::userError(createStatusToString(duplicateLogin))
        end if.

    errorIfLoweredMailExists(ODBCConnection, LoweredEMail) :-
        if requiresUniqueEmail = true and checkValueExists(ODBCConnection, sql_EMailExists, LoweredEMail) then
            serviceException::userError(createStatusToString(duplicateEmail))
        end if.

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

constants
    maxDescriptionLength = 255.

class predicates
    checkDescription : (string Description).
clauses
    checkDescription(Description) :-
        if string::length(Description) > maxDescriptionLength then
            serviceException::userError("Description too long")
        end if.

end implement userStoreMSSQL
