% Copyright (c) Prolog Development Center A/S

class defaultinitservice : serviceImplementation
    open core, pfc\serviceImplementation\

constructors
    new : (serviceImplementationSite Site).

predicates
    install : (string Key, string DisplayName, string Path).
    uninstall : (string Key).
    start : (string Key).
    withServiceControlManager : (predicate{pfc\service\serviceControlManager} Action).

end class defaultinitservice