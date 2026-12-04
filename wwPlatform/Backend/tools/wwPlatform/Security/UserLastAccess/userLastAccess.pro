% Copyright PDC
%
% @detail
% Stores Last User Access time in DB on regular intervals
%
% @end

namespace wwPlatform

implement userLastAccess
    open core

% Trick to ensure module initialization
class facts
    register : boolean :=
        {  = true :-
            userTokenStore::addUserAccessListener({ (UserID) :- usersWhoHaveAccessed:insert(UserID) }),
            Event = event::createNamed(guid::fromNativeGuid(guid::create()), false, false),
            LoopThread = thread::start({  :- loop(Event) }),
            wwInitialization::addAppExitListener(
                { () :-
                    % set event to 'signaled' state to exit the loop
                    Event:setSignaled(true),
                    _ = LoopThread:wait(),
                    Event:close()
                })
        }()
        [used, immediate].

% Store a set of users who have accesses the system
class facts
    usersWhoHaveAccessed : setM{integer UserID} := setM_redBlack_cas::new().

%=====================================================================================================
% Store Last User Access to DB at regular intervals (Initial attempt is once a minute)
% All users accessing the system obtain the timestamp of saving to the DB
%=====================================================================================================
constants
    loopIntervalInSeconds = 60.

class predicates
    loop : (syncObject Event).
clauses
    loop(Event) :-
        saveLastUserAccessDate(),
        if multiThread_native::wait_timeout = Event:wait(loopIntervalInSeconds * syncObject::oneSecond) then
            loop(Event)
        else
            saveLastUserAccessDate()
        end if.

constants
    sql_updateLastUserAccess = "UPDATE wwUsers SET LastAccessDate=? WHERE UserID in (".

class predicates
    saveLastUserAccessDate : ().
clauses
    saveLastUserAccessDate() :-
        UserList = usersWhoHaveAccessed:asList,
        if UserList <> [] then
            usersWhoHaveAccessed:removeList(UserList),
            SQLCommand = tools::getStringFromIntList(sql_updateLastUserAccess, ")", UserList),
            ODBCConnection = dbManagement::getODBCConnection(),
            try
                ODBCConnection:execCommand(SQLCommand, [gmtTimeValue(time::getCurrentGmtTimeValue())])
            finally
                ODBCConnection:disconnect()
            end try
        end if.

end implement userLastAccess
