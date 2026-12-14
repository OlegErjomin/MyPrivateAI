% Copyright PDC

namespace wwPlatform

implement dirManager
    open core, common, json, dbutils, dirPermissions, pfc\log

%=====================================================================================================
% Init module with reference to UserStore for permission checking
%=====================================================================================================
clauses
    init(ODBCConnection, UserStore) :-
        log::write(log::debug, "Init dirManager"),
        tableDispatcher::addListener(ODBCConnection, ww_dataModelConstants::systable_wwDirTree, clearCache),
        userStore := UserStore,
        validate(ODBCConnection, UserStore).

%=====================================================================================================
% cache handling
% There are relative few directories, so the table is loaded into two efficient Map structures during any first read operation
% All updates to the tree will clear the Cache
%=====================================================================================================
domains
    dirTable = mapM{integer Dir, tuple{string Name, integer Parent, integer Owner}}.
    subDirCache = mapM{integer Dir, setM{integer SubDir}}.

class facts
    userStore : userstore := erroneous.
    dirTableCache : dirTable := erroneous.
    subDirCache : subDirCache := erroneous.
    cs : criticalSection := criticalSection::new() [immediate].

class predicates
    clearCache : (odbcConnection).
clauses
    clearCache(_) :-
        cs:enter(),
        subDirCache := erroneous,
        dirTableCache := erroneous,
        cs:leave().

clauses
    clearDirCache(ODBCConnection) :-
        clearCache(ODBCConnection).

constants
    sql_GetAll : string = "SELECT dirID, name, parent, owner FROM wwDirTree".

class predicates
    getCaches : (odbcConnection ODBCConnection) -> tuple{dirTable, subDirCache}.
clauses
    getCaches(ODBCConnection) = tuple(DirTableCache, SubDirCache) :-
        cs:enter(),
        if isErroneous(subDirCache) then
            DirTableCache = mapM_redBlack::new(),
            SubDirCache = mapM_redBlack::new(),
            Stmt = ODBCConnection:execDirect(sql_GetAll),
            try
                if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                    Stmt:bindCol_string(2, 1024)
                end if,
                foreach Stmt:fetch_nd() do
                    Dir = Stmt:getColumnValue_integer(1),
                    Name = Stmt:getColumnValue_string(2),
                    ParentValue = Stmt:getColumnValue(3),
                    if ParentValue = core::integer(Parent) then
                    else
                        Parent = 0
                    end if,
                    Owner = Stmt:getColumnValue_integer(4),
                    DirTableCache:set(Dir, tuple(Name, Parent, Owner)),
                    if ParentSubdirCollection = SubDirCache:tryGet(Parent) then
                        ParentSubdirCollection:insert(Dir)
                    else
                        SubDirCache:set(Parent, setM_redBlack::newSingleton(Dir))
                    end if
                end foreach
            finally
                Stmt:free()
            end try,
            subDirCache := SubDirCache,
            dirTableCache := DirTableCache
        else
            SubDirCache = subDirCache,
            DirTableCache = dirTableCache
        end if,
        cs:leave().

class predicates
    tryGetSubDirs : (odbcConnection, integer Dir) -> setM{integer Dir} determ.
clauses
    tryGetSubDirs(ODBCConnection, Dir) = Result :-
        tuple(_, SubDirCache) = getCaches(ODBCConnection),
        Result = SubDirCache:tryGet(Dir).

class predicates
    tryGetDir : (odbcConnection, integer Dir) -> tuple{string Name, integer Parent, integer Owner} determ.
clauses
    tryGetDir(ODBCConnection, Dir) = Result :-
        tuple(DirCache, _) = getCaches(ODBCConnection),
        Result = DirCache:tryGet(Dir).

class predicates
    getDir : (odbcConnection, integer Dir) -> tuple{string Name, integer Parent, integer Owner}.
clauses
    getDir(ODBCConnection, Dir) = Result :-
        if Result = tryGetDir(ODBCConnection, Dir) then
        else
            serviceException::userErrorf("Directory % not found", Dir)
        end if.

%=====================================================================================================
% Listener handling
%=====================================================================================================
class facts
    beforeDeleteListener_db : (listner).
    deleteListener_db : (listner).
    beforeMoveListener_db : (listner).
    moveListener_db : (listner).
    beforeRenameListener_db : (listner).
    deleteContentListener_db : (deleteContentListener).

clauses
    addBeforeDeleteListener(P) :-
        assert(beforeDeleteListener_db(P)).

clauses
    addBeforeMoveListener(P) :-
        assert(beforeMoveListener_db(P)).

clauses
    addBeforeRenameListener(P) :-
        assert(beforeRenameListener_db(P)).

clauses
    addDeleteListener(P) :-
        assert(deleteListener_db(P)).

clauses
    addMoveListener(P) :-
        assert(moveListener_db(P)).

clauses
    addDeleteContentListener(P) :-
        assert(deleteContentListener_db(P)).

class predicates
    handleBeforeDelete : (odbcConnection ODBCConnection, integer Dir).
clauses
    handleBeforeDelete(ODBCConnection, Dir) :-
        foreach beforeDeleteListener_db(Listener) do
            Listener(ODBCConnection, Dir)
        end foreach.

class predicates
    handleBeforeMove : (odbcConnection ODBCConnection, integer Dir).
clauses
    handleBeforeMove(ODBCConnection, Dir) :-
        foreach beforeMoveListener_db(Listener) do
            Listener(ODBCConnection, Dir)
        end foreach.

class predicates
    handleBeforeRename : (odbcConnection ODBCConnection, integer Dir).
clauses
    handleBeforerename(ODBCConnection, Dir) :-
        foreach beforeRenameListener_db(Listener) do
            Listener(ODBCConnection, Dir)
        end foreach.

class predicates
    handleDelete : (odbcConnection ODBCConnection, integer Dir).
clauses
    handleDelete(ODBCConnection, Dir) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree),
        foreach deleteListener_db(Listener) do
            Listener(ODBCConnection, Dir)
        end foreach.

class predicates
    handleMove : (odbcConnection ODBCConnection, integer Dir).
clauses
    handleMove(ODBCConnection, Dir) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree),
        foreach moveListener_db(Listener) do
            Listener(ODBCConnection, Dir)
        end foreach.

class predicates
    handleCreateAndUpdate : (odbcConnection ODBCConnection).
clauses
    handleCreateAndUpdate(ODBCConnection) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree).

class predicates
    handleDeleteContent : (odbcConnection ODBCConnection, integer* DirList, integer User).
clauses
    handleDeleteContent(ODBCConnection, DirList, User) :-
        clearCache(ODBCConnection),
        tableDispatcher::tableUpdated(ODBCConnection, ww_dataModelConstants::systable_wwDirTree),
        foreach deleteContentListener_db(Listener) do
            Listener(ODBCConnection, DirList, User)
        end foreach.

%=====================================================================================================
% create
%=====================================================================================================
constants
    sql_Create : string = "INSERT INTO wwDirTree (name,parent,owner) VALUES (?,?,?)".
    sql_CreateSystemVersioned : string = "INSERT INTO wwDirTree (name,parent,owner,SysUser) VALUES (?,?,?,?)".

clauses
    create(ODBCConnection, Owner, Parent, Name, CurrentUser) = Dir :-
        checkExist(ODBCConnection, Parent),
        checkFolderManagePermission(ODBCConnection, Parent, CurrentUser),
        checkNameLength(Name),
        OwnerNorm = if Owner = userStore::systemUser then userStore::user_administrator else Owner end if,
        try
            if dataSources::isSysUserExists(ODBCConnection, "wwDirTree") then
                ODBCConnection:execCommand(sql_CreateSystemVersioned, [string(Name), integer(Parent), integer(OwnerNorm), integer(CurrentUser)])
            else
                ODBCConnection:execCommand(sql_Create, [string(Name), integer(Parent), integer(OwnerNorm)])
            end if,
            Dir = getIdentityValue(ODBCConnection, "wwDirTree"),
            handleCreateAndUpdate(ODBCConnection)
        catch _ do
            serviceException::userError("Could not create new folder")
        end try.

%=====================================================================================================
% rename
%=====================================================================================================
constants
    sql_Rename : string = "UPDATE wwDirTree SET name=? WHERE dirID=?".
    sql_RenameSystemVersioned : string = "UPDATE wwDirTree SET name=?, SysUser=? WHERE dirID=?".

clauses
    rename(ODBCConnection, User, Dir, Name) :-
        checkNameLength(Name),
        checkExist(ODBCConnection, Dir),
        checkFolderManagePermission(ODBCConnection, Dir, User),
        handleBeforeRename(ODBCConnection, Dir),
        try
            Stmt =
                if dataSources::isSysUserExists(ODBCConnection, "wwDirTree") then
                    ODBCConnection:execDirect(sql_RenameSystemVersioned, [string(Name), integer(User), integer(Dir)])
                else
                    ODBCConnection:execDirect(sql_Rename, [string(Name), integer(Dir)])
                end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not rename folder'")
        end try,
        handleCreateAndUpdate(ODBCConnection).

%=====================================================================================================
% delete
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwDirTree WHERE dirID=?".

% A folder whose parent is 0 is a root: WorkSpaces, WidgetTemplates, Users and Resources, written by
% ww_initialize.sql under IDENTITY_INSERT at install time. Deleting one cannot be undone through the
% API, because dir_Create rejects parent 0 ("Directory 0 not found") and no folder has id 0 - so what
% makes a folder a root is also what makes it unrecreatable. Recovery needs SQL or a reinstall.
%
% WorkSpaces used to survive a recursive delete only incidentally, because wsHomeDir::beforeDirDelete
% refuses to let a home directory be swept up and Users sits underneath it. WidgetTemplates and
% Resources had nothing comparable and went away without complaint.
class predicates
    checkNotRootDir : (odbcConnection, integer Dir).
clauses
    checkNotRootDir(ODBCConnection, Dir) :-
        if 0 = getParent(ODBCConnection, Dir) then
            serviceException::userErrorf("Folder '%' is a root folder and cannot be deleted", getName(ODBCConnection, Dir))
        end if.

clauses
    delete(ODBCConnection, User, Dir, false) :-
        checkExist(ODBCConnection, Dir),
        checkFolderManagePermission(ODBCConnection, Dir, User),
        checkNotRootDir(ODBCConnection, Dir),
        checkNoSubdirsExist(ODBCConnection, Dir),
        handleBeforeDelete(ODBCConnection, Dir),
        deleteDir(ODBCConnection, Dir),
        handleDelete(ODBCConnection, Dir).

    delete(ODBCConnection, User, Dir, true) :-
        checkExist(ODBCConnection, Dir),
        % This branch had no permission check at all, so dir_Delete(dirid, deleteNonEmpty: true) deleted
        % a whole folder tree for a caller holding no Manage Folders bit on it - while the same call with
        % deleteNonEmpty false was refused. The recursive form is the more destructive of the two, so it
        % is checked on every folder in the tree, not just the one named.
        checkFolderManagePermission(ODBCConnection, Dir, User),
        checkNotRootDir(ODBCConnection, Dir),
        DirList = getSubDirList(ODBCConnection, [Dir], [Dir]),
        foreach DirToDelete in DirList do
            checkFolderManagePermission(ODBCConnection, DirToDelete, User)
        end foreach,
        handleDeleteContent(ODBCConnection, DirList, User),
        foreach DirToDelete in DirList do
            deleteDir(ODBCConnection, DirToDelete),
            handleDelete(ODBCConnection, DirToDelete)
        end foreach.

class predicates
    deleteDir : (odbcConnection, integer Dir).
clauses
    deleteDir(ODBCConnection, Dir) :-
        try
            Stmt = ODBCConnection:execDirect(sql_Delete, [integer(Dir)]),
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Could not delete folder")
        end try.

%=====================================================================================================
% move
%=====================================================================================================
constants
    sql_move : string = "UPDATE wwDirTree SET parent=? WHERE dirID=?".
    sql_moveSystemVersioned : string = "UPDATE wwDirTree SET parent=?, SysUser=? WHERE dirID=?".

clauses
    move(ODBCConnection, User, Dir, NewParent) :-
        checkFolderManagePermission(ODBCConnection, Dir, User),
        checkFolderManagePermission(ODBCConnection, NewParent, User),
        checkExist(ODBCConnection, NewParent),
        handleBeforeMove(ODBCConnection, Dir),
        try
            Stmt =
                if dataSources::isSysUserExists(ODBCConnection, "wwDirTree") then
                    ODBCConnection:execDirect(sql_moveSystemVersioned, [integer(NewParent), integer(User), integer(Dir)])
                else
                    ODBCConnection:execDirect(sql_move, [integer(NewParent), integer(Dir)])
                end if,
            try
                checkOneRowModified(Stmt)
            finally
                Stmt:free()
            end try
        catch _ do
            serviceException::userError("Folder could not be moved")
        end try,
        handleMove(ODBCConnection, Dir).

%=====================================================================================================
% createDir: create dir from dir path list given from Import
%=====================================================================================================
clauses
    createPath(_, _, Dir, []) = Dir.
    createPath(ODBCConnection, User, Dir, [NewDirName | T]) = Result :-
        if SubDir = tryGetSubDirID(ODBCConnection, NewDirName, Dir) then
            NewDir = SubDir
        else
            NewDir = create(ODBCConnection, User, Dir, NewDirName, User)
        end if,
        Result = createPath(ODBCConnection, User, NewDir, T).

%=====================================================================================================
% createDirEx: create dir from dir path list given from Import
%=====================================================================================================
clauses
    createPathEx(_, _, Dir, []) = Dir.
    createPathEx(ODBCConnection, _User, Dir, [".." | _T]) = -1 :-
        Parent = getParent(ODBCConnection, Dir),
        Parent = 0,
        !.
    createPathEx(ODBCConnection, User, Dir, [".." | T]) = Result :-
        !,
        Parent = getParent(ODBCConnection, Dir),
        Result = createPathEx(ODBCConnection, User, Parent, T).
    createPathEx(ODBCConnection, User, Dir, [NewDirName | T]) = Result :-
        if SubDir = tryGetSubDirID(ODBCConnection, NewDirName, Dir) then
            NewDir = SubDir
        else
            NewDir = create(ODBCConnection, User, Dir, NewDirName, User)
        end if,
        Result = createPathEx(ODBCConnection, User, NewDir, T).

%=====================================================================================================
% Get visible subdirs for a User
%=====================================================================================================
clauses
    getVisibleSubDirTree(ODBCConnection, Dir, User) =
        [ subdir(SubDir, Name, SubDirList) ||
            hasDirViewPermission(ODBCConnection, Dir, User),
            SubDir in tryGetSubDirs(ODBCConnection, Dir),
            hasDirViewPermission(ODBCConnection, Subdir, User),
            tuple(Name, _, _) = getDir(ODBCConnection, SubDir),
            SubDirList = getVisibleSubDirTree(ODBCConnection, SubDir, User)
        ].

clauses
    getVisibleSubDir_nd(_, Dir, 0) = Dir.
    getVisibleSubDir_nd(ODBCConnection, Dir, User) = Dir :-
        hasDirViewPermission(ODBCConnection, Dir, User).
    getVisibleSubDir_nd(ODBCConnection, Dir, User) = Result :-
        SubDir in tryGetSubDirs(ODBCConnection, Dir),
        Result = getVisibleSubDir_nd(ODBCConnection, SubDir, User).

%=====================================================================================================
% Get subdirs for a Dir
%=====================================================================================================
class predicates
    getSubDirList : (odbcConnection, integer* Dir, integer* DirList) -> integer* DirList.
clauses
    getSubDirList(_ODBCConnection, [], DirList) = list::reverse(DirList).
    getSubDirList(ODBCConnection, [Dir | Rest], DL) = Result :-
        DirList = [ X || X in tryGetSubDirs(ODBCConnection, Dir) ],
        NewRest = list::append(Rest, DirList),
        NewDL = list::append(DL, DirList),
        Result = getSubDirList(ODBCConnection, NewRest, NewDL).

%=====================================================================================================
% Check what the user can view based on dir permissions
%=====================================================================================================
class predicates
    hasDirViewPermission : (odbcConnection ODBCConnection, integer Dir, integer UserID) determ.
clauses
    hasDirViewPermission(ODBCConnection, Dir, UserID) :-
        Permissions = getForUser(ODBCConnection, Dir, UserID),
        bit::isSet(Permissions, permission_ViewFolder).

%=====================================================================================================
% GetDirPath    Travel up in the tree to either the WSroot, WTroot or specified Dir
%=====================================================================================================
clauses
    getPath(ODBCConnection, Dir) = Path :-
        tuple(Path, _) = getDirPath1(ODBCConnection, 0, Dir, [], []).

    getPathDownFrom(ODBCConnection, FromDir, SubDir) = Path :-
        tuple(Path, _) = getDirPath1(ODBCConnection, FromDir, SubDir, [], []).

    getPathEx(ODBCConnection, Dir) = Result :-
        Result = getDirPath1(ODBCConnection, 0, Dir, [], []).

class predicates
    getDirPath1 : (odbcConnection, integer FromDir, integer Dir, string* PathUntilNow, integer* DirIDPathUntilNow)
        -> tuple{string* Path, integer* DirIDPath}.
clauses
    getDirPath1(_, Dir, Dir, Path, DirIDPath) = tuple(Path, DirIDPath) :-
        !.
    getDirPath1(ODBCConnection, FromDir, Dir, PathToNow, DirIDPathToNow) = Result :-
        tuple(Name, Parent, _) = getDir(ODBCConnection, Dir),
        if Parent = 0 then
            Result = tuple(PathToNow, DirIDPathToNow)
        else
            Result = getDirPath1(ODBCConnection, FromDir, Parent, [Name | PathToNow], [Dir | DirIDPathToNow])
        end if.

%=====================================================================================================
% Get a relative Path from one directory to another   Notation might be ..\..\..\
%=====================================================================================================
clauses
    getPathFromTo(ODBCConnection, FromDir, ToDir) = RelativePath :-
        FromPath = getPath(ODBCConnection, FromDir),
        ToPath = getPath(ODBCConnection, ToDir),
        RelativePath = makeRelative(FromPath, ToPath).

class predicates
    makeRelative : (string* FromPath, string* ToPath) -> string* RelativePath.
clauses
    makeRelative([], T2) = T2 :-
        !.

    makeRelative([H | T1], [H | T2]) = Result :-
        !,
        Result = makeRelative(T1, T2).

    makeRelative(FromPath, ToPath) = Result :-
        UpPath = makeUpPath(FromPath),
        Result = list::append(UpPath, ToPath).

class predicates
    makeUpPath : (string* Path) -> string* UpPath.
clauses
    makeUpPath([]) = [].
    makeUpPath([_ | T]) = [".." | UpPath] :-
        UpPath = makeUpPath(T).

%=====================================================================================================
% Get a Path from a Base Directory and a relative path
%=====================================================================================================
clauses
    tryGetAbsolutePathFromRelativePath(ODBCConnection, BaseDir, RelativePathToDest) = PathToDest :-
        FromPath = getPath(ODBCConnection, BaseDir),
        PathToDest = tryCalculateAbsolutePath(FromPath, RelativePathToDest).

class predicates
    tryCalculateAbsolutePath : (string* FromPath, string* RelativePathToDest) -> string* PathToDest determ.
clauses
    tryCalculateAbsolutePath(Path, []) = Path :-
        !.

    tryCalculateAbsolutePath([_ | T1], [".." | T2]) = Path :-
        !,
        Path = tryCalculateAbsolutePath(T1, T2).

    tryCalculateAbsolutePath(Path, T2) = PathToDest :-
        PathToDest = list::append(Path, T2).

%=====================================================================================================
% getPathAsString
%=====================================================================================================
clauses
    getPathAsString(ODBCConnection, Dir) = DirPathAsString :-
        DirPath = dirManager::getPath(ODBCConnection, Dir),
        S1 = outputStream_string::new(),
        foreach DirName in DirPath do
            S1:write("\\", DirName)
        end foreach,
        DirPathAsString = S1:getString().

%=====================================================================================================
% getName
%=====================================================================================================
clauses
    getName(ODBCConnection, Dir) = Name :-
        tuple(Name, _, _) = getDir(ODBCConnection, Dir).

%=====================================================================================================
% Get parent dir
%=====================================================================================================
clauses
    getParent(ODBCConnection, Dir) = Parent :-
        tuple(_, Parent, _) = getDir(ODBCConnection, Dir).

%=====================================================================================================
% doesExist
%=====================================================================================================
clauses
    doesExist(ODBCConnection, Dir) :-
        _ = tryGetDir(ODBCConnection, Dir).

%=====================================================================================================
% checkExist
%=====================================================================================================
clauses
    checkExist(ODBCConnection, Dir) :-
        _ = getDir(ODBCConnection, Dir).

%=====================================================================================================
% getSubDir
%=====================================================================================================
clauses
    getSubDir(ODBCConnection, Parent, Name) = SubDir :-
        Subdir = tryGetSubDirID(ODBCConnection, Name, Parent)
        orelse
        serviceException::userErrorf("Folder with the name '%' doesn't exist", Name).

%=====================================================================================================
% tryGetSubDirID
%=====================================================================================================
class predicates
    tryGetSubDirID : (odbcConnection, string Name, integer Dir) -> integer SubDir determ.
clauses
    tryGetSubDirID(ODBCConnection, Name, Dir) = SubDir :-
        SubDirSet = tryGetSubDirs(ODBCConnection, Dir),
        SubDir in SubDirSet,
        tuple(Name, _, _) = tryGetDir(ODBCConnection, SubDir)
        orelse
        fail.

%=====================================================================================================
% tryGetSubDirIDCaseInsensitive
%=====================================================================================================
class predicates
    tryGetSubDirIDCaseInsensitive : (odbcConnection, string Name, integer Dir) -> integer SubDir determ.
clauses
    tryGetSubDirIDCaseInsensitive(ODBCConnection, Name, Dir) = SubDir :-
        SubDirSet = tryGetSubDirs(ODBCConnection, Dir),
        SubDir in SubDirSet,
        tuple(OriginalName, _, _) = tryGetDir(ODBCConnection, SubDir),
        equal = string::compareIgnoreCase(Name, OriginalName)
        orelse
        fail.

%=====================================================================================================
% getDirByPath  notation ..\..\d1\d2 is allowed
%=====================================================================================================
clauses
    getDirByPath(ODBCConnection, FromDir, Path) = SubDir :-
        SubDir = tryGetDirByPath(ODBCConnection, FromDir, Path)
        orelse
        serviceException::userErrorf("Folder with the path '%' doesn't exist", string::concatWithDelimiter(Path, "/")).

clauses
    tryGetDirByPath(_, Dir, []) = Dir :-
        !.

    tryGetDirByPath(ODBCConnection, Dir, [".." | Tail]) = ResultDir :-
        !,
        Parent = getParent(ODBCConnection, Dir),
        ResultDir = tryGetDirByPath(ODBCConnection, Parent, Tail).

    tryGetDirByPath(ODBCConnection, Dir, [PathElement | Tail]) = ResultDir :-
        ChildDir = tryGetSubDirIDCaseInsensitive(ODBCConnection, PathElement, Dir),
        ResultDir = tryGetDirByPath(ODBCConnection, ChildDir, Tail).

clauses
    tryGetDirByPathForImport(_, Dir, []) = Dir :-
        !.

    tryGetDirByPathForImport(ODBCConnection, Dir, [".." | Tail]) = ResultDir :-
        !,
        ResultDir = tryGetDirByPathForImport(ODBCConnection, Dir, Tail).

    tryGetDirByPathForImport(ODBCConnection, Dir, [PathElement | Tail]) = ResultDir :-
        ChildDir = tryGetSubDirIDCaseInsensitive(ODBCConnection, PathElement, Dir),
        ResultDir = tryGetDirByPathForImport(ODBCConnection, ChildDir, Tail).

%=====================================================================================================
% checkNoSubdirsExist
%=====================================================================================================
class predicates
    checkNoSubdirsExist : (odbcConnection, integer Dir).
clauses
    checkNoSubdirsExist(ODBCConnection, Dir) :-
        if _ = tryGetSubDirs(ODBCConnection, Dir) then
            serviceException::userError("Folder not empty")
        end if.

%=====================================================================================================
% Validate database content
%=====================================================================================================
class predicates
    validate : (odbcConnection ODBCConnection, userStore UserStore).
clauses
    validate(_ODBCConnection, _UserStore) :-
        !.
        /*
Right now we have a problem since we just delete User records; they should instead have a Validity period!
Also; we might link to applications, that has different usermanagement strategies; the checking of valid users must be done in the usermanagement module
Also; Valid user must be checked in User module - not in this!!!
        KnownUsers = UserStore:getAllUsers(ODBCConnection),
        tuple(DirCache, _) = getCaches(ODBCConnection),
        if tuple(_, tuple(_, _, Owner)) in DirCache and not(Owner in KnownUsers) then
            log::writef(log::error, "wwDirTree refers unknown Users or Owners")
        end if.
*/

%=====================================================================================================
% Export/Import dir permissions
%=====================================================================================================
constants
    dirperm_dirPath = "dirPath".
    dirperm_rootID = "rootID".
    dirperm_User = "User".
    dirperm_Group = "Group".
    dirperm_Added = "permAdded".
    dirperm_Denied = " permDenied".
    dirperm_Permissions = "permissions".

clauses
    export(ODBCConnection, Dirs) = Result :-
        DirsNorm = if -1 in Dirs then collectAllDirs(ODBCConnection) else Dirs end if,
        PermList =
            [ tuple(DirPath, RootID, PermData) ||
                Dir in DirsNorm,
                tuple(DirPath, DirIDs) = getPathEx(ODBCConnection, Dir),
                if DirPath = [] and Dir in [dir_rootwsid, dir_rootwtid, dir_rootusersid, dir_rootresid] then
                    RootID = Dir
                else
                    DirIDs = [FirstDirID | _],
                    RootID = getParent(ODBCConnection, FirstDirID)
                end if,
                DirPermissions = dirPermissions::get(ODBCConnection, Dir),
                PermData =
                    [ tuple(UserOrGroupName, UserOrGroup, PermissionsAdded, PermissionsDenied) ||
                        tuple(SpecificPermissions, _, UserOrGroupNames) = DirPermissions,
                        p(UserID, PermissionsAdded, PermissionsDenied) in SpecificPermissions,
                        tuple(UserID, UserOrGroupNameTemp) in UserOrGroupNames,
                        if UserID > 0 then
                            UserOrGroup = dirperm_User,
                            try
                                User = userStore:getUserById(ODBCConnection, UserID),
                                UserOrGroupName = User:eMail
                            catch _ do
                                fail
                            end try
                        else
                            UserOrGroup = dirperm_Group,
                            UserOrGroupName = UserOrGroupNameTemp
                        end if
                    ]
            ],
        Result =
            [ o(O) ||
                tuple(DirPath, RootID, Permissions) in PermList,
                O = jsonObject::new(),
                O:set_array(dirperm_dirPath, [ s(D) || D in DirPath ]),
                O:set_integer(dirperm_rootID, RootID),
                ObjPermList =
                    [ o(ODirPerm) ||
                        tuple(UserOrGroupName, UserOrGroup, PermissionsAdded, PermissionsDenied) in Permissions,
                        ODirPerm = jsonObject::new(),
                        ODirPerm:set_string(UserOrGroup, UserOrGroupName),
                        ODirPerm:set_integer(dirperm_Added, convert(integer, PermissionsAdded)),
                        ODirPerm:set_integer(dirperm_Denied, convert(integer, PermissionsDenied))
                    ],
                O:set_array(dirperm_Permissions, ObjPermList)
            ].

clauses
    import(ODBCConnection, DirPermissions, User, Override) = Messages :-
        Messages = setM_redBlack::new(),
        foreach o(ODirPermission) in DirPermissions do
            if DirPathJson = ODirPermission:tryGet_array(dirperm_dirPath) and RootID = ODirPermission:tryGet_integer(dirperm_rootID) and
                Permissions = ODirPermission:tryGet_array(dirperm_Permissions)
            then
                DirPath = [ Dir || s(Dir) in DirPathJson ],
                FullDirName = getDirectory(RootID, DirPath),
                if D = tryGetDirByPath(ODBCConnection, RootID, DirPath) then
                    DirID = D
                else
                    DirID = createPath(ODBCConnection, User, RootID, DirPath),
                    Msg = string::format("Directory created: '%s'", FullDirName),
                    Messages:insert(tuple(false, Msg))
                end if,
                SpecificPermissions =
                    [ p(UserOrGroupID, convert(permissions, PermissionsAdded), convert(permissions, PermissionsDenied)) ||
                        o(OPermission) in Permissions,
                        if UserEmail = OPermission:tryGet_string(dirperm_User) then
                            U = userStore:tryGetUserByEmail(ODBCConnection, UserEmail, false),
                            UserOrGroupID = U:id
                        elseif GroupName = OPermission:tryGet_string(dirperm_Group) then
                            try
                                UserOrGroupID = -userStore:getGroupId(ODBCConnection, GroupName)
                            catch _ do
                                Message = string::format("Group does not exist: '%s'", GroupName),
                                Messages:insert(tuple(false, Message)),
                                fail
                            end try
                        else
                            fail
                        end if,
                        PermissionsAdded = OPermission:tryGet_integer(dirperm_Added),
                        PermissionsDenied = OPermission:tryGet_integer(dirperm_Denied)
                    ],
                if tuple(Specific, _, _) = dirPermissions::get(ODBCConnection, DirID) and Specific <> [] and Override = false then
                    Message = string::format("Folder Permissions for '%s' already exist", FullDirName),
                    Messages:insert(tuple(false, Message))
                else
                    dirPermissions::setFromImport(ODBCConnection, DirID, SpecificPermissions),
                    if SpecificPermissions <> [] then
                        Message = string::format("Folder Permissions for '%s' updated", FullDirName),
                        Messages:insert(tuple(false, Message))
                    end if
                end if
            end if
        end foreach.

%=====================================================================================================
% Helpers for Export/Import dir permissions
%=====================================================================================================
class predicates
    collectAllDirs : (odbcConnection ODBCConnection) -> integer* Dirs.
clauses
    collectAllDirs(ODBCConnection) = DirMap:keyList :-
        tuple(DirMap, _) = getCaches(ODBCConnection).

class predicates
    getDirectory : (integer RootNode, string* DirPath) -> string Directory.
clauses
    getDirectory(RootNode, DirPath) = string::concatWithDelimiter([getRootDir(RootNode) | DirPath], "/").

class predicates
    getRootDir : (integer RootDir) -> string RootDirName.
clauses
    getRootDir(dir_rootwsid) = "Workspaces" :-
        !.
    getRootDir(dir_rootwtid) = "Widget Templates" :-
        !.
    getRootDir(dir_rootusersid) = "Users" :-
        !.
    getRootDir(dir_rootresid) = "Resources" :-
        !.
    getRootDir(_) = "Unknown".

end implement dirManager
