% Copyright PDC

namespace wwPlatform

implement userWebService
    open core, json, methodContext, appPermissions

%=====================================================================================================
% Object Initialization
%=====================================================================================================
class facts
    userStore : userStore := erroneous.

clauses
    init(Service, UserManager) :-
        userStore := UserManager,
        Service:setProc_name("user_Create", user_Create),
        Service:setProc_name("user_update", user_update),
        Service:setProc_name("user_Delete", user_Delete),
        Service:setProc_name("user_ChangePassword", user_ChangePassword),
        Service:setProc_name("user_RecoverPassword", user_RecoverPassword),
        Service:setProc_name("user_GenerateNewPassword", user_GenerateNewPassword),
        Service:setProc_name("user_GetAccountInfo", user_GetAccountInfo),
        Service:setProc_name("user_Unlock", user_Unlock),
        Service:setProc_name("user_GetAllUsers", user_GetAllUsers),
        Service:setProc_name("user_createGroup", user_createGroup),
        Service:setProc_name("user_deleteGroup", user_deleteGroup),
        Service:setProc_name("user_updateGroup", user_updateGroup),
        Service:setProc_name("user_getGroupName", user_getGroupName),
        Service:setProc_name("user_getGroupId", user_getGroupId),
        Service:setProc_name("user_getAllGroups", user_getAllGroups),
        Service:setProc_name("user_getAllUsersWithNames", user_getAllUsersWithNames),
        Service:setProc_name("user_getAllGroupsWithNames", user_getAllGroupsWithNames),
        Service:setProc_name("user_getGroupMembers", user_getGroupMembers),
        Service:setProc_name("user_setGroupMembers", user_setGroupMembers),
        Service:setProc_name("user_getGroupsForUser", user_getGroupsForUser),
        Service:setProc_name("user_setGroupsForUser", user_setGroupsForUser),
        Service:setProc_name("user_TestSendEmail", user_TestSendEmail).

%=====================================================================================================
% The flag is read as "sendEmail", lower-case s. It was documented as "SendEmail", and a caller using the
% documented spelling silently got the default of false instead of the welcome email they asked for.
%METHOD: user_Create(displayName:string, Login?:string,/*Default use email*/ Email:string, Password?:string, sendEmail?:boolean) : userid:integer
%=====================================================================================================
class predicates
    user_Create : wwMethod.
clauses
    user_Create(Context, ArgMap) = r(UserID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        DisplayName = ArgMap:get_string("displayName"),
        Email = ArgMap:get_string("Email"),
        Login = ArgMap:get_string_default("Login", Email),
        Password = ArgMap:get_string_default("Password", passWordGenerator::generatePassword()),
        SendEmail = ArgMap:get_boolean_default("sendEmail", false),
        UserID =
            dbUtils::transactionFunc(ODBCConnection,
                {  = userStore:createUser(ODBCConnection, CurrentUser, DisplayName, Login, Email, Password, SendEmail, true) }).

%=====================================================================================================
%METHOD: user_update(userid:integer, displayName:string, Login:string, Email:string, Password?:string, IsActive?:boolean, IsLockedOut?:boolean) : userid:integer
%=====================================================================================================
class predicates
    user_update : wwMethod.
clauses
    user_update(Context, ArgMap) = r(UserID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer("userid"),
        DisplayName = ArgMap:get_string("displayName"),
        Login = ArgMap:get_string("Login"),
        Email = ArgMap:get_string("Email"),
        if Password = ArgMap:tryGet_string("Password") then
            UpdatePassword = true
        else
            Password = "",
            UpdatePassword = false
        end if,
        IsActive = ArgMap:get_boolean_default("IsActive", true),
        IsLockedOut = ArgMap:get_boolean_default("IsLockedOut", false),
        dbUtils::transaction(ODBCConnection,
            {  :-
                userStore:updateUser(ODBCConnection, CurrentUser, UserID, DisplayName, Login, Email, Password, UpdatePassword, IsActive, IsLockedOut)
            }).

%=====================================================================================================
%METHOD: user_Delete(userid:integer)
%=====================================================================================================
class predicates
    user_Delete : wwMethod.
clauses
    user_Delete(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer("userid"),
        dbUtils::transaction(ODBCConnection, {  :- userStore:deleteUser(ODBCConnection, UserID, CurrentUser) }).

%=====================================================================================================
%METHOD: user_GetAllUsers(includeInactive?:boolean/*Default=false*/) : {userid:integer, displayname:string, Login:string, Email:string, isActive:string,
%   isLockedOut:boolean, creationDate:string}[]
%=====================================================================================================
class predicates
    user_GetAllUsers : wwMethod.
clauses
    user_GetAllUsers(Context, ArgMap) = a(JSONUserList) :-
        ODBCConnection = Context:odbcConnection,
        IncludeInactive = ArgMap:get_boolean_default("includeInactive", false),
        List = userStore:getAllUsers(ODBCConnection, IncludeInactive),
        JSONUserList =
            [ o(JSONObject) ||
                User in List,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("userid", User:id),
                JSONObject:set_string("displayName", User:displayName),
                JSONObject:set_string("Email", User:eMail),
                JSONObject:set_string("Login", User:login),
                JSONObject:set_boolean("isActive", User:isActive),
                JSONObject:set_boolean("isLockedOut", User:isLockedOut),
                JSONObject:set_string("creationDate", iso8601::formatAsISO8601DateTime(User:creationDate))
            ].

%=====================================================================================================
%METHOD: user_ChangePassword(userid?:integer, oldPassword:string, newPassword:string)
%=====================================================================================================
class predicates
    user_ChangePassword : wwMethod.
clauses
    user_ChangePassword(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        OldPassword = ArgMap:get_string("oldPassword"),
        NewPassword = ArgMap:get_string("newPassword"),
        dbUtils::transaction(ODBCConnection, {  :- userStore:changePassword(ODBCConnection, UserID, OldPassword, NewPassword, CurrentUser) }).

%=====================================================================================================
%METHOD: user_GenerateNewPassword(userid?:integer)     // A new password Mail will be sendt to User
%=====================================================================================================
class predicates
    user_GenerateNewPassword : wwMethod.
clauses
    user_GenerateNewPassword(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        dbUtils::transaction(ODBCConnection, {  :- userStore:generateNewPassword(ODBCConnection, UserID, CurrentUser) }).

%=====================================================================================================
%METHOD: user_RecoverPassword(userid:integer)     // Existing Password will be emailed to User, or email for user to change PW
%=====================================================================================================
class predicates
    user_RecoverPassword : wwMethod.
clauses
    user_RecoverPassword(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer("userid"),
        userStore:recoverPasswordFromId(ODBCConnection, UserID, CurrentUser).

%=====================================================================================================
% WARNING: isLockedOut is a *string*, "true" or "false", not a boolean - see set_string below. In every
% language whose truthiness follows JavaScript's, the string "false" is truthy, so the natural client-side
% reading of this field fails open and reports a locked-out account as usable. Test it as == "true".
% Left as a string because changing it to a real boolean is a breaking change for existing callers and
% needs a matching frontend change; documented here so the hazard is at least visible at the source.
%METHOD: user_GetAccountInfo(userid?:integer) : {displayName:string, email:string, login:string, userid:integer, isLockedOut:string("true"|"false"), picture?:string, LastAccessTime?:string}
%=====================================================================================================
class predicates
    user_GetAccountInfo : wwMethod.
clauses
    user_GetAccountInfo(Context, ArgMap) = o(Result) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        UserID = ArgMap:get_integer_default("userid", CurrentUser),
        User = userStore:getUserById(ODBCConnection, UserID),
        Result = jsonObject::new(),
        Result:set_string("displayName", User:displayName),
        Result:set_string("email", User:eMail),
        Result:set_string("login", User:login),
        Result:set_integer("userid", UserID),
        Result:set_string("isLockedOut", ::toString(User:isLockedOut)),
        if some(Picture) = User:picture then
            Result:set_string("picture", Picture)
        end if,
        if 0 >< User:lastAccessTime then
            Result:set_string("LastAccessTime", iso8601::formatAsISO8601DateTime(User:lastAccessTime))
        end if.

%=====================================================================================================
%METHOD: user_Unlock(userid:integer)
%=====================================================================================================
class predicates
    user_Unlock : wwMethod.
clauses
    user_Unlock(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userID,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        UserID = ArgMap:get_integer("userid"),
        dbUtils::transaction(ODBCConnection, {  :- userStore:unlockUser(ODBCConnection, UserID, CurrentUser) }).

%=====================================================================================================
%=====================================================================================================
%          Group handling
%=====================================================================================================
%=====================================================================================================
%=====================================================================================================
%METHOD: user_createGroup(groupName:string, owner?:integer, description?:string) : groupId:integer
%=====================================================================================================
class predicates
    user_createGroup : wwMethod.
clauses
    user_createGroup(Context, ArgMap) = r(GroupID) :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        Owner = ArgMap:get_integer_default("owner", CurrentUser),
        GroupName = ArgMap:get_string("groupName"),
        Description = ArgMap:get_string_default("description", ""),
        GroupId = dbUtils::transactionFunc(ODBCConnection, {  = userStore:createGroup(ODBCConnection, GroupName, Owner, Description, CurrentUser) }).

%=====================================================================================================
%METHOD: user_updateGroup(groupId:integer, groupName:string, description:string, owner:integer)
%=====================================================================================================
class predicates
    user_updateGroup : wwMethod.
clauses
    user_updateGroup(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        GroupID = ArgMap:get_integer("groupId"),
        GroupName = ArgMap:get_string("groupName"),
        Description = ArgMap:get_string("description"),
        Owner = ArgMap:get_integer_default("owner", CurrentUser),
        dbUtils::transaction(ODBCConnection, {  :- userStore:updateGroup(ODBCConnection, GroupID, GroupName, Owner, Description, CurrentUser) }).

%=====================================================================================================
%METHOD: user_deleteGroup(groupId:integer,bool:CheckUssagebeforeDelete?/*Default true*/)
%=====================================================================================================
class predicates
    user_deleteGroup : wwMethod.
clauses
    user_deleteGroup(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        GroupID = ArgMap:get_integer("groupId"),
        CheckUssagebeforeDelete = ArgMap:get_boolean_default("CheckUssagebeforeDelete", true),
        dbUtils::transaction(ODBCConnection, {  :- userStore:deleteGroup(ODBCConnection, GroupID, CheckUssagebeforeDelete) }).

%=====================================================================================================
%METHOD: user_getAllGroups() : {groupId:integer, displayName:string, owner:integer, description:string}[]
%=====================================================================================================
class predicates
    user_getAllGroups : wwMethod.
clauses
    user_getAllGroups(Context, _ArgMap) = a(JSONList) :-
        ODBCConnection = Context:odbcConnection,
        List = userStore:getAllGroupsForEditing(ODBCConnection),
        JSONList =
            [ o(JSONObject) ||
                tuple(GroupId, GroupName, Owner, Description) in List,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("groupId", GroupId),
                JSONObject:set_string("displayName", GroupName),
                JSONObject:set_integer("owner", Owner),
                JSONObject:set_string("description", Description)
            ].

%=====================================================================================================
%METHOD: user_getAllUsersWithNames()->{id:integer, name:string }[]
%=====================================================================================================
class predicates
    user_getAllUsersWithNames : wwMethod.
clauses
    user_getAllUsersWithNames(Context, _ArgMap) = a(JSONUserList) :-
        ODBCConnection = Context:odbcConnection,
        UserList = userStore:getAllUsersWithNames(ODBCConnection),
        JSONUserList =
            [ o(JSONObject) ||
                tuple(ID, Name) in UserList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("id", ID),
                JSONObject:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: user_getAllGroupsWithNames()->{id:integer, name:string}[]
%=====================================================================================================
class predicates
    user_getAllGroupsWithNames : wwMethod.
clauses
    user_getAllGroupsWithNames(Context, _ArgMap) = a(JSONGroupList) :-
        ODBCConnection = Context:odbcConnection,
        GroupList = userStore:getAllGroupsWithNames(ODBCConnection),
        JSONGroupList =
            [ o(JSONObject) ||
                tuple(ID, Name) in GroupList,
                JSONObject = jsonObject::new(),
                JSONObject:set_integer("id", ID),
                JSONObject:set_string("name", Name)
            ].

%=====================================================================================================
%METHOD: user_getGroupName(groupId:integer) : groupName:string
%=====================================================================================================
class predicates
    user_getGroupName : wwMethod.
clauses
    user_getGroupName(Context, ArgMap) = s(GroupName) :-
        ODBCConnection = Context:odbcConnection,
        GroupID = ArgMap:get_integer("groupId"),
        GroupName = userStore:getGroupName(ODBCConnection, GroupID).

%=====================================================================================================
%METHOD: user_getGroupId(groupName:string) : groupId:integer
%=====================================================================================================
class predicates
    user_getGroupId : wwMethod.
clauses
    user_getGroupId(Context, ArgMap) = r(GroupID) :-
        ODBCConnection = Context:odbcConnection,
        GroupName = ArgMap:get_string("groupName"),
        GroupId = userStore:getGroupId(ODBCConnection, GroupName).

%=====================================================================================================
%METHOD: user_getGroupMembers(groupId:integer) : memberID:integer[]
%=====================================================================================================
class predicates
    user_getGroupMembers : wwMethod.
clauses
    user_getGroupMembers(Context, ArgMap) = a(MemberList) :-
        ODBCConnection = Context:odbcConnection,
        GroupID = ArgMap:get_integer("groupId"),
        List = userStore:getGroupMembers(ODBCConnection, GroupID),
        MemberList = [ r(Member) || Member in List ].

%=====================================================================================================
%METHOD: user_setGroupMembers(groupId:integer,memberList:integer[])
%=====================================================================================================
class predicates
    user_setGroupMembers : wwMethod.
clauses
    user_setGroupMembers(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        GroupID = ArgMap:get_integer("groupId"),
        MemberListJSON = ArgMap:get_array("memberList"),
        MemberList =
            [ Member ||
                r(M) in MemberListJSON,
                Member = math::round(M)
            ],
        dbUtils::transaction(ODBCConnection, {  :- userStore:setGroupMembers(ODBCConnection, GroupID, MemberList, CurrentUser) }).

%=====================================================================================================
%METHOD: user_getGroupsForUser(UserId:integer) : GroupID:integer[]
%=====================================================================================================
class predicates
    user_getGroupsForUser : wwMethod.
clauses
    user_getGroupsForUser(Context, ArgMap) = a(GroupList) :-
        ODBCConnection = Context:odbcConnection,
        UserId = ArgMap:get_integer("UserId"),
        List = userStore:getGroupsWhereMemberBelongsDirectly(ODBCConnection, UserId),
        GroupList = [ r(Member) || Member in List ].

%=====================================================================================================
%METHOD: user_setGroupsForUser(UserId:integer,GroupList:integer[])
%=====================================================================================================
class predicates
    user_setGroupsForUser : wwMethod.
clauses
    user_setGroupsForUser(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        checkPermission(ODBCConnection, CurrentUser, permission_EditUsersAndGroups),
        GroupID = ArgMap:get_integer("UserId"),
        GroupListJSON = ArgMap:get_array("GroupList"),
        GroupList =
            [ Member ||
                r(M) in GroupListJSON,
                Member = math::round(M)
            ],
        dbUtils::transaction(ODBCConnection, {  :- userStore:setGroupsForUser(ODBCConnection, GroupID, GroupList, CurrentUser) }).

%=====================================================================================================
%METHOD: user_TestSendEmail()
%=====================================================================================================
class predicates
    user_TestSendEmail : wwMethod.
clauses
    user_TestSendEmail(Context, ArgMap) = n :-
        ODBCConnection = Context:odbcConnection,
        CurrentUser = Context:userId,
        % Checked before any argument is read. This takes a mail server, port and credentials from the
        % caller and has the backend connect to them, so without a check it was an outbound-connection
        % primitive - and a reachability oracle - available to every account, including one holding no
        % permissions at all. Gated on EditAppSettings because this backs the "Test Email Sending"
        % button on the app settings Email page, which is what EditAppSettings governs.
        checkPermission(ODBCConnection, CurrentUser, permission_EditAppSettings),
        MailServer = ArgMap:get_string("mailServer"),
        ReplyEmail = ArgMap:get_string("replyEMail"),
        Authenticate = ArgMap:get_boolean("authenticate"),
        UserName = ArgMap:get_string("userName"),
        Password = ArgMap:get_string("password"),
        SMTPPort = ArgMap:get_integer("smtpPort"),
        userStore:testSendEmail(ODBCConnection, CurrentUser, MailServer, ReplyEmail, Authenticate, UserName, Password, SMTPPort).

end implement userWebService
