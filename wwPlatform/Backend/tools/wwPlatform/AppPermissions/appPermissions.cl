% Copyright PDC

namespace wwPlatform

class appPermissions
    open core, json

% These constants are global for ALL PDC applications, and shared with the Frontend widgets for checking in GUI!
%See the Permission definition class for text descriptions of the permissions
domains
    permissionID = integer.

constants
    permission_EditEntityModel : permissionID = 1.
    permission_EditThemes : permissionID = 2.
    permission_EditAppSettings : permissionID = 3.
    permission_EditUsersAndGroups : permissionID = 4.
    permission_Export : permissionID = 5.
    permission_EditWorkspaces : permissionID = 6.
    permission_CreateAdminWidgets : permissionID = 7.
    permission_EditGlobalPermission : permissionID = 8.
    permission_ShowMenu : permissionID = 9.
    permission_ShowCommon : permissionID = 10.
    permission_ShowRecent : permissionID = 11.
    permission_ShowMyOwn : permissionID = 12.
    permission_ShowBrowse : permissionID = 13.
    permission_ShowCommonAsMenu : permissionID = 14.
    permission_ShowFavourites : permissionID = 15.
    permission_EditDataPermissions : permissionID = 16.
    permission_EditDataSources : permissionID = 17.
    permission_ShowConfigurableMenu : permissionID = 18.
    permission_EditResources : permissionID = 19.
    permission_ShowMaximize : permissionID = 20.
    permission_ShowCreateWidgetLink : permissionID = 21.
    permission_CreateWorkspaceLink : permissionID = 22.
    permission_LastPermission : permissionID = 22.
    % offset from which applications wrapping wwPlatform must start permission ID range
    permission_maxID : permissionID = 1000.

domains
    permissionDefinition = p(permissionID ID, string Name, string Description).

%Initialize class
predicates
    init : (odbcConnection ODBCConnection, userstore UserStore).

% Predicates for GUI Editing permissions for Uses and Groups
predicates
    getPermissionDefinitions : () -> permissionDefinition* PermissionDefinitionList.
    getUsersAndGroupsForPermission : (odbcConnection ODBCConnection, integer Permission) -> integer* UserOrGroupList.
    getAllPermissions : (odbcConnection ODBCConnection) -> tuple{integer Permission, integer* UserOrGroupList}* PermissionsForUsersAndGroups.
    setUsersAndGroupsForPermission : (odbcConnection ODBCConnection, integer CurrentUser, permissionID Permission, integer* UserOrGroupList).

predicates
    % Succeed if the User has heen granted the requested permission - otherwise fail
    hasPermission : (odbcConnection ODBCConnection, integer User, permissionID Permission) determ.
    % Check that the User has heen granted the requested permission - otherwise Error is invoked!
    checkPermission : (odbcConnection ODBCConnection, integer User, permissionID Permission).
    % Return the users permission to the FrontEnd for permision checking in the frontend.
    getUserPermissions : (odbcConnection ODBCConnection, integer User) -> integer* PermissionList.

predicates
    export : (odbcConnection ODBCConnection) -> jsonValue Result.
    import : (odbcConnection ODBCConnection, jsonValue ImportAsJSON) -> setM{tuple{boolean IsError, string Message}} Result.

end class appPermissions
