% Copyright PDC

namespace wwPlatform

namespace wwPlatform

class appPermissionsDefinition
    open appPermissions

properties
    appPermissionDefinitions : permissionDefinition* (o).
    % @short union of wwPermissionDefinitions and external defined Permissions from other applications using wwPlatform
    % @end
    extPermissionDefinitions : permissionDefinition*.
    % @short set permissions defined in external program using wwPlatform
    %@end

constants
    wwPermissionDefinitions : permissionDefinition* =
        [
            p(permission_EditEntityModel, "EditEntityModel", "Edit Entity Model"),
            p(permission_EditThemes, "EditThemes", "Edit Themes"),
            p(permission_EditAppSettings, "EditAppSettings", "Change Global Settings"),
            p(permission_EditUsersAndGroups, "EditUsersAndGroups", "Edit Users and Groups"),
            p(permission_Export, "Export", "Export Entity model, Workspaces or Themes"),
            p(permission_EditWorkspaces, "EditWorkspaces", "Edit Workspaces and Widgets"),
            p(permission_CreateAdminWidgets, "CreateAdminWidgets", "Create Administrative Widgets"),
            p(permission_EditGlobalPermission, "EditGlobalPermissions", "Edit Global Permissions"),
            p(permission_ShowMenu, "ShowMenu", "Show menu"),
            %p(permission_ShowCommon, "ShowCommon", "Show 'Common' menu"), % OBSOLETE
            p(permission_ShowRecent, "ShowRecent", "Show 'Recent' menu"),
            p(permission_ShowMyOwn, "ShowMyOwn", "Show 'My Folder' menu"),
            p(permission_ShowBrowse, "ShowBrowse", "Show 'Browse' menu"),
            p(permission_ShowConfigurableMenu, "ShowConfigurableMenu", "Show Configurable menu"),
            p(permission_ShowCommonAsMenu, "ShowCommonAsMenu", "Show WS list as Menu"),
            p(permission_ShowFavourites, "ShowFavourites", "Show 'Favorite' menu"),
            p(permission_EditDataPermissions, "EditDataPermissions", "Edit Data Permissions"),
            p(permission_EditDataSources, "EditDataSources", "Edit Data Sources"),
            p(permission_EditResources, "EditResources", "Edit Resources"),
            p(permission_ShowMaximize, "ShowMaximize", "Show Maximize/Full Screen"),
            p(permission_ShowCreateWidgetLink, "ShowCreateWidgetLink", "Show Create Widget Link"),
            p(permission_CreateWorkspaceLink, "CreateWorkspaceLink", "Create Workspace Link")
        ].

end class appPermissionsDefinition
