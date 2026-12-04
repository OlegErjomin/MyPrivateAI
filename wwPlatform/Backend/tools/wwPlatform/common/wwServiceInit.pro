% Copyright PDC

namespace wwPlatform

implement wwServiceInit
    open core, service_native, pfc\serviceImplementation\, pfc\log\

class facts
    uninitPred : predicate := succeed.
    runAsServicePred : predicate{predicate Pred, string* ParamList} := { (_, _) }.

facts
    site : serviceImplementationSite.
    serviceExit : function{boolean}.

%=====================================================================================================
% Service-related predicates: install/uninstall/start
%=====================================================================================================
clauses
    withServiceControlManager(Action) :-
        try
            SM = pfc\service\serviceControlManager::new(sc_manager_all_access),
            Action(SM),
            SM:close()
        catch _ do
            log::write(log::info, "Only Administrator can install/uninstall service"),
            windowsAPI::exitProcess(1)
        end try.

clauses
    installService(Key, DisplayName, ServiceDescription, AppFullName, CMDLine, StartType) :-
        withServiceControlManager(
            { (SM) :-
                if Name2 = SM:tryGetServiceDisplayName(Key) then
                    log::writef(log::error, "Service '%' is already registered (%)\n", Name2, Key)
                else
                    PathWithParameters = string::concat(AppFullName, " ", CMDLine),
                    Service =
                        SM:createService(Key, DisplayName, service_all_access, service_win32_own_process, service_demand_start, service_error_normal,
                            PathWithParameters),
                    Service:description := ServiceDescription,
                    Service:startType := StartType,
                    Service:close(),
                    log::writef(log::info, "Successfully installed % Service.\n", Key)
                end if
            }).

clauses
    uninstallService(Key) :-
        withServiceControlManager(
            { (SM) :-
                if _DisplayName = SM:tryGetServiceDisplayName(Key) then
                    Service = SM:openService(Key, service_all_access),
                    try
                        _ = Service:stop(),
                        multiThread_native::sleep(2000)
                    catch _ do
                        succeed
                    end try,
                    Service:delete(),
                    log::writef(log::info, "Successfully uninstalled % Service.\n", Key)
                else
                    log::writef(log::error, "Service (%) does not exist\n", Key)
                end if
            }).

clauses
    startService(Uninit, RunAsService, Key, Factory) :-
        Configurator = { (_) },
        uninitPred := Uninit,
        runAsServicePred := RunAsService,
        serviceImplementationHost::register(serviceImplementationHost::descriptor(Key, "", Factory, Configurator)),
        serviceImplementationHost::runHost().

clauses
    uninitialize() :-
        uninitPred().

clauses
    new(Site, ServiceExit) :-
        site := Site,
        serviceExit := ServiceExit,
        site:allowPause := true.

predicates
    waitServiceToStop : ().
clauses
    % allows the service to be stopped/paused/resumed
    waitServiceToStop() :-
        if site:mayProceed(1000, true) and false = serviceExit() then
            waitServiceToStop()
        end if.

clauses
    defaultServiceExitFalse() = false.
%=====================================================================================================
% Service entry point
%=====================================================================================================

clauses
    run() :-
        runAsServicePred(waitServiceToStop, site:argList).

end implement wwServiceInit
