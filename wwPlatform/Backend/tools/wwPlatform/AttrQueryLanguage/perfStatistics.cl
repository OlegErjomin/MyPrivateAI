% Copyright (c) PDC A/S

namespace wwPlatform

class perfStatistics
    open core

predicates
    init : (odbcConnection ODBCConnection).
    logPerformanceStats : (odbcConnection ODBCConnection, string AQL, string SQL, string SQLWithParameters, string Parameters, integer DataSourceID,
        integer UserID, integer WSID, integer64 WidgetID, gmtTimeValue StartTimePerf, real ExecTime, boolean Succeeded,
        dbmanagement::sqlServerType ServerType, string Error = "").
    isLogEnabled : () -> boolean IsEnabled.

end class perfStatistics
