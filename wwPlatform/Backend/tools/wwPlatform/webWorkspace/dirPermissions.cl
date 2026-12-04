% Copyright PDC

namespace wwPlatform

class dirPermissions
    open core

constants
    % Define the individual definition flags
    permission_ViewFolder = 1.
    permission_EditOwn = 2.
    permission_EditAll = 4.
    permission_ManageSubfolders = 8.
    permission_All = permission_ViewFolder ++ permission_EditAll ++ permission_ManageSubfolders.
    permission_Max = permission_ViewFolder ++ permission_EditAll ++ permission_ManageSubfolders ++ permission_EditOwn.

domains
    permissions = unsigned.
    specificPermissionTuple = p(integer UserID, permissions PermissionsAdded, permissions PermissionsDenied).
    inheritedPermissionTuple = p(integer UserID, permissions Permissions).

predicates
    init : (odbcConnection, userstore).
    getForUser : (odbcConnection, integer DirId, integer UserID) -> permissions.
    setForUser : (odbcConnection, integer DirID, integer User, permissions, integer CurrentUser).
    isSet : (permissions TestPermission, permissions Permissions) determ.
    errorIfNotSet : (odbcConnection, permissions TestPermission, integer DirId, permissions Permissions).
    checkFolderManagePermission : (odbcConnection, integer DirID, integer User).
    checkFolderSaveNewPermission : (odbcConnection, integer DirID, integer UserId).
    checkFolderViewPermission : (odbcConnection, integer DirID, integer UserId).
    checkWSUpdatePermission : (odbcConnection, integer DirID, integer UserId, integer OldOwner).
    get : (odbcConnection, integer DirID) -> tuple{specificPermissionTuple*, inheritedPermissionTuple*, tuple{integer UserID, string Name}*}.
    set : (odbcConnection, integer DirID, integer CurrentUser, specificPermissionTuple*).
    setFromImport : (odbcConnection, integer DirID, specificPermissionTuple*).
    getNames : (odbcConnection) -> tuple{integer PermissionID, string PermissionName}*.
    getRoles : (odbcConnection) -> tuple{integer RoleID, string RoleName, permissions}*.
    getUsersAndGroups : (odbcConnection) -> tuple{integer UserID, string Name}*.

end class dirPermissions
