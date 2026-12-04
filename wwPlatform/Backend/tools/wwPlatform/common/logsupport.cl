% Copyright PDC

namespace wwPlatform

class logsupport
    open core

predicates
    setConnectionString : (string ConnectionString).
    setParams : (namedValue* Params).
    getLogConfigurations : (string LogConfigFile) -> string* Configs.
    validateAndApply : (string Config, boolean IsService) -> optional{string ErrorMesage}.
    setUser : (integer UserID, string UserName).
    getUser : (integer UserID [out], string UserName [out]).
    logToConsole : ().
    existAppender : (boolean IsService) determ.
    tryGetSequenceNumber : () -> unsigned SsequenceNumber determ.

end class logsupport
