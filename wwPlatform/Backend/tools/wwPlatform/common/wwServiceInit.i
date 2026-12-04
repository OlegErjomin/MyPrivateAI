% Copyright PDC

interface defaultserviceinitialization
    open core, pfc\serviceImplementation\

predicates
    installService : (string Key, string DisplayName, string Path).
    uninstallService : (string Key).
    withServiceControlManager : (predicate{pfc\service\serviceControlManager} Action).
    startService : (defaultinitialization This, string Key, serviceImplementationHost::serviceImplementationFactory Factory).

end interface defaultserviceinitialization
