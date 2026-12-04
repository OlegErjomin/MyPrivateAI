% Copyright PDC

monitor class appSettingsCache
    open core

predicates
    init : (odbcConnection ODBCConnection).
    readCacheFromDB : (odbcConnection ODBCConnection).
    keyExist : (string Key) determ.
    getKeyValue : (string Key) -> string Value.
    setKeyValue : (string Key, string Value).
    getKeyValues : (string* Key) -> tuple{string Key, string Value}*.

end class appSettingsCache
