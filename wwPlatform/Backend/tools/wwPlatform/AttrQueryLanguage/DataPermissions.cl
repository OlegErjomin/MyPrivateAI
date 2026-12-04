% Copyright PDC

namespace wwPlatform

class dataPermissions
    open core, json

predicates
    init : (odbcConnection, userstore).

constants
    createPermission = 8.
    readPermission = 4.
    updatePermission = 2.
    deletePermission = 1.

domains
    returnUserDataPermission = tuple{aql::expression AQLFilterExpression, boolean AccessGranted}.

% Predicates for the Frontend Service METHODS
predicates
    getDataPermissionDef : (odbcConnection, integer DataPermissionID)
        -> tuple{jsonValue* EntityList, string Title, unsigned CRUD, jsonValue* DataFilter} DataPermissionDefinition.
    getAllDataPermissions : (odbcConnection, integer DataSourceID)
        -> tuple{integer DataPermissionGroupID, string Title, integer* UserAndGroupsList, string** UserAttributeRefList}* DataPermissionDefinitions.
    insertDataPermissionDefList : (odbcConnection, integer DataSourceID, string* EntityLlist, string Title, unsigned CRUD,
        optional{jsonValue*} DataFilter, integer CurrentUser) -> integer DataPermissionID.
    updateDataPermissionDefByUser : (odbcConnection, integer DataPermissionGroupID, string* EntityList, optional{string} Title,
        optional{integer} CRUD, optional{jsonValue*} DataFilter, integer CurrentUser).
    deleteDataPermissionDefByUser : (odbcConnection, integer DataPermissionGroupID).
    getUsersForDataPermission : (odbcConnection, integer DataPermissionID) -> tuple{integer* UserOrGroupList, string** UserAttributeRefList}.
    setUsersForDataPermission : (odbcConnection, integer DataPermissionGroupID, integer* UserOrGroupList, string** UserAttributerefList,
        integer CurrentUser).
    exportDataPermissions : (odbcConnection OdbcConnection, integer* DataSourceIDList) -> jsonValue ExportJSON.
    importDataPermissions : (odbcConnection OdbcConnection, jsonValue ImportAsJSON, integer CurrentUser, boolean Override)
        -> setM{tuple{boolean IsError, string Message}} Result.

% Predicate used by the AQL to calculate Filter and  Data Permission for a User
predicates
    getUserDataPermissionsForEntity : (odbcConnection, integer User, integer DataSourceId, string Entity, unsigned AccessMode)
        -> aql::expression AQLFilterExpression.
    getUserFilterForRead : (odbcConnection, integer User, integer DataSourceID, string* ReferedEntities) -> aql::expression AQLFilterExpression.

end class dataPermissions
