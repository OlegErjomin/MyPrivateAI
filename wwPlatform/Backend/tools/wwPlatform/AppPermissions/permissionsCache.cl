% Copyright (c) Prolog Development Center A/S

monitor class permissionsCache
    open core

predicates
    init : (security\userstore UserStore).
    clearUserMap : (odbcConnection).
    clearAll : (odbcConnection).
    getUserPermissions : (odbcConnection, integer UserID) -> integer* Permissions.

end class permissionsCache
