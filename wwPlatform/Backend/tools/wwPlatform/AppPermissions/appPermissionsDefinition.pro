% Copyright PDC

namespace wwPlatform

implement appPermissionsDefinition

class facts
    extPermissionDefinitions : appPermissions::permissionDefinition* := [].

clauses
    appPermissionDefinitions() = list::append(wwPermissionDefinitions, extPermissionDefinitions).

end implement appPermissionsDefinition
