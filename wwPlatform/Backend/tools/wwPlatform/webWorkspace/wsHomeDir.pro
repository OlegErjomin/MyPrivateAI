% Copyright PDC

namespace wwPlatform

implement wsHomeDir
    open core, pfc\log\, appSettings

%=====================================================================================================
% Module initialization
%=====================================================================================================
class facts
    createHomeDirs : boolean := true.

clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init wsHomeDir"),
        appSettings::register(ODBCConnection,
            [
                setting("GUI/CreateHomedirs", bool([default(true), apply({ (_, Val) :- createHomeDirs := Val })]),
                    layout("authentication", "Authentication",
                        help(onelineelem("Give each user a private home folder"),
                            "Creates a personal folder the first time a user signs in, for their own workspaces and files. Turning it off does not remove folders that already exist.")))
            ]),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceHomeDir, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwUsers, clearCache),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirTree, clearCache),
        dirManager::addBeforeDeleteListener(beforeDirDelete),
        dirManager::addBeforeMoveListener(beforeDirMove),
        dirManager::addBeforeRenameListener(beforeDirRename),
        dirManager::addDeleteContentListener(dirContentDeleteAction),
        UserStore:addUserCreateListener(onUserCreate),
        UserStore:addUserDeleteListener(onUserDelete),
        UserStore:addBeforeUserDeleteListener(beforeUserDelete),
        UserStore:addUserUpdateListener(onUserUpdate),
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% Cache handling
%    - All read operations adds to the cache
%    - update operations removes entries from cache
%=====================================================================================================
class facts
    userToDirCache : mapM{integer UserID, integer DirID} := mapM_redBlack_cas::new().
    dirToUserCache : mapM{integer DirID, integer UserID} := mapM_redBlack_cas::new().

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        userToDirCache:clear(),
        dirToUserCache:clear().

%=====================================================================================================
% Read operations updates the cache
%=====================================================================================================
constants
    sql_GetHomeDir : string = "SELECT dirID FROM wwWorkSpaceHomeDir WHERE userID=?".

class predicates
    tryGetHomeDir : (odbcConnection, integer UserID) -> integer DirID determ.
clauses
    tryGetHomeDir(ODBCConnection, UserID) = DirID :-
        if DirID = userToDirCache:tryGet(UserID) then
        else
            Stmt = ODBCConnection:execDirect(sql_GetHomeDir, [integer(UserID)]),
            try
                Stmt:fetch(),
                DirID = Stmt:getColumnValue_integer(1),
                userToDirCache:set(UserID, DirID),
                dirToUserCache:set(DirID, UserID)
            finally
                Stmt:free()
            end try
        end if.

constants
    sql_GetUserForHomeDir : string = "SELECT userID FROM wwWorkSpaceHomeDir WHERE dirID=?".

clauses
    tryGetUserForHomeDir(ODBCConnection, DirID) = UserID :-
        if UserID = dirToUserCache:tryGet(DirID) then
        else
            Stmt = ODBCConnection:execDirect(sql_GetUserForHomeDir, [integer(DirID)]),
            try
                Stmt:fetch(),
                UserID = Stmt:getColumnValue_integer(1),
                userToDirCache:set(UserID, DirID),
                dirToUserCache:set(DirID, UserID)
            finally
                Stmt:free()
            end try
        end if.

%=====================================================================================================
% getCommonDirId
%=====================================================================================================
class facts
    userRootDirId : integer := erroneous.

class predicates
    getUserRootDir : (odbcConnection) -> integer UserRootDirId.
clauses
    getUserRootDir(ODBCConnection) = userRootDirId :-
        if isErroneous(userRootDirId) then
            userRootDirId := dirManager::getSubDir(ODBCConnection, wsManager::getDirRoot(ODBCConnection), "Users")
        end if.

%=====================================================================================================
% Return a homedirectory for a user
%=====================================================================================================
clauses
    get(ODBCConnection, UserID) = DirID :-
        if DirID = tryGetHomeDir(ODBCConnection, UserID) then
        else
            DirID = -1
        end if.

%=====================================================================================================
% createHomeDir for a User
%=====================================================================================================
constants
    sql_CreateHomeDir : string = "INSERT INTO wwWorkSpaceHomeDir (userID,dirID) VALUES (?,?)".

class predicates
    createHomeDir : (odbcConnection, integer UserID, string Name, integer Owner, integer CurrentUser) -> integer DirID.
clauses
    createHomeDir(ODBCConnection, UserID, DirName, Owner, CurrentUser) = DirID :-
        if _ = tryGetHomeDir(ODBCConnection, UserID) then
            serviceException::userError("The User does already has a home folder")
        end if,
        DirID = dirManager::create(ODBCConnection, UserID, getUserRootDir(ODBCConnection), DirName, Owner),
        dirPermissions::setForUser(ODBCConnection, DirID, UserID, dirPermissions::permission_All, CurrentUser),
        ODBCConnection:execCommand(sql_CreateHomeDir, [integer(UserID), integer(DirID)]),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceHomeDir).

%=====================================================================================================
% createIfNotExist
%=====================================================================================================
clauses
    createIfNotExist(ODBCConnection, UserID, DirName, Owner, CurrentUser, CreateHomeDirOptional) :-
        if not(_ = tryGetHomeDir(ODBCConnection, UserID)) then
            if CreateHomeDirOptional = some(_) or true = createHomeDirs then
                _ = createHomeDir(ODBCConnection, UserID, DirName, Owner, CurrentUser)
            end if
        end if.

%=====================================================================================================
% delete user home dir
%=====================================================================================================
clauses
    delete(ODBCConnection, UserID, CurrentUser) :-
        onUserDelete(ODBCConnection, UserID, CurrentUser).

%=====================================================================================================
% Action for creating a new user: Always create Home dir
%=====================================================================================================
class predicates
    onUserCreate : (odbcConnection, integer UserID, string DisplayName, integer CurrentUser).
clauses
    onUserCreate(ODBCConnection, UserID, DisplayName, CurrentUser) :-
        createIfNotExist(ODBCConnection, UserID, DisplayName, 0, CurrentUser).

%=====================================================================================================
% Action to check before deliting dir: Homedirs for users cannot be deleted
%=====================================================================================================
class predicates
    beforeUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    beforeUserDelete(ODBCConnection, UserID, _) :-
        if HomeDir = tryGetHomeDir(ODBCConnection, UserID) and [] >< wsmanager::getDirContent(ODBCConnection, HomeDir, UserID) then
            serviceException::userErrorf("Content of Users home folder must be deleted before user can be deleted")
        end if.

%=====================================================================================================
% Action for deleting user: Delete the HomeDir
%=====================================================================================================
% Under deletion of a User, we do allow deletion of the HomeDir
class facts
    homedirsUnderDeletion : mapM{integer UserID, integer UserID} := mapM_redBlack_cas::new().

constants
    sql_DeleteHomeDir : string = "DELETE FROM wwWorkSpaceHomeDir WHERE userID=?".

class predicates
    onUserDelete : (odbcConnection, integer UserID, integer CurrentUser).
clauses
    onUserDelete(ODBCConnection, UserID, CurrentUser) :-
        if HomeDir = tryGetHomeDir(ODBCConnection, UserID) then
            try
                homedirsUnderDeletion:set(HomeDir, UserID),
                ODBCConnection:execCommand(sql_DeleteHomeDir, [integer(UserID)]),
                dirmanager::delete(ODBCConnection, CurrentUser, HomeDir, true),
                tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwWorkSpaceHomeDir),
                userToDirCache:removeKey(UserID),
                dirToUserCache:removeKey(HomeDir)
            finally
                homedirsUnderDeletion:removeKey(HomeDir)
            end try
        end if.

%=====================================================================================================
% Action to check before deliting dir: Homedirs for users cannot be deleted
%=====================================================================================================
class predicates
    beforeDirDelete : (odbcConnection, integer DirID).
clauses
    beforeDirDelete(ODBCConnection, DirID) :-
        if DirID = getUserRootDir(ODBCConnection) then
            serviceException::userError("This folder cannot be Deleted")
        end if.
        /*
        if _UserID = tryGetUserForHomeDir(ODBCConnection, DirID) and not(_ = homedirsUnderDeletion:tryGet(DirID)) then
            DirName = dirmanager::getName(ODBCConnection, DirID),
            serviceException::userErrorf("\"%\" is home folder for a user, and cannot be deleted before the user is deleted", DirName)
        end if.
    */

class predicates
    beforeDirRename : (odbcConnection, integer Dir).
clauses
    beforeDirRename(ODBCConnection, Dir) :-
        if Dir = getUserRootDir(ODBCConnection) then
            serviceException::userError("This folder cannot be Renamed")
        end if.

class predicates
    beforeDirMove : (odbcConnection, integer Dir).
clauses
    beforeDirMove(ODBCConnection, Dir) :-
        if Dir = getUserRootDir(ODBCConnection) then
            serviceException::userError("This folder cannot be moved")
        end if.

%=====================================================================================================
% dirContentDeleteAction
%=====================================================================================================
class predicates
    dirContentDeleteAction : (odbcConnection, integer* DirList, integer User).
clauses
    dirContentDeleteAction(ODBCConnection, DirList, _User) :-
        foreach DirToDelete in DirList do
            beforeDirDelete(ODBCConnection, DirToDelete)
        end foreach.

%=====================================================================================================
% Action for updating user: Check if home dir must be renamed
%=====================================================================================================
class predicates
    onUserUpdate : (odbcConnection, integer UserID, string OldUserName, string NewUserName).
clauses
    onUserUpdate(ODBCConnection, UserID, OldUserName, NewUserName) :-
        if NewUserName >< OldUserName and DirID = tryGetHomeDir(ODBCConnection, UserID) then
            dirmanager::rename(ODBCConnection, UserID, DirID, NewUserName)
        end if.

%=====================================================================================================
% Validate database
%=====================================================================================================
constants
    sql_GetAllUsers : string = "SELECT DISTINCT userID FROM wwWorkSpaceHomeDir".

class predicates
    getIDListFromDB : (odbcConnection ODBCConnection, string SQLQuery) -> integer* IdList.
clauses
    getIDListFromDB(ODBCConnection, SQLQuery) = IDList :-
        Stmt = ODBCConnection:execDirect(SQLQuery, []),
        try
            IDList =
                [ ID ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1),
                    ID <> 0
                ]
        finally
            Stmt:free()
        end try.

class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(ODBCConnection, UserStore) :-
        UsersList = UserStore:getAllUsers(ODBCConnection),
        UsersWithHomeDir = getIDListFromDB(ODBCConnection, sql_GetAllUsers),
        if User in UsersWithHomeDir and not(User in UsersList) then
            log::writef(log::error, "wwWorkSpaceHomeDir refers to a nonexisting User")
        end if.

end implement wsHomeDir
