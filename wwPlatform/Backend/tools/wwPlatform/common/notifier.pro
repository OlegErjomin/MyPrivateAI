% Copyright (c) Prolog Development Center A/S

implement dbTableUpdateCounter
    open core, pfc\log

class facts
    appContext : appContext := erroneous.
    notificationListeners : mapM{integer NotificationType, predicate{integer Counter}} := mapM_redBlack::new().
    shutdown : boolean := false.
    event : windowsAPI::syncHandle := erroneous.
    controller : boolean := erroneous.

%=====================================================================================================
% Initialize
%=====================================================================================================
clauses
    init(AppContext, AppType) :-
        appContext := AppContext,
        EventName = string::concat("NOTIFIER_EVENT_", fileName::getName(mainExe::getFileName())),
        if string::toLowerCase(AppType) <> "worker" then
            controller := true,
            event := multiThread_native::createEvent(uncheckedConvert(windowsAPI::security_attributes, null), 1, 0, EventName)
        else
            controller := false,
            event := multiThread_native::openEvent(multiThread_native::semaphore_all_access, 0, EventName)
        end if,
        ODBCConnection = appContext:getOdbcConnection(),
        try
            foreach NotificationType in notificationTypes do
                insertNotificationRecord(ODBCConnection, NotificationType)
            end foreach
        finally
            ODBCConnection:disconnect()
        end try,
        _Thread = thread::start(pollLoop).

%=====================================================================================================
% Check DB state to notify the listeners about settings change
%=====================================================================================================
constants
    sql_GetAll = "SELECT Id, Counter FROM wwNotification".

class predicates
    checkDBState : ().
clauses
    checkDBState() :-
        ODBCConnection = appContext:getOdbcConnection(),
        try
            Stmt = ODBCConnection:execDirect(sql_GetAll, []),
            DBKeyList =
                [ tuple(ID, Counter) ||
                    Stmt:fetch_nd(),
                    ID = Stmt:getColumnValue_integer(1),
                    Counter = Stmt:getColumnValue_integer(2)
                ]
        finally
            ODBCConnection:disconnect()
        end try,
        foreach tuple(ID, Counter) in DBKeyList do
            if P = notificationListeners:tryGet(ID) then
                P(Counter)
            end if
        end foreach.

%=====================================================================================================
% Settings synchronization is triggered by the named event for all app instances.
% Only controller app instance resets the event.
% In case if event is not triggered (like in Helpdesk) synchronization happens once per minute
%=====================================================================================================
class predicates
    pollLoop : ().
clauses
    pollLoop() :-
        _ = multiThread_native::waitForSingleObject(event, 60000),
        log::write(log::all, "Synchronize settings"),
        multiThread_native::sleep(200),
        if true = controller then
            _ = multiThread_native::resetEvent(event)
        end if,
        false = shutdown,
        !,
        try
            checkDBState()
        catch _ do
            log::write(log::debug,"checkDBState/dbTableUpdateCounter failed")
        end try,
        pollLoop().

    pollLoop().

%=====================================================================================================
% Insert notification target to DB
%=====================================================================================================
constants
    sql_ExistNotification = "SELECT ID FROM wwNotification WHERE ID=?".

class predicates
    existsNotification : (odbcConnection ODBCConnection, integer ID) determ.
clauses
    existsNotification(ODBCConnection, ID) :-
        Stmt = ODBCConnection:execDirect(sql_ExistNotification, [integer(ID)]),
        Stmt:fetch().

constants
    sql_InsertNotification = "INSERT wwNotification(ID,Counter,Description) SELECT ?,?,?".

class predicates
    insertNotificationRecord : (odbcConnection ODBCConnection, notificationTarget NotificationTarget).
clauses
    insertNotificationRecord(ODBCConnection, n(ID, Counter, Description)) :-
        if not(existsNotification(ODBCConnection, ID)) then
            ODBCConnection:execCommand(sql_InsertNotification, [integer(ID), integer(Counter), string(Description)])
        end if.

%=====================================================================================================
% Register notification target
%=====================================================================================================
clauses
    register(X, Y) :-
        notificationListeners:set(X, Y).

%=====================================================================================================
% Notify subscribers by incrementing DB counter
%=====================================================================================================
constants
    sql_IncrementNotificationCounter = "UPDATE wwNotification SET Counter=Counter+1 WHERE ID=?".

clauses
    notifyAll(NotificationType) :-
        ODBCConnection = appContext:getOdbcConnection(),
        try
            ODBCConnection:execCommand(sql_IncrementNotificationCounter, [integer(NotificationType)]),
            _ = multiThread_native::setEvent(event)
        catch _ do
            log::writef(log::debug, "notifyAll has failed for notification type '%'", NotificationType)
        finally
            ODBCConnection:disconnect()
        end try.

%=====================================================================================================
% Close
%=====================================================================================================
clauses
    close() :-
        shutdown := true,
        if not(isErroneous(event)) then
            _ = multiThread_native::setEvent(event)
        end if.

end implement dbTableUpdateCounter
