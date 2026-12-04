% Copyright PDC

namespace wwPlatform

class tableDispatcher
    open core, httpServerApi

domains
    listnerPredicate = predicate{odbcConnection}.

predicates
    init : (odbcConnection, boolean MultipleServers).
    % @short Initialize.
    % @end
    addListener : (odbcConnection ODBCConnection, string TableName, listnerPredicate Listener).
    % @short Register listeners that receive update notifications for a given Item.
    % @end
    checkCounters : (odbcConnection).
    % @short Check if other processes has updated the DB tables
    % @end
    tableUpdated : (odbcConnection, string TableName).
    % @short Must be called, when code has updated the table.
    % @end
    getTableCounters : (odbcConnection ODBCConnection) -> tuple{string TableName, integer Counter}*.
    % @short Return table counters to client.
    % @end
    setSSEHandler : (requestHandler_sse Handler).
    % @short Set SSE Handler to send table update notifications.
    % @end
    sse_NotifyWorkspaceUpdated : (odbcConnection, integer WSID).

end class tableDispatcher
