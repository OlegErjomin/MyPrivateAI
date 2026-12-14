% Copyright PDC

implement appSettingsCache
    open core

class facts
    settingsCache : mapM{string Key, string Value} := erroneous.

%=====================================================================================================
% Init
%=====================================================================================================
clauses
    init(ODBCConnection) :-
        readCacheFromDB(ODBCConnection).

%=====================================================================================================
% Get value
%=====================================================================================================
clauses
    getKeyValue(Key) = Value :-
        if Value = settingsCache:tryGet(Key) then
        else
            serviceException::internalError("AppSettings; unknown Key: ", Key)
        end if.

%=====================================================================================================
% Is Key exists
%=====================================================================================================
clauses
    keyExist(Key) :-
        _Value = settingsCache:tryGet(Key).

%=====================================================================================================
% Get value list
%=====================================================================================================
clauses
    getKeyValues(KeyList) = KeyValueList :-
        if KeyList = [] then
            KeyValueList = [ X || X in settingsCache ]
        else
            KeyValueList =
                [ tuple(Key, Value) ||
                    Key in KeyList,
                    if Value = settingsCache:tryGet(Key) then
                    else
                        serviceException::internalError("getKeyValues: unknown key: ", Key)
                    end if
                ]
        end if.

%=====================================================================================================
% Set value for a given key
%=====================================================================================================
clauses
    setKeyValue(Key, Value) :-
        settingsCache:set(Key, Value).

%=====================================================================================================
% Reload app settings table
%=====================================================================================================
constants
    sql_GetAllSettings = "SELECT Name, JSONValue FROM wwAppSettings".

clauses
    readCacheFromDB(ODBCConnection) :-
        if isErroneous(settingsCache) then
            settingsCache := mapM_redBlack::new()
        else
            settingsCache:clear()
        end if,
        Stmt = ODBCConnection:execDirect(sql_GetAllSettings),
        foreach Stmt:fetch_nd() do
            Name = Stmt:getColumnValue_string(1),
            Value = Stmt:getColumnValue_string(2),
            settingsCache:set(Name, Value)
        end foreach.

end implement appSettingsCache
