% Copyright (c) Prolog Development Center A/S

implement defaultinitservice
    open core, security\, service_native, pfc\serviceImplementation\

facts
    site : serviceImplementationSite.

clauses
    new(Site) :-
        site := Site,
        initialize().

clauses
    install(Key, DisplayName, Path) :-
        withServiceControlManager({ (SM) :-
            if Name2 = SM:tryGetServiceDisplayName(Key) then
                stdio::writef("Service '%' is already registered (%)\n", Name2, Key)
            else
                Service = SM:createService(Key, DisplayName , service_all_access, service_win32_own_process,  /*service_auto_start*/service_demand_start, service_error_normal, Path),
                Service:close(),
                stdio::writef("Created % (%)\n", DisplayName , Key)
            end if
        }).

clauses
    uninstall(Key) :-
        withServiceControlManager({ (SM) :-
            if DisplayName = SM:tryGetServiceDisplayName(Key) then
                Service = SM:openService(Key, service_all_access),
                Service:delete(),
                stdio::writef("Deleted % (%)\n", DisplayName, Key)
            else
                stdio::writef("Service (%) does not exist\n", Key)
            end if
        }).

    start(Key) :-
        serviceImplementationHost::add(Key, defaultinitservice::new),
        serviceImplementationHost::runHost().

clauses
    withServiceControlManager(Action) :-
        SM = pfc\service\serviceControlManager::new(sc_manager_all_access),
        try
            Action(SM)
        finally
            SM:close()
        end try.

predicates
    initialize : ().
clauses
    initialize() :-
        site:allowPause := true,
        multiThread_native::sleep(300).

clauses
    uninitialize() :-
        multiThread_native::sleep(300).

clauses
    run() :-
        if site:mayProceed(2000, true) then
            mkInfoEvent("Service entry point"),
            DefaultInitialization = defaultinitialization::new(),
            DefaultInitialization:runAsService( site,
                { (_ServiceObject, _AppContext, _, _) :-
                    % Specific package initialization
                    succeed
                })
        end if.


%=====================================================================================================
% For debugging: mkInfoEvent logs info to log.txt file (not used currently)
%=====================================================================================================
predicates
    mkInfoEvent : (string Format [formatString], ...).

clauses
    mkInfoEvent(Format, ...) :-
        O = outputStream_file::appendUtf8(string::format(@"%s\log.txt", fileName::getPath(mainExe::getFileName()))),
        TID = multiThread_native::getCurrentThreadId(),
        O:writef("%04 %: ", tick, TID),
        O:writef(Format, ...),
        O:nl,
        O:close().

class properties
    tick : integer (o).

clauses
    tick() = math::ceil((((D*24+H)*60+M)*60+S)*100) :-
        I = timeInterval::new(startTime, time::new()),
        I:getIntervalDetailed(D, H, M, S).

class facts
    startTime : gmtTime := time::new().

end implement defaultinitservice