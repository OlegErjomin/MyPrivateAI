% Copyright PDC

namespace wwPlatform

implement logsupport
    open core, pfc\log\

constants
    odbcAppender_name = @"pfc\log\odbcAppender".
    dbTableAppender_name = @"pfc\log\dbTableAppender".
    serviceAppender_name = @"pfc\log\serviceAppender".
    consoleAppender_name = @"pfc\log\consoleAppender".
    eventlogAppender_name = @"pfc\log\eventlogAppender".

class facts
    userMap : mapM{multiThread_native::threadID Key, tuple{integer UserID, string UserName}} := mapM_redBlack_cas::new().
    configFile : string := erroneous.
    connectionString : string := erroneous.
    logParams : namedValue* := [].

%=====================================================================================================
% Set connection string
%=====================================================================================================
clauses
    setConnectionString(ConnectionString) :-
        connectionString := ConnectionString.

%=====================================================================================================
% Set log params
%=====================================================================================================
clauses
    setParams(Params) :-
        logParams := Params,
        LogAppenders = log::getAcivatedAppenders(),
        foreach LogAppender in LogAppenders do
            if LogAppender:className = serviceAppender_name or LogAppender:className = odbcAppender_name then
                LogAppender:namedParams := logParams
            end if
        end foreach.

%=====================================================================================================
% Get sequence number
%=====================================================================================================
clauses
    tryGetSequenceNumber() = SequenceNumber :-
        ODBCAppender = list::exists(log::getAcivatedAppenders(), { (A) :- A:className = odbcAppender_name }),
        SequenceNumber = namedValue::tryGetNamed_unsigned(ODBCAppender:namedParams, "sequence").

%=====================================================================================================
% Return tuple(UserID, UserName) for current thread
%=====================================================================================================
clauses
    getUser(UserID, UserName) :-
        tuple(UserID, UserName) = userMap:tryGet(multiThread_native::getCurrentThreadId()) otherwise tuple(-1, "unknown").

clauses
    setUser(UserID, UserName) :-
        ThreadID = multiThread_native::getCurrentThreadId(),
        userMap:set(ThreadID, tuple(UserID, UserName)).

%=====================================================================================================
% Get full config file name
%=====================================================================================================
class predicates
    getFullConfigFileName : (string ConfigFileName) -> string FullConfigFileName.
clauses
    getFullConfigFileName(ConfigFileNameInput) = FullConfigFileName :-
        ConfigFileName = environment::expand(ConfigFileNameInput),
        FullConfigFileName =
            if filename::isAbsolutePath(ConfigFileName) then
                ConfigFileName
            else
                filename::createPath(fileName::getPath(mainExe::getFileName()), ConfigFileName)
            end if.

%=====================================================================================================
% Validate and apply log configuration
%=====================================================================================================
clauses
    validateAndApply(Value, IsService) = Error :-
        try
            JSONObj = jsonObject::fromString(Value),
            if ConfigName = JSONObj:tryGet_string("logconfiguration") then
                if isErroneous(configFile) then
                elseif logconfig::isConfigValid(configFile, ConfigName) then
                    logconfig::loadConfig(configFile, ConfigName),
                    LogAppenders = log::getAcivatedAppenders(),
                    foreach LogAppender in LogAppenders do
                        if LogAppender:className = dbTableAppender_name then
                            LogAppender:connectionString := connectionString
                        elseif LogAppender:className = serviceAppender_name or LogAppender:className = odbcAppender_name then
                            LogAppender:namedParams := logParams
                        elseif LogAppender:className = consoleAppender_name and true = IsService then
                            serviceException::userError("Do not use console to log when running as a service")
                        end if
                    end foreach
                end if
            end if,
            Error = none
        catch _E do
            Error = some(string::format("Illegal logconfiguration: %s", Value))
        end try.

%=====================================================================================================
% Get Log configurations
%=====================================================================================================
clauses
    getLogConfigurations(LogConfigFile) = logconfig::getConfigs(configFile) :-
        configFile := getFullConfigFileName(LogConfigFile).

%=====================================================================================================
% Log to console
%=====================================================================================================
clauses
    logToConsole() :-
        log::close(),
        CA = consoleAppender::new(),
        CA:loglevel := log::all,
        consoleAppender::colorPrefix := "",
        CA:patternlayout := "%date %time %msg",
        log::activateAppender(false, CA).

%=====================================================================================================
% Succeeds if event appender exists for service or console appender exists for app
%=====================================================================================================
clauses
    existAppender(IsService) :-
        Appenders = log::getAcivatedAppenders(),
        AppenderExists = varM_boolean::new(),
        foreach Appender in Appenders do
            if true = IsService then
                if Appender:className = eventlogAppender_name then
                    AppenderExists:setTrue()
                end if
            elseif Appender:className = consoleAppender_name then
                AppenderExists:setTrue()
            end if
        end foreach,
        AppenderExists:isTrue().

end implement logsupport
