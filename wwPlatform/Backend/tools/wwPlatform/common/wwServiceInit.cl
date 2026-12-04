% Copyright PDC

namespace wwPlatform

class wwServiceInit : serviceImplementation
    open core, pfc\serviceImplementation\

constructors
    new : (serviceImplementationSite Site, function{boolean} ServiceExit = defaultServiceExitFalse).

predicates
    installService : (string Key, string DisplayName, string ServiceDescription, string Path, string CMDLine,
        unsigned StartType = service_native::service_auto_start).
    uninstallService : (string Key).
    startService : (predicate Uninitialize, predicate{predicate Pred, string* ParamList} RunAsService, string Key,
        serviceImplementationHost::factory Factory).
    withServiceControlManager : (predicate{pfc\service\serviceControlManager} Action).

predicates
    defaultServiceExitFalse : () -> boolean.

end class wwServiceInit
