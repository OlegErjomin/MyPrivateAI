% Copyright (c) Prolog Development Center A/S

class logManager
    open core

predicates
    getEventLogger : (string AppName) -> iLog.
    getConsoleLogger : () -> iLog.


end class logManager