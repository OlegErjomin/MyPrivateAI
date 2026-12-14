% Copyright (c) Prolog Development Center A/S

class dbTableUpdateCounter
    open core

domains
    notificationTarget = n(integer ID, integer Counter, string Description).

constants
    notifyAppSettings = 1.
    notifyAppPermissions = 2.

constants
    notificationTypes : notificationTarget* = [n(notifyAppSettings, 0, "Application Settings"), n(notifyAppPermissions, 0, "Application Permissions")].

predicates
    init : (appContext AppContext, string AppType).
    % @short Initialize.
    % @end

    close : ().
    % @short Close.
    % @end

    register : (integer NotificationType, predicate{integer Counter}).
    % @short Register listeners that receive notifications for a given notification type.
    % @end

    notifyAll : (integer NotificationType).
    % @short Issue notification for a given notification type.
    % @end

end class dbTableUpdateCounter