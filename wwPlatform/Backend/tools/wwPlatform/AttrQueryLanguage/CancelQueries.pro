% Copyright PDC

namespace wwPlatform

implement cancelQueries
    open core

class facts
    cs : criticalSection := criticalSection::new() [immediate].
    registeredQueries : multiMapM{integer UserId, tuple{time QueryTime, odbcStatement Stmt}} := multiMapM_redBlack::new().
    cancelledQueries : mapM{integer UserId, time QueryTime} := mapM_redBlack_cas::new().

clauses
    registerQuery(UserId, Query) :-
        cs:enter(),
        registeredQueries:insert(UserId, Query),
        cs:leave().

clauses
    unregisterQuery(UserId, Query) :-
        cs:enter(),
        registeredQueries:remove(UserId, Query),
        cs:leave().

clauses
    cancelQuery(UserId) :-
        if not(isQueryCanceled(UserId)) then
            CancelTime = time::now(),
            cancelledQueries:set(UserId, CancelTime),
            cs:enter(),
            StmtList =
                [ Stmt ||
                    tuple(QueryTime, Stmt) = registeredQueries:get_nd(UserId),
                    QueryTime:gmtTimeValue < CancelTime:gmtTimeValue
                ],
            cs:leave(),
            foreach Stmt in StmtList do
                try
                    Stmt:cancel()
                catch _ do
                    succeed
                end try
            end foreach,
            cs:enter(),
            registeredQueries:removeKey(UserId),
            cs:leave(),
            cancelledQueries:removeKey(UserId)
        end if.

clauses
    checkCancelQuery(UserID, QueryTime) :-
        CancelTime = cancelledQueries:tryGet(UserId),
        QueryTime:gmtTimeValue < CancelTime:gmtTimeValue,
        !,
        serviceException::serviceQueryCanceled("Query was canceled").
    checkCancelQuery(_, _).

class predicates
    isQueryCanceled : (integer UserId) determ.
clauses
    isQueryCanceled(UserID) :-
        _ = cancelledQueries:tryGet(UserId).

end implement cancelQueries
