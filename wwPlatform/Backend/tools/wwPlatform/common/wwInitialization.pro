% Copyright PDC

namespace wwPlatform

implement wwInitialization
    open core, wwPlatform, pfc\log\, appSettings, appPermissions, httpServerApi

facts
    base_url : string := erroneous.
    internal_url : string := erroneous.
    sse_url : string := "/sse/".
    url_pathDOS : string := erroneous.
    redirectToHTTPS : boolean := false.
    contentCompressor : contentCompress := erroneous.
    imageStorage : imageStorage := erroneous.
    url_server : string := @"https://*:443".
    url_path : string := "".
    % Example: "/HelpdeskDashboard/"
    db_connectionString : string := erroneous.
    clientPath : string := @"..\frontend\".
    % Usertokens expires in 15 minutes - if not redefined in config file
    accessTokenTimeout : unsigned := 15 * 60.
    % Refresh tokens expires in 90 days - if not redefined in config file
    refreshTokenTimeout : unsigned := 90 * 24 * 60 * 60.
    % Idle timeout in 7 days - if not specified in config
    idleTimeout : unsigned := 7 * 24 * 60 * 60.
    compress_content : boolean := true.
    compress_threshold : integer := 16384.
    compress_root_path : string := erroneous.
    imageStoragePath : string := erroneous.
    userStore : userstore := erroneous.
    samlFederationConfig : string := "".
    openIDConfig : string := "".
    appType : string := "ControllerAndWorker".
    appName : string := erroneous.
    serviceName : string := erroneous.
    onPost : requesthandler_stream::postProcessor := onPostDefault.
    appDescription : string := "".
    dbConnectionStringInitialization : predicate{string} := {  :- succeed }.
    autoUpgradeOK : boolean := false.
    generateParameterizedSQL : boolean := true.
    command : commandLineParser := commandLineParser::new() [constant].
    onStartCallback : startCallback := {  :- succeed }.
    onEndCallback : predicate := succeed.
    onInitCallback : predicate{odbcConnection} := {  :- succeed }.
    onSettingsCallback : appCallback := {  = _ :- fail }.
    onAppSpecificAddPredefinedEntity : entityModel::appSpecificAddPredefinedEntity* := [].
    appSpecificServiceInit : predicate{wwService} := {  :- succeed }.
    addPredefEntities : dataSources::addPredefEntitiesPred := erroneous.
    logConfigFile : string := erroneous.
    logConfigName : string := erroneous.
    selectedLoggerName : string := erroneous.
    multipleServers : boolean := false.
    dbImportFileName : string := erroneous.
    wsImportPath : string := "".
    wtImportPath : string := "".
    resImportPath : string := "".
    override : boolean := false.
    userName : string := "".
    cmdLine : string := erroneous.
    project : string := "wwPlatform".
    customer : string := "PDC".
    session : httpServerApi\session := erroneous.
    diagService : wwService := wwService::new().
    authorizerService : wwService := wwService::new().
    normalService : wwService := wwService::new().
    fileHandler : requestHandler_stream := erroneous.
    resourceHandler : requestHandler_stream := erroneous.
    exportHandler : requestHandler_stream := erroneous.
    importHandler : requestHandler_stream := erroneous.
    sseHandler : requestHandler_sse := erroneous.
    wsGUID : string := guid::fromNativeGuid(guid::create()).
    wsQueueName : string := erroneous.
    useDefaultConsoleLogging : boolean := true.
    exceptionHandler : predicate{exception::traceId} := erroneous.
    saveToFiles : boolean := false.
    maxURLLen : byteCount := 16 * 1024.
    isDebugBuild : boolean := false.
    useSSENotifications : boolean := false.
    cleanup : disposable := disposable::new(succeed).
    %logSQLActivity : boolean := false.
    nonce : string := erroneous.
%=====================================================================================================
% Parse "-Service" options
%=====================================================================================================

domains
    serviceAction = install; uninstall.

class predicates
    getServiceAction : (string Argument) -> serviceAction Action.
clauses
    getServiceAction("install") = install :-
        !.
    getServiceAction("uninstall") = uninstall :-
        !.
    getServiceAction(_) = _ :-
        exception::raise_definiteUser("Wrong argument for -Service (must be install or uninstall)").

%=====================================================================================================
% Parse "-LogConfig" option
%=====================================================================================================
predicates
    loadConfigFile : (string ConfigFileName, string ConfigName).
clauses
    loadConfigFile(ConfigFileName, ConfigName) :-
        try
            environment::setVariable("AppName", appName),
            logConfig::loadConfig(ConfigFileName, ConfigName),
            LogAppenders = log::getAcivatedAppenders(),
            foreach LogAppender in LogAppenders do
                if LogAppender:className = @"pfc\log\dbTableAppender" then
                    LogAppender:connectionString := db_connectionString
                end if
            end foreach
        catch TraceId do
            if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                exception::raise_definiteUser(ErrorMessage)
            end if
        end try.

%=====================================================================================================
% Register event messages
%=====================================================================================================
predicates
    registerEventMessages : (string EventSource, string EventMessagesFileName).
clauses
    registerEventMessages(EventSource, EventMessagesFileName) :-
        try
            RegistryKeyName = string::concatWithDelimiter(["System", "CurrentControlSet", "Services", "EventLog", "Application", EventSource], @"\"),
            if not(registry::existKey(registry::localMachine, RegistryKeyName)) then
                registry::createKey(registry::localMachine, RegistryKeyName)
            end if,
            FullFilename =
                if filename::isAbsolutePath(EventMessagesFileName) then
                    EventMessagesFileName
                else
                    filename::createPath(filename::getPath(mainExe::getFilename()), EventMessagesFileName)
                end if,
            if not(file::existExactFile(FullFilename)) then
                ErrorMessage = string::format("Event Messages file '%s' not found.", FullFilename),
                reportError(log::error, ::null, ErrorMessage),
                windowsAPI::exitProcess(1)
            else
                registry::setValue(registry::localMachine, RegistryKeyName, [namedValue("EventMessageFile", string(FullFilename))]),
                log::writef(log::info, "Event log messages file (%) registered successfully", FullFilename)
            end if
        catch _TraceId do
            log::write(log::error, "Event registration failed. Run command in administrator mode"),
            windowsAPI::exitProcess(1)
        end try.

%=====================================================================================================
% Get app name
%=====================================================================================================
class predicates
    getAppName : () -> string AppName.
clauses
    getAppName() = AppName :-
        AppName = fileName::getName(mainExe::getFileName()).

%=====================================================================================================
% Store command to run after cmdline parsing completed, will store max. one command
% Examples: service install, create DB, upgrade DB, run SQL script
%=====================================================================================================
class facts
    commandToRun : (runnable Action, string CmdDescription).

class predicates
    setCommandToRun : (runnable Action, string CmdDescription).
clauses
    setCommandToRun(X, CmdDescription) :-
        if not(commandToRun(_, _)) then
            assert(commandToRun(X, CmdDescription))
        elseif commandToRun(_, CmdDescription1) then
            Error = string::format("Only one command can be specified at a time, two was specified: %, %", CmdDescription1, CmdDescription),
            exception::raise_definiteUser(Error)
        end if.

%=====================================================================================================
% Parse command line parameters
%=====================================================================================================
predicates
    parseCommandLineParameters : (string CMDLine, boolean IsService).
clauses
    parseCommandLineParameters(CMDLine, IsService) :-
        if isErroneous(appName) then
            appName := getAppName()
        end if,
        if isErroneous(serviceName) then
            serviceName := getAppName()
        end if,
        %Prepare Commandline parser
        AppNameText = string::concat("DisplayName of service. Default: \"", appName, "\""),
        AppDescrText = string::concat("Description for service. Default: \"", appDescription, "\""),
        AppServiceName = string::concat("Service name. Default: \"", appName, "\""),
        CLP = command,
        CLP:acceptEmpty := true,
        CLP:commandLineDescription := "[options]",
        CLP:addOption_help("-?"),
        CLP:addOption_help("-h"),
        CLP:addOption_0("-CompressOff", "Turn off content compression", {  :- compress_content := false }),
        CLP:addOption_0("-ParamSQLOff", "For debug purpose", {  :- generateParameterizedSQL := false }),
        CLP:addOption_0("-AutoUpgradeDb", "Auto Upgrade DB", {  :- autoUpgradeOK := true }),
        CLP:addOption_0("-MultipleServers", "Multiple servers", {  :- multipleServers := true }),
        CLP:addOption_1("-FrontEndPath", @<Location of frontend files. Default: "..\\frontend\\">, "Path", { (Path) :- clientPath := Path }),
        CLP:addOption_1("-DB", "Connection string. Example: \"Driver={ODBC Driver 11 for SQL Server};Server=svrMSSQL.pdc.xx,1435;Database=MyDB\"",
            "string",
            { (DB) :-
                db_connectionString := DB,
                if _ = string::search(DB, "{SQL Server}") then
                    ErrorMessage = "ODBC Driver 11 for SQL Server or later is required to access the Dashboard DB.",
                    log::writef(log::error, ErrorMessage),
                    exception::raise_definiteUser(ErrorMessage)
                end if,
                datasources::addConfigDatasource("Default", DB),
                dbConnectionStringInitialization(DB)
            }),
        CLP:addOption_1("-URLServer", "Example: \"http://+:80\". Default: \"https://*:443\"", "string", { (X) :- url_server := X }),
        CLP:addOption_0("-DoHTTPtoHTTPSredirect", "Do HTTP redirect.", {  :- redirectToHTTPS := true }),
        CLP:addOption_1("-URLPath", "Example: \"/Dashboard/\"", "string", { (X) :- url_path := X }),
        CLP:addOption_1("-InternalURLPath", "Example: \"/PDCInternal/\"", "string", { (X) :- internal_url := X }),
        CLP:addOption_1("-SSEURLPath", "Example: \"/sse/\"", "string", { (X) :- sse_url := X }),
        CLP:addOption_1("-AppType", "Controller|Worker|Both", "Type", { (X) :- appType := X }),
        CLP:addOption_1("-AppName", AppNameText, "string",
            { (X) :-
                appName := X,
                logConfig::appName := appName
            }),
        CLP:addOption_1("-AppDescription", AppDescrText, "string", { (X) :- appDescription := X }),
        CLP:addOption_1("-ServiceName", AppServiceName, "string", { (X) :- serviceName := X }),
        CLP:addOption_2("-LogConfig", "Specify log configuration file and log configuration name.", "ConfigFileName", "ConfigName",
            { (ConfigFileName, ConfigName) :-
                FullConfigFileName =
                    if filename::isAbsolutePath(ConfigFileName) then
                        ConfigFileName
                    else
                        filename::createPath(filename::getPath(mainExe::getFilename()), ConfigFileName)
                    end if,
                logConfigFile := FullConfigFileName,
                logConfigName := ConfigName,
                if logconfig::isConfigValid(FullConfigFileName, ConfigName) then
                    loadConfigFile(FullConfigFileName, ConfigName)
                else
                    ErrorMessage =
                        string::format("Check if '%' log configuration file exists and '%' log configuration is defined", FullConfigFileName,
                            ConfigName),
                    exception::raise_definiteUser(ErrorMessage)
                end if
            }),
        CLP:addOption_0("-UseWWUserManagement", "Turn off Application Specific User Authentication and management", { () :- userStore := erroneous }),
        CLP:addOption_2("-DataSource", "Specify Connection String for a Data Source", "Name", "Connection String",
            { (Name, ConnectionString) :- datasources::addConfigDatasource(Name, ConnectionString) }),
        CLP:addOption_2("-Collate", "Specify Collation for a Data Source (Oracle only)", "Name", "Collation",
            { (Name, Collation) :- datasources::addConfigCollation(Name, Collation) }),
        CLP:addOption_2("-VirtualDir", "Specify a virtual directory", "URL", "Directory", { (URL, Dir) :- addVirtualDir(Url, Dir) }),
        CLP:addOption_1("-UseSAMLFederation", "Specify SAML Federation configuration file.", "Path",
            { (X) :-
                if not("" = openIDConfig) then
                    exception::raise_definiteUser("SAML and OpenID authentication can't be used simultaneously")
                else
                    samlFederationConfig := X
                end if
            }),
        CLP:addOption_1("-UseOpenID", "Specify OpenID configuration file.", "Path",
            { (X) :-
                if not("" = samlFederationConfig) then
                    exception::raise_definiteUser("SAML and OpenID authentication can't be used simultaneously")
                else
                    openIDConfig := X
                end if
            }),
        CLP:addOption_1("-MaxURLLength", "Maximum URL length, default is 16384.", "in bytes", { (X) :- maxURLLen := toTerm(X) }),
        CLP:addOption_1("-ImportDb", "Import file", "FileName",
            { (ImportFileName) :-
                if IsService = false then
                    commandType := execAfterModuleInitialization,
                    dbImportFileName := ImportFileName
                end if
            }),
        CLP:addOption_1("-WSImportPath", "Workspace Import Path", "Path",
            { (WSImportPath) :-
                if IsService = false then
                    wsImportPath := WSImportPath
                end if
            }),
        CLP:addOption_1("-WTImportPath", "Widget Templates Import Path", "Path",
            { (WTImportPath) :-
                if IsService = false then
                    wtImportPath := WTImportPath
                end if
            }),
        CLP:addOption_1("-RESImportPath", "Resources Import Path", "Path",
            { (ResImportPath) :-
                if IsService = false then
                    resImportPath := ResImportPath
                end if
            }),
        CLP:addOption_0("-OverrideIfExist", "Override imported objects",
            { () :-
                if IsService = false then
                    override := true
                end if
            }),
        CLP:addOption_1("-UserName", "User name", "User",
            { (UserName) :-
                if IsService = false then
                    userName := UserName
                end if
            }),
        CLP:addOption_0("-CreateDb", "Create database",
            { () :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- dbmanagement::create(db_connectionString) }, "-CreateDb")
                end if
            }),
        CLP:addOption_0("-UpgradeDb", "Upgrade DB",
            { () :-
                % Specify OK to upgrade JSON structures
                if IsService = false then
                    autoUpgradeOK := true,
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- dbmanagement::update(db_connectionString) }, "-UpgradeDb")
                end if
            }),
        CLP:addOption_2("-ConvertWS", "Convert workspaces", "From DataSource", "To DataSource",
            { (FromDS, ToDS) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- dbManagement::convertWorkspaces(db_connectionString, FromDS, ToDS) }, "-ConvertWS")
                end if
            }),
        CLP:addOption_1("-Service", "install|uninstall", "Action",
            { (X) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun(
                        {  :-
                            ServiceAction = getServiceAction(X),
                            ServiceKey = getServiceKey(),
                            if ServiceAction = install then
                                wwServiceInit::installService(ServiceKey, appName, appDescription, mainExe::getFileName(), CMDLine)
                            elseif ServiceAction = uninstall then
                                wwServiceInit::uninstallService(ServiceKey)
                            end if
                        },
                        "-Service")
                end if
            }),
        CLP:addOption_0("-SaveToFiles", "Save to files SQL Tests results", {  :- saveToFiles := true }),
        CLP:addOption_2("-SQLTest", "SQL Test Operations", "run|update|compareResults|-compareSQLExecutionTime", "*|<Test Number>",
            { (Command, Parameter) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun(
                        {  :-
                            LowerCaseCommand = string::toLowerCase(Command),
                            try
                                TestNum = tryToTerm(Parameter) otherwise -1,
                                if LowerCaseCommand = "run" then
                                    compareResults::sqlTestRun(db_connectionString, TestNum, saveToFiles)
                                elseif LowerCaseCommand = "update" then
                                    compareResults::sqlTestUpdate(db_connectionString, TestNum)
                                elseif LowerCaseCommand = "compareresults" then
                                    compareResults::sqlTestCompareResults(db_connectionString, TestNum, saveToFiles)
                                end if
                            catch _ do
                                log::write(log::error, "Error in SQLTest execution")
                            end try
                        },
                        "-SQLTest run|update")
                end if
            }),
        CLP:addOption_1("-separator", "Separator for script file (.sql)", "Separator",
            { (Separator) :-
                if IsService = false then
                    dbManagement::separatorForScriptFile := Separator
                end if
            }),
        CLP:addOption_1("-sqlcmd", "Run script file (.sql)", "FileName",
            { (ScriptFileName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- dbmanagement::runSQLScript(db_connectionString, ScriptFileName, dbmanagement::separatorForScriptFile) },
                        "-sqlcmd")
                end if
            }),
        CLP:addOption_2("-sqlcmdds", "Run script file (.sql) for specified Data Source", "Data Source Name", "FileName",
            { (Name, ScriptFileName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun(
                        {  :-
                            dbmanagement::runDataSourceSQLScript(datasources::getDataSourceConnectionString(Name), ScriptFileName,
                                dbmanagement::separatorForScriptFile)
                        },
                        "-sqlcmdds")
                end if
            }),
        CLP:addOption_1("-RegisterEvents", "Events messages file location", "Event Messages File Name",
            { (EventMessagesFileName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- registerEventMessages(appName, EventMessagesFileName) }, "-RegisterEvents")
                end if
            }),
        CLP:addOption_2("-EMdiff",
            "Specify exported entity model file name (base) and data source name to calculate differences between entity models", "File Name",
            "Data Source Name",
            { (EMFileName, DataSourceName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- entityModel::diff(db_connectionString, EMFileName, DataSourceName, true) }, "-DiffEntityModels")
                end if
            }),
        CLP:addOption_2("-EMFilesDiff", "Specify exported entity models file names (base and new) to calculate differences between entity models",
            "Base File Name", "New File Name",
            { (EMFileNameBase, EMFileNameNew) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- entityModel::diff(db_connectionString, EMFileNameBase, EMFileNameNew, false) }, "-DiffEntityModels")
                end if
            }),
        CLP:addOption_2("-EMAdddiff",
            "Specify exported entity model file name and data source name to add missing entities from the file to the data source", "File Name",
            "Data Source Name",
            { (EMFileName, DataSourceName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- entityModel::addDiff(db_connectionString, EMFileName, DataSourceName, override) }, "-DiffEntityModels")
                end if
            }),
        CLP:addOption_1("-LogName", "Specify configuration name.", "ConfigName",
            { (ConfigName) :-
                if IsService = false then
                    selectedLoggerName := ConfigName,
                    logConfigName := ConfigName,
                    if LogConfigFile = notErroneous(logConfigFile) then
                        if logconfig::isConfigValid(LogConfigFile, ConfigName) then
                            loadConfigFile(LogConfigFile, ConfigName)
                        else
                            exception::raise_definiteUser("Execution terminated due to invalid log configuration")
                        end if
                    end if
                end if
            }),
        CLP:addOption_0("-UseSSENotifications", "Notify clients using ServerSent Events (SSE)", {  :- useSSENotifications := true }),
        CLP:addOption_2("-HTTPResponseHeader", "Specify response header. Example: Content-Security-Policy \"frame-ancestors 'self'\"", "Header Name",
            "Header Value", { (Name, Value) :- addResponseHeader(Name, Value) }),
        CLP:addOption_0("-DebugBuild", "Indicates debug build", {  :- isDebugBuild := true }),
        CLP:addOption_0("-NotificationIncluded", "Notification component include", {  :- succeed }),
        CLP:addOption_0("-groundcost", "Adds Groundcost app permissions",
            {  :- wwPlatform\appPermissionsDefinition::extPermissionDefinitions := groundcostPermissions::permissions }),
        CLP:addOption_1("-Export", "Specify Export config name", "Export config name",
            { (ExportConfigFileName) :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- importExport::exportToFile(db_connectionString, ExportConfigFileName) }, "-Export")
                end if
            }),
        CLP:addOption_0("-ExportNames", "View export names",
            {  :-
                if IsService = false then
                    commandType := execBeforeModuleInitialization,
                    setCommandToRun({  :- importExport::exportNames(db_connectionString) }, "-Export")
                end if
            }),
        %
        if CMDLine = "" then
            ConfigFileName = filename::createPath(fileName::getPath(mainExe::getFileName()), "config.txt"),
            try
                Parameters = string::replaceAll(file::readString(ConfigFileName), "\n", " ")
            catch _ do
                ErrorMessage = "Error loading Default Config File",
                exception::raise_definiteUser(ErrorMessage)
            end try
        else
            Parameters = CMDLine
        end if,
        if some(Message) = CLP:parse(Parameters) then
            if string::hasPrefixIgnoreCase(Message, "error", _) then
                exception::raise_definiteUser(Message)
            else
                exception::raise_definiteUser(Message)
            end if
        elseif [] <> CLP:arguments then
            exception::raise_definiteUser("The Service do NOT allow arguments - only options")
        end if.

%=====================================================================================================
% Save/Get/Delete rpc queue names in registry
%=====================================================================================================
constants
    % Note: request strings must be 4 symbols long
    getQueuesRequest : string = "getq".
    exitRequest : string = "exit".

class predicates
    sendRequestToServer : (string PipeName, string Request) -> pipeStream PipeStream.
clauses
    sendRequestToServer(PipeName, Request) = P :-
        N = pipeStream::makeLocalPipeName(PipeName),
        P = pipeStream::openClient(N),
        P:write(Request),
        P:flush().

predicates
    getQueueNames : (string AppType, string PipeName, string ApiQueueName [out], string ContentQueueName [out]).
clauses
    getQueueNames("worker", PipeName, ApiQueueName, ContentQueueName) :-
        !,
        try
            P = sendRequestToServer(PipeName, getQueuesRequest),
            ApiQueueName = P:readString(38),
            ContentQueueName = P:readString(38),
            wsQueueName := P:readString(38),
            P:close()
        catch TraceId do
            if exception::findException(TraceId, [pipe_exception::pipeIsClosed, fileSystem_api::cannotCreate]) then
                Message = "Controller is not running",
                exception::raise_definiteUser(Message)
            else
                exception::raise_definiteUser("Internal error: worker cannot get queue names")
            end if
        end try.

    getQueueNames(_AppType, _PipeName, "", "").

class predicates
    waitForRequest : (pipeStream::pipeName PipeName, string* QueueNames).
clauses
    waitForRequest(PipeName, QueueNames) :-
        try
            P = pipeStream::openServer(PipeName),
            Request = P:readString(4),
            if Request = getQueuesRequest then
                log::writeString(log::info, Request),
                Names = string::concatList(QueueNames),
                P:write(Names),
                P:flush(),
                P:close(),
                waitForRequest(PipeName, QueueNames)
            elseif Request = exitRequest then
                succeed
            end if
        catch _ do
            exception::raise_user("Impossible to create pipe on a server")
        end try.

class predicates
    saveQueueNames : (string AppType, string PipeName, string* QueueNames).
clauses
    saveQueueNames(AppType, PipeName, QueueNames) :-
        if AppType <> "worker" then
            Pipe = pipeStream::makeLocalPipeName(PipeName),
            _T = thread::start({  :- waitForRequest(Pipe, QueueNames) })
        end if.

%=====================================================================================================
% Register application settings
%=====================================================================================================
predicates
    registerCommonAppSettings : (odbcConnection ODBCConnection).
clauses
    registerCommonAppSettings(ODBCConnection) :-
        if isErroneous(selectedLoggerName) then
            if LogConfigFile = notErroneous(logConfigFile) then
                LogConfigs = logsupport::getLogConfigurations(LogConfigFile),
                DefaultConfig = string::format(@!{"logconfiguration":"%s"}!, list::nth(0, LogConfigs))
            else
                exception::raise_definiteUser("Log cofiguration file not referenced")
            end if
        else
            LogConfigs = [selectedLoggerName],
            DefaultConfig = string::format(@!{"logconfiguration":"%s"}!, selectedLoggerName)
        end if,
        appSettings::init(ODBCConnection, isService()),
        appSettings::register(ODBCConnection,
            [
                setting("GUI/Title", str([default("Dashboard"), maxlength(1024)]),
                    layout("gui", "GUI",
                        help(twolineelem("Browser tab title"), "Text shown in the browser tab and window title for this site. Up to 1024 characters."))),
                setting("GUI/Application Logo",
                    edit([default(""), optlist("height", ["300"]), optlist("width", ["800"]), optlist("editHtmlMarkup", ["true"])]),
                    layout("gui", "GUI",
                        help(twolineelem("Application logo (HTML)"),
                            "HTML markup for the logo in the application frame. The editing area is 800 by 300 pixels. Leave empty for no logo."))),
                setting("GUI/Application Logo Position",
                    select(
                        [
                            optlist("values", ["noshow", "left", "leftFullHeight", "above"]),
                            optlist("display", ["Don't show", "At the Left", "At the Left with full Height", "Above the working space"])
                        ]),
                    layout("gui", "GUI",
                        help(twolineelem("Logo placement"),
                            "Where the logo appears: hidden, at the left of the working area, at the left spanning the full height, or across the top."))),
                setting("GUI/XShowNotifications", bool([default(false)]),
                    layout("gui", "GUI", help(onelineelem("Show Notifications from Backend"), "Show the Notifications received from Backend"))),
                setting("workspace/default", workspace([]),
                    layout("workspace", "Workspace",
                        help(twolineelem("Workspace opened at sign-in"),
                            "The workspace users land on after signing in. It is also the one marked as default in the workspace list."))),
                setting("workspace/myprofile", workspace([]),
                    layout("workspace", "Workspace",
                        help(twolineelem("Workspace behind the profile button"),
                            "Opened by the user-profile button in the toolbar. With nothing selected the button does nothing."))),
                setting("workspace/documentation", workspace([]),
                    layout("workspace", "Workspace",
                        help(twolineelem("Workspace behind the help button"),
                            "Opened by the guide button in the toolbar. With nothing selected the button does nothing."))),
                setting("workspace/mobile_single", str([default("1"), maxlength(5)]),
                    layout("workspace", "Workspace",
                        help(twolineelem("Workspace ID for mobile devices"),
                            "Numeric ID of the single workspace shown when the site runs in one-workspace mode, as it does on phones. Enter the ID, not the name - unlike the three settings above this is a plain text field, not a workspace picker."))),
                setting("logging",
                    multiField([select([optlist("values", LogConfigs), optlist("display", LogConfigs)])],
                        [layout("logconfiguration", "Log Configuration", appSettings::null)], DefaultConfig, logsupport::validateAndApply),
                    layout("logging", "Logging",
                        help(appSettings::null,
                            "Which configuration from LogConfig.xml the server logs through. The list is read from that file at start-up; if the file defines only one configuration this is the only choice.")))
                /* REVISIT:
                setting("logging/LoggingSQLActivity", bool([default(false), apply({ (_, Val) :- logSQLActivity := Val })]),
                    layout("logging", "logging", onelineelem("Log SQL Activity")))
                */
            ]),
        if not(isErroneous(logConfigName)) and not(isErroneous(logConfigFile)) then
            loadConfigFile(logConfigFile, logConfigName)
        end if.

%=====================================================================================================
% App Exit Listener handling
%=====================================================================================================
class facts
    appExitListener : (listener Listener).

clauses
    addAppExitListener(Listener) :-
        assert(appExitListener(Listener)).

clauses
    invokeAppExitListners() :-
        foreach appExitListener(Listener) do
            Listener()
        end foreach.

%=====================================================================================================
% Default initialization functionality
%=====================================================================================================
domains
    commandType =
        noCommand;
        % Examples are dbimport and dbupgrade
        execAfterModuleInitialization;
        % Examples are -service install, dbcreate, runscript
        execBeforeModuleInitialization.

facts
    commandType : commandType := noCommand.

clauses
    runFunctionality(WaitToStop) :-
        if commandToRun(Command, _) then
            Command()
        end if,
        if commandType >< execBeforeModuleInitialization then
            % Polish URL base and Path
            if '/' <> string::tryFrontChar(url_path) then
                url_path := string::concat("/", url_path)
            end if,
            if '/' <> string::tryLastChar(url_path) then
                url_path := string::concat(url_path, "/")
            end if,
            base_url := string::concat(url_server, url_path),
            url_pathDOS := string::replaceAll(url_path, "/", "\\"),
            if not(filename::isAbsolutePath(clientPath)) then
                clientPath := filename::createPath(fileName::getPath(mainExe::getFileName()), clientPath)
            end if,
            %
            logsupport::setConnectionString(db_connectionString),
            logsupport::setParams(
                [
                    namedValue("project", string(project)),
                    namedValue("application", string(appName)),
                    namedValue("version", string("1")),
                    namedValue("customer", string(customer)),
                    namedValue("site", string(url_path))
                ]),
            %
            log::write(log::debug, "Check version."),
            ODBCConnection = dbmanagement::openCheckversion(db_connectionString, autoUpgradeOK, isService(), getServiceKey()),
            try
                tableDispatcher::init(ODBCConnection, multipleServers),
                registerCommonAppSettings(ODBCConnection),
                authTokenProperties::init(ODBCConnection),
                if isErroneous(userStore) then
                    %if openIDConfig = "" and samlFederationConfig = "" then
                    userStore := userStoreSQL::new(ODBCConnection, base_url)
                    %end if
                end if,
                %Collect Entity Model References
                dbmanagement::runSQLInitScripts(ODBCConnection),
                jsonWithAQL::init(),
                menu::init(ODBCConnection, userStore),
                appPermissions::init(ODBCConnection, userStore),
                sessionStore::initialize(ODBCConnection, accessTokenTimeout, refreshTokenTimeout, idleTimeout, userStore, base_url),
                wsManager::init(ODBCConnection, userStore),
                wsHomeDir::init(ODBCConnection, userStore),
                wsFavorities::init(ODBCConnection, userStore),
                wsRecent::init(ODBCConnection, userStore),
                wtManager::init(ODBCConnection, userStore),
                themeManager::init(ODBCConnection),
                dirmanager::init(ODBCConnection, userStore),
                dirPermissions::init(ODBCConnection, userStore),
                resourceManager::init(url_pathDOS, ODBCConnection),
                resourceStreamSupport::init(url_pathDOS, clientPath),
                stateStorage::init(),
                dataPermissions::init(ODBCConnection, userStore),
                timeZones::init(),
                objXRefMap::init(ODBCConnection, userStore),
                entityModel::init(ODBCConnection, onAppSpecificAddPredefinedEntity),
                dataSources::init(ODBCConnection, some(notErroneous(addPredefEntities)) otherwise none),
                perfStatistics::init(ODBCConnection),
                onInitCallback(ODBCConnection),
                %
                jsonWithAQL::checkDataMigration(ODBCConnection, autoUpgradeOK),
                %
                if ImportFileName = notErroneous(dbImportFileName) then
                    dbimport::importFileDuringStartup(ODBCConnection, userStore, userStore::systemUserName, ImportFileName, wsImportPath,
                        wtImportPath, resImportPath, override, handleException)
                else
                    try
                        log::write(log::debug, "Validate dataSources"),
                        ValidateResult = dataSources::validateAllDataSources(ODBCConnection, false),
                        if ValidateResult >< "" then
                            log::write(log::warn, ValidateResult)
                        end if,
                        log::write(log::debug, "DataSources validated")
                    catch _ do
                        succeed
                    end try
                end if,
                %Collect Entity Model References
                jsonWithAQL::terminate()
            finally
                OdbcConnection:disconnect()
            end try,
            %
            if commandType = noCommand then
                normalService:init(appName, isDebugBuild),
                frontendHelper::init(normalService, This),
                diagService:init(appName, isDebugBuild),
                authorizerService:init(appName, isDebugBuild),
                normalService:authorizer := authorizerPred,
                appSettingsWebService::init(normalService, onSettingsCallback, clientPath),
                appPermissionsWebService::init(normalService),
                diagnosticsWebService::init(diagService),
                attrQueryService::init(normalService, generateParameterizedSQL),
                wsManagerWebService::init(normalService, userStore),
                themeManagerService::init(normalService, userStore),
                wtManagerWebService::init(normalService),
                dirManagerWebService::init(normalService),
                dataPermissionsService::init(normalService),
                stateStorageWebService::init(normalService),
                resourceManagerWebService::init(normalService),
                userWebService::init(normalService, userStore),
                errorLogWebService::init(normalService),
                dataSourceService::init(normalService),
                timeZoneService::init(normalService),
                importExportService::init(normalService, userStore),
                menuWebService::init(normalService),
                objXRefMapWebService::init(normalService),
                if ImageStoragePath = notErroneous(imageStoragePath) then
                    imageStorage := imageFileStorage::new(ImageStoragePath),
                    imageWebService::init(normalService, imageStorage)
                end if,
                if compress_content = true then
                    compress_root_path := contentCompress::getDefaultCompressTempFolder(appName, none),
                    contentCompressor := contentCompress::new(compress_root_path, compress_threshold)
                end if,
                appSpecificServiceInit(normalService),
                appType := string::toLowerCase(appType),
                %
                % Initialize HTTP Server
                mainExe::getFileName(_Path, Name),
                PipeName = string::concatWithDelimiter([Name, base_url], @"\"),
                getQueueNames(appType, PipeName, APIQueueName, ContentQueueName),
                httpServer_api::httpInitialize(httpServer_native::http_initialize_server),
                session := httpServerApi\session::new(),
                cleanup:alsoDispose(session),
                %Threadpool = threadpool,
                mainExe::exceptionDumper := handleException,
                % RequestQueue
                UrlGroup = httpServerApi\urlGroup::new(session),
                UrlGroupAPI = httpServerApi\urlGroup::new(session),
                ContentQueueGUID = guid::fromNativeGuid(guid::create()),
                APIQueueGUID = guid::fromNativeGuid(guid::create()),
                %if appType = "controller" then
                %    _RequestQueueController = httpServerApi\requestQueueController::new(QueueGUID),
                %    RequestQueue = httpServerApi\requestQueue::new()
                %else
                if appType = "worker" then
                    RequestQueue = httpServerApi\requestQueue::openQueue(ContentQueueName),
                    RequestQueueApi = httpServerApi\requestQueue::openQueue(APIQueueName)
                else
                    _ = httpServerApi\requestQueueController::new(ContentQueueGUID),
                    _ = httpServerApi\requestQueueController::new(APIQueueGUID),
                    RequestQueue = httpServerApi\requestQueue::new(),
                    RequestQueueApi = httpServerApi\requestQueue::new()
                end if,
                % Content services
                UrlGroup:binding := RequestQueue,
                UrlGroupApi:binding := RequestQueueApi,
                cleanup:alsoDispose(RequestQueueApi),
                cleanup:alsoDispose(UrlGroupApi),
                cleanup:alsoDispose(RequestQueue),
                cleanup:alsoDispose(UrlGroup),
                % Create File Loader Service handled by fileMapperVirtual
                fileHandler := requestHandler_stream::new(fileMapperVirtual),
                fileHandler:customHttpHeaders := [ tuple(HeaderName, HeaderValue) || responseHeader(HeaderName, HeaderValue) ],
                addService(UrlGroup, RequestQueue, "Content Service", "/", fileHandler),
                % Add "/resources/" URL
                resourceHandler := requestHandler_stream::new(resourceStreamSupport::resourceMapper),
                resourceHandler:postProcessor := resourceStreamSupport::uploadPostProcessor,
                addService(UrlGroup, RequestQueue, "Resources Service", "/resources/", resourceHandler),
                resourceStreamSupport::setBaseUrl(url_path),
                RequestQueueAuth = httpServerApi\requestQueue::new(),
                UrlGroupAuth = httpServerApi\urlGroup::new(session),
                UrlGroupAuth:binding := RequestQueueAuth,
                cleanup:alsoDispose(RequestQueueAuth),
                cleanup:alsoDispose(UrlGroupAuth),
                % Add "/export/" URL
                exportHandler := requestHandler_stream::new(importExport::exportMapper),
                addService(UrlGroup, RequestQueue, "Export Service", "/export/", exportHandler),
                importExport::setBaseUrl(url_path),
                % Add "/import/" URL
                importHandler := requestHandler_stream::new(importExport::importMapper),
                importHandler:postProcessor := importExport::uploadPostProcessor,
                addService(UrlGroup, RequestQueue, "Import Service", "/import/", importHandler),
                % Authorization service
                authorizerService:additionalResponseHeaders :=
                    list::append([ tuple(HeaderName, HeaderValue) || responseHeader(HeaderName, HeaderValue) ],
                        list::filter(jsonRpcServiceSupport2::additionalResponseHeaders_default,
                            { (tuple(HeaderName, _)) :- not(responseHeader(HeaderName, _)) })),
                addService(UrlGroupAuth, RequestQueueAuth, "Auth Service", "/auth/", requestHandler_rpc::new(authorizerService)),
                % Main API service
                normalService:additionalResponseHeaders :=
                    list::append([ tuple(HeaderName, HeaderValue) || responseHeader(HeaderName, HeaderValue) ],
                        list::filter(jsonRpcServiceSupport2::additionalResponseHeaders_default,
                            { (tuple(HeaderName, _)) :- not(responseHeader(HeaderName, _)) })),
                addService(UrlGroupApi, RequestQueueApi, "API Service", "/api/", requestHandler_rpc::new(normalService)),
                % Diagnostics service
                addService(UrlGroup, RequestQueue, "Diagnostics Service", "/diag/", requestHandler_rpc::new(diagService)),
                % OnStartCallback may reassign file authorizer!!!
                % fileQueue:authorizer := file_access_authorizer,
                %
                % SSE
                %
                UrlGroupSSE = httpServerApi\urlGroup::new(session),
                RequestQueueSSE = httpServerApi\requestQueue::new(),
                UrlGroupSSE:binding := RequestQueueSSE,
                cleanup:alsoDispose(RequestQueueSSE),
                cleanup:alsoDispose(UrlGroupSSE),
                sseHandler := requestHandler_sse::new(async\support\suspendingCore::threadExecutionContext, fileHandler:customHttpHeaders),
                % Must be assigned before receive() below, or the queue would accept unauthenticated
                % subscribers in the window before the authorizer is in place.
                sseHandler:authorizer := sseAuthorizer,
                addService(UrlGroupSSE, RequestQueueSSE, "SSE", addTailSlash(sse_url), sseHandler),
                RequestQueueSSE:receive(async\executionContext_pool::defaultPool),
                _F = sseHandler:heartbeatLoop(1),
                if true = useSSENotifications then
                    tableDispatcher::setSSEHandler(sseHandler)
                end if,
                %
                onStartCallback(This),
                %
                %  AuthWebService may use the userStore redefined in OnStartCallback
                %
                authWebService::init(authorizerService, userStore),
                %  Start receive on queues
                RequestQueue:receive(async\executionContext_pool::defaultPool),
                RequestQueueAuth:receive(async\executionContext_pool::defaultPool),
                RequestQueueApi:receive(async\executionContext_pool::defaultPool),
                %
                % create a similar binding to http://*:80 like the binding to of https://*.443
                if string::hasPrefix(string::toLowerCase(base_url), "https://", _) and redirectToHTTPS = true then
                    UrlServerHttp = string::concat(regEx::replace(string::replaceAll(url_server, "https://", "http://"), ":[0-9]+$", ":80"), url_path),
                    UrlGroup_RedirectHttp2Https = httpServerApi\urlGroup::new(session),
                    if appType <> "worker" then
                        UrlGroup_RedirectHttp2Https:addUrl(UrlServerHttp)
                    end if,
                    ReqQueue_RedirectHttp2Https = httpServerApi\requestQueue::new(),
                    UrlGroup_RedirectHttp2Https:binding := ReqQueue_RedirectHttp2Https,
                    ReqQueue_RedirectHttp2Https:addRequestHandler(UrlServerHttp, requestHandler_UrlRewrite::new()),
                    cleanup:alsoDispose(ReqQueue_RedirectHttp2Https),
                    cleanup:alsoDispose(UrlGroup_RedirectHttp2Https),
                    ReqQueue_RedirectHttp2Https:receive(async\executionContext_pool::defaultPool)
                end if,
                %
                addAppExitListener(onEndCallback),
                %
                %_FF = async\async::submit_unit({  :- testNotifications() }),
                _FF = async\async::submit_unit({  :- dispatchFrontendBuild() }),
                %
                saveQueueNames(appType, PipeName, [APIQueueGUID, ContentQueueGUID, wsGUID]),
                log::write(log::info, "Service URL: ", base_url),
                %
                WaitToStop(),
                %
                invokeAppExitListners(),
                %
                if appType <> "worker" then
                    try
                        P = sendRequestToServer(PipeName, exitRequest),
                        P:close()
                    catch _ do
                        succeed
                    end try
                end if,
                cleanup:dispose(),
                httpServer_api::httpTerminate(httpServer_native::http_initialize_server)
            end if
        end if.

clauses
    addService(UrlGroup, RequestQueue, ServiceName, SubUrl, RequestHandler) :-
        BaseUrl = cutTailSlash(base_url),
        Url_Path = cutTailSlash(url_path),
        Url = string::format("%s%s", BaseUrl, SubUrl),
        if appType <> "worker" then
            try
                UrlGroup:addUrl(Url),
                RequestQueue:addRequestHandler(string::format("%s%s", Url_Path, SubUrl), RequestHandler),
                log::writef(log::info, "%s on %", ServiceName, Url)
            catch _TraceID do
                ErrMsg = string::format("Cannot register URL: %", URL),
                reportError(log::error, ::null, ErrMsg),
                windowsAPI::exitProcess(1)
            end try
        end if.

predicates
    cutTailSlash : (string) -> string.
    addTailSlash : (string) -> string.

clauses
    cutTailSlash(In) = if string::hasSuffix(In, "/", Front) then Front else In end if.
    addTailSlash(In) = if string::hasSuffix(In, "/", _Front) then In else string::concat(In, "/") end if.
/*
predicates
    testNotifications : () suspending.
clauses
    testNotifications() :-
        async\async::yield(timeoutAfter(oneSecond * 5)),
        sseHandler:notify_async("update", string::format("%p", time::now())),
        testNotifications().
*/

predicates
    dispatchFrontendBuild : () suspending.
clauses
    dispatchFrontendBuild() :-
        if not(isErroneous(sseHandler)) then
            HomePagePath = filename::createPath(clientPath, "index.html"),
            Content = file::readString(HomePagePath),
            Meta = meta::getMeta(Content),
            if tuple("build", Build) = list::tryGetMemberEq({ (Test, Elem) :- Elem = tuple(Test, _) }, "build", Meta) then
                async\async::yield(timeoutAfter(oneSecond * 5)),
                sseHandler:notify_async("liveReload", Build)
            end if
        end if.

%=====================================================================================================
% Log the message to console or to event log if no appenders defined
%=====================================================================================================
predicates
    showErrorMessage : (string ErrorMessage).
clauses
    showErrorMessage(ErrorMessage) :-
        if false = isService() then
            if true = useDefaultConsoleLogging then
                console::init(),
                console::write("\n", ErrorMessage)
            end if
        else
            try
                Handle = eventLog_api::registerEventSource("", appName),
                try
                    eventLog_api::reportEvent(Handle, eventLog_native::eventlog_error_type, 0, 256 ++ eventLog_api::severity_error, ::null,
                        [ErrorMessage])
                finally
                    _Result = eventLog_api::deregisterEventSource(Handle)
                end try
            catch _ do
                succeed
            end try
        end if.

%=====================================================================================================
% Report error by logging it or showing it
%=====================================================================================================
predicates
    reportError : (log::level Level, exception::traceId TraceId, string ErrorMessage).
clauses
    reportError(Level, TraceId, ErrorMessage) :-
        if log::getAcivatedAppenders() <> [] then
            if TraceId <> ::null then
                if not(logsupport::existAppender(isService())) then
                    showErrorMessage(ErrorMessage)
                else
                    log::writeException(Level, TraceId, ErrorMessage)
                end if
            elseif not(logsupport::existAppender(isService())) then
                showErrorMessage(ErrorMessage)
            else
                log::write(Level, ErrorMessage)
            end if
        else
            showErrorMessage(ErrorMessage)
        end if.

%=====================================================================================================
% Exception handler. Assigned to mainExe::exemptionDumper while app is exiting
%=====================================================================================================
%class predicates
%    dummyExceptionHandler : (exception::traceId TraceId).
%clauses
%    dummyExceptionHandler(_TraceId).
%=====================================================================================================
% Exception handler
% The following communication errors are not written to the notification log:
% - The specified network name is no longer available (ErrorCodeHex = 00000040)
% - An operation was attempted on a nonexistent network connection. (ErrorCodeHex = 000004CD)
% - The semaphore timeout period has expired. (ErrorCodeHex = 00000079)
%=====================================================================================================
predicates
    handleException : (exception::traceId TraceId).
clauses
    handleException(TraceId) :-
        not(isErroneous(exceptionHandler)),
        !,
        exceptionHandler(TraceId).
    handleException(TraceId) :-
        if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
            string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
        then
            reportError(log::fatal, ::null, string::format("SQL ERROR: %, \nConnection string is: %", NativeMessage, db_connectionString)),
            if isDebugBuild = true then
                Dump = exceptionDump::dumpToString(TraceId),
                log::write(log::error, Dump)
            end if
        elseif D = exception::tryGetDescriptor(TraceId, exception::internal) and string(Expected) = exception::tryGetExtraInfo(D, "Expect") and
            string(Got) = exception::tryGetExtraInfo(D, "Got")
        then
            log::write(log::error, string::format("Error in JSON string. Expected: %s. Got '%s'", Expected, Got))
        elseif D = exception::tryGetDescriptor(TraceId, exception::nativeCallException) and
            unsigned(ErrorCode) = exception::tryGetExtraInfo(D, "ErrorCode")
        then
            if string(PredicateName) = exception::tryGetExtraInfo(D, "Predicate name") and PredicateName = "openSCManager" and
                ErrorCode = winErrors::error_access_denied
            then
                log::write(log::debug, "Run service installation/uninstallation command in Administrator mode")
            elseif ErrorCode = winErrors::error_connection_invalid
                or ErrorCode = winErrors::error_netname_deleted
                or ErrorCode = winErrors::error_sem_timeout
                or ErrorCode = winErrors::error_operation_aborted
            then
                if ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription") then
                    log::write(log::debug, ErrorDescription)
                else
                    log::writef(log::debug, "Communication between server and client terminated (errorcode=%)", ErrorCode)
                end if
            elseif ErrorCode = winErrors::error_invalid_parameter then
                if ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription") then
                    log::write(log::error, ErrorDescription)
                end if
            else
                reportError(log::fatal, TraceId, "")
            end if
        elseif D = exception::tryGetDescriptor(TraceId, runtime_exception::heapOverflow) then
            log::write(log::error, "Heap Overflow Error")
        elseif exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
            reportError(log::fatal, ::null, ErrorMessage)
        elseif D = exception::tryGetDescriptor(TraceId, webQueryString::webQueryStringParseError) then
            log::write(log::warn, "Invalid Web query")
        else
            reportError(log::error, TraceId, "")
        end if.

%=====================================================================================================
% Normalize configuration file name by adding app path to it
%=====================================================================================================
class predicates
    normalizeConfigFileName : (string Input) -> string Output.
clauses
    normalizeConfigFileName(Input) = Output :-
        if string::hasPrefixIgnoreCase(Input, "@", Rest) and fileName::getPathAndName(Rest, Path, Name) and Path = "" then
            AppPath = directory::getCurrentDirectory(),
            Output = string::concat("@", AppPath, "\\", Name)
        else
            Output = Input
        end if.

%=====================================================================================================
% Convert parameters list into string
%=====================================================================================================
class predicates
    normalizeArgList : (string* ArgList) -> string CMDLine.
clauses
    normalizeArgList(InputList) = string::concatWithDelimiter(OutputList, " ") :-
        OutputList =
            [ Elem ||
                Param in InputList,
                Elem = if string::hasPrefixIgnoreCase(Param, "@", _Rest) then normalizeConfigFileName(Param) else Param end if
            ].

%=====================================================================================================
% Get service key
%=====================================================================================================
clauses
    getServiceKey() = ServiceKey :-
        AppName = getAppName(),
        ServiceKey =
            if ServiceName = notErroneous(serviceName) and ServiceName <> AppName then
                serviceName
            elseif App = notErroneous(appName) and App <> AppName then
                appName
            else
                AppName
            end if.

%=====================================================================================================
% Determine if started as a service.
%=====================================================================================================
clauses
    isService() = toBoolean(toolHelp32snapshot::isService()).

%=====================================================================================================
% Service Upstart
% ParamList is service start parameters. It might overwrites original service parameters...
%=====================================================================================================
clauses
    runAsService(WaitToStop, ParamList) :-
        try
            if [] <> ParamList then
                parseCommandLineParameters(normalizeArgList(ParamList), true)
            end if,
            log::write(log::info, "Service started."),
            This:runFunctionality(WaitToStop),
            log::write(log::info, "Service stopped.")
        catch TraceId do
            handleException(TraceId)
        finally
            log::close()
        end try.

%=====================================================================================================
% Main Application entry
% Both when invoked from console commandlind, and when the service starts
%=====================================================================================================
clauses
    run() :-
        run(waitToStop, { () = false }).

clauses
    run(WaitToStop, ServiceExit) :-
        try
            log::setUser(logsupport::getUser),
            CMDLine = notErroneous(cmdLine) otherwise mainExe::getCommandLine(),
            IsService = isService(),
            if IsService = true then
                directory::setCurrentDirectory(filename::getPath(mainExe::getFileName()))
            end if,
            parseCommandLineParameters(normalizeArgList(string::split_delimiter(CMDLine, " ")), IsService),
            if IsService = true then
                wwServiceInit::startService(uninitialize, runAsService, getServiceKey(), { (Site) = wwServiceInit::new(Site, ServiceExit) })
            else
                if true = useDefaultConsoleLogging then
                    logsupport::logToConsole()
                end if,
                This:runFunctionality(WaitToStop),
                uninitialize()
            end if
        catch TraceId do
            handleException(TraceId),
            if commandToRun(_, _) then
                windowsAPI::exitProcess(1)
            end if
        finally
            log::close()
        end try.

%=====================================================================================================
% Wait app to stop
%=====================================================================================================
predicates
    waitToStop : ().
clauses
    waitToStop() :-
        ConsoleName = string::concat(appName, ":", appType),
        multiThread_native::sleep(100),
        console::setConsoleTitle(ConsoleName),
        console::write("\nPress <enter> to terminate the server ..."),
        _ = console::readChar().

%=====================================================================================================
% Uninitialize (called when service ends)
%=====================================================================================================
clauses
    uninitialize().

%=====================================================================================================
% Add path to Frontend files
%=====================================================================================================
facts
    virtualDir : (string URL, string DIR).

predicates
    addVirtualDir : (string Url, string Dir).
clauses
    addVirtualDir(Url, Dir) :-
        NormalizedDir = if filename::isAbsolutePath(Dir) then Dir else filename::createPath(fileName::getPath(mainExe::getFileName()), Dir) end if,
        if not(directory::existExactDirectory(NormalizedDir)) then
            exception::raise_definiteUser(string::format("-VirtualDir Error: directory '%' does not exist.", Dir))
        end if,
        Url1 = if '/' = string::tryLastChar(Url) then Url else string::concat(Url, "/") end if,
        Url2 = if string::tryFront(Url1, 1, FirstIsSlash, Remaining) and FirstIsSlash = "/" then Remaining else Url1 end if,
        assert(virtualDir(string::replaceAll(Url2, @"/", @"\"), NormalizedDir)).

%=====================================================================================================
% Add ResponseHeader Names/Vals
%=====================================================================================================
facts
    responseHeader : (string HeaderName, string HeaderValue).

predicates
    addResponseHeader : (string HeaderName, string HeaderValue).
clauses
    addResponseHeader(HeaderName, HeaderValue) :-
        if equal = string::compareIgnoreCase(HeaderName, "Content-Security-Policy") and
            _ = string::search(HeaderValue, "<%Nonce%>", string::caseInsensitive)
        then
            nonce := toString(math::random(upperBound(integer))),
            HeaderValueActual = string::replaceAll(HeaderValue, "nonce-<%Nonce%>", string::format("nonce-%", nonce), string::caseInsensitive)
        else
            HeaderValueActual = HeaderValue
        end if,
        assert(responseHeader(HeaderName, HeaderValueActual)).

%=====================================================================================================
% fileMapperVirtual
%=====================================================================================================
facts
    knownClientPaths : (string) nondeterm.

predicates
    fileMapperVirtual : requestHandler_stream::resourceMapper.
clauses
    fileMapperVirtual(Request) = Result :-
        Path = Request:path,
        Relative = string::replaceAll(Path, @"/", @"\"),
        log::write(log::debug, "Load: ", Relative),
        string::tryFront(Relative, string::length(url_pathDOS), First, Last),
        string::compareIgnoreCase(url_pathDOS, First) = equal,
        !,
        FilePart = if Last = "" then "index.html" else Last end if,
        if virtualDir(VirtualUrl, VirtualDir) and string::hasPrefix(FilePart, VirtualUrl, Remainder) then
            SrcFileName = filename::createPath(VirtualDir, Remainder),
            % Fix vulnerability with access to local fileSystem: http://localhost/dashboard///c:%2FWindows%2Fsystem.ini
            AbsVirtualPath = filename::createPath(fileName::getPath(mainExe::getFileName()), VirtualDir),
            assert(knownClientPaths(AbsVirtualPath)),
            string::hasPrefixIgnoreCase(SrcFileName, AbsVirtualPath)
        else
            SrcFileName = filename::createPath(clientPath, FilePart),
            % Fix vulnerability with access to local fileSystem: http://localhost/dashboard///c:%2FWindows%2Fsystem.ini
            AbsClientPath = filename::createPath(fileName::getPath(mainExe::getFileName()), clientPath),
%            assert(knownClientPaths(string::concat(AbsClientPath, "\\_dist"))),
%            assert(knownClientPaths(string::concat(AbsClientPath, "\\assets"))),
%            assert(knownClientPaths(string::concat(AbsClientPath, "\\_common"))),
            string::hasPrefixIgnoreCase(SrcFileName, AbsClientPath)
        end if,
        if string::compareIgnoreCase(FilePart, "index.html") = equal or string::compareIgnoreCase(FilePart, "anonymous.html") = equal then
            LandingPageContent = generateLandingPage(SrcFileName),
            Resource = requestHandler_stream::stringData(LandingPageContent),
            PattermSrc = "src=\\\"(.*?)\\\"",
            PatternHref = "href=\\\"(.*?)\\\"",
            M1 = getMatchesLoop(LandingPageContent, PattermSrc, []),
            M2 = getMatchesLoop(LandingPageContent, PatternHref, M1),
            foreach P1 in M2 do
                ClientPath1 = filename::createPath(clientPath, string::replaceAll(P1, @"/", @"\")),
                assert(knownClientPaths(ClientPath1)),
                if true = compress_content then
                    assert(knownClientPaths(filename::createPath(compress_root_path, string::replaceAll(ClientPath1, ":\\", "$\\"))))
                end if
            end foreach,
            assert(knownClientPaths(SrcFileName)),
            Filename = SrcFileName
        elseif string::compareIgnoreCase(FilePart, "getscreenshot") = equal then
            Resource = requestHandler_stream::stringData("getscreenshot"),
            Filename = "screenshot.pdf"
        else
            if compress_content = true and contentCompressor:tryCompress(clientPath, SrcFileName, CompressedFileName) then
                Filename = CompressedFileName,
                Request:responseHeaders:set(http::header_contentEncoding, "gzip")
            else
                Filename = SrcFileName
            end if,
            Resource = requestHandler_stream::filename(Filename)
        end if,
        KnownResource = if knownClientPaths(KnownPath) and string::hasPrefixIgnoreCase(Filename, KnownPath) then true else false end if,
        log::writef(log::debug, "% %", Filename, KnownResource),
        Result = tuple(Resource, mimeTypes::getMimeTypeByExt(string::toLowerCase(fileName::getExtension(Filename))), "utf-8", KnownResource).

    fileMapperVirtual(Request) = MapTo :-
        RedirectTo = string::concat(Request:path, "/"),
        string::compareIgnoreCase(url_path, RedirectTo) = equal,
        MapTo = requestHandler_stream::mkRedirect(RedirectTo).

class predicates
    getMatchesLoop : (string Input, string Pattern, string* Buff) -> string* Matches.
clauses
    getMatchesLoop(Data, Pattern, Buff) = Result :-
        regEx::matchFirst(Pattern, Data, true, FoundPos, FoundLen, List),
        List = [_Whole, Match | _Rest],
        !,
        NextPos = FoundPos + FoundLen,
        string::front(Data, NextPos, _First, NextData),
        Result = getMatchesLoop(NextData, Pattern, [Match | Buff]).
    getMatchesLoop(_Data, _Pattern, Buff) = Buff.

%=====================================================================================================
% generateLandingPage
%=====================================================================================================
predicates
    generateLandingPage : (string FileName) -> string PageContent.
clauses
    generateLandingPage(FileName) = PageContent :-
        try
            PageTemplate = file::readString(FileName),
            KeyValueList = appSettings::getKeyValues([]),
            Subst = mapM_redBlack{string, string}::new(),
            foreach tuple(Key, Value, _) in KeyValueList do
                Subst:set(Key, Value)
            end foreach,
            if "true" = Subst:tryGet("Authentication/AllowAnonymousAccess") and AnonymousToken = sessionStore::tryGetAnonymousUserToken() then
                Subst:set("Authentication/AnonymousToken", AnonymousToken)
            end if,
            if not(isErroneous(nonce)) then
                Subst:set("Nonce", nonce)
            end if,
            PageContent = templates::expand(PageTemplate, Subst)
        catch TraceId do
            if exception::findException(TraceId, [fileSystem_api::cannotCreate]) then
                ShortFileName = filename::getNameWithExtension(FileName),
                PageContent = string::format("The system cannot find the file specified: %s", ShortFileName),
                if ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                    Message = string::concat("Generating landing page: ", ErrorMessage),
                    reportError(log::error, ::null, Message)
                end if
            else
                PageContent = "unknown"
            end if
        end try.

%=====================================================================================================
% ????
%=====================================================================================================
class predicates
    onPostDefault : requestHandler_stream::postProcessor.
clauses
    onPostDefault(_Request, InputResource, _PostData) = InputResource.

%=====================================================================================================
% Authorize user
%=====================================================================================================
clauses
    authorizerPred(MethodContext) :-
        Headers = MethodContext:headers,
        if ServiceURL = Headers:tryGet(http::header_referer) then
            userStore:setServiceURL(ServiceURL)
        end if,
        AuthHeader = Headers:tryGet(http::header_authorization),
        string::hasPrefix(AuthHeader, "Bearer", Bearer),
        AccessToken = string::trim(Bearer),
        %2DO This must be optimized!!!!
        ODBCConnection = dbManagement::getODBCConnection(),
        try
            tuple(UserID, _ExpiresIn, NotExpired) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken),
            UserName = userStore:getUserName(ODBCConnection, UserID),
            !,
            %2DO: this is too expensive to do for every method call...
            logsupport::setUser(UserID, UserName),
            if true = NotExpired then
                Headers:set(requestQueue::header_authorized_usertoken, AccessToken),
                Headers:set(requestQueue::header_authorized_userid, toString(UserID))
            else
                MethodContext:status := http::status_203_nonAuthoritativeInformation,
                MethodContext:responseHeaders:set(http::header_wwwAuthenticate,
                    @[Bearer realm="pdc.com", error="expired_token", error_description="The access token is expired"])
            end if
        catch _ do
            fail
        finally
            ODBCConnection:disconnect()
        end try.

    authorizerPred(MethodContext) :-
        MethodContext:responseHeaders:set(http::header_wwwAuthenticate,
            @[Bearer realm="pdc.com", error="invalid_token", error_description="The access token is invalid or expired"]),
        MethodContext:status := http::status_401_unauthorized.

%=====================================================================================================
% Authorize an SSE subscription
%
% EventSource cannot set request headers, so the only credential a browser can present on the stream
% is the auth cookie.  The user id resolved here is stamped onto the request headers, and stays there
% for the life of the stream: requestHandler_sse holds this very request object in its listener map,
% so a notify filter can read the identity the server resolved rather than a "userid" query parameter
% the client chose for itself.  The header name contains a character that is not legal in an HTTP
% header, so a subscriber cannot supply it.
%
% Unlike resourceStreamSupport, which degrades an unauthenticated resource GET to group_everyone,
% this refuses the subscription outright - an SSE stream carries other users' activity.
%=====================================================================================================
predicates
    sseAuthorizer : requestHandler::authorizer.
clauses
    sseAuthorizer(Request) :-
        ODBCConnection = dbManagement::getODBCConnection(),
        try
            if UserID = trySseSubscriberUserId(Request, ODBCConnection) then
                Request:headers:set(requestQueue::header_authorized_userid, toString(UserID))
            else
                log::write(log::debug, "SSE: subscription refused, no valid session"),
                Request:status := http::status_401_unauthorized
            end if
        catch TraceId do
            reportError(log::error, TraceId, "SSE: could not authorize a subscription"),
            Request:status := http::status_401_unauthorized
        finally
            ODBCConnection:disconnect()
        end try.

predicates
    trySseSubscriberUserId : (request Request, odbcConnection ODBCConnection) -> integer UserID determ.
clauses
    trySseSubscriberUserId(Request, ODBCConnection) = UserID :-
        Headers = Request:headers,
        if AuthHeader = Headers:tryGet(http::header_authorization) and string::hasPrefix(AuthHeader, "Bearer", Bearer) and
            AccessToken = string::trim(Bearer) and tuple(UserID, _ExpiresIn, true) = sessionStore::tryValidateAccessToken(ODBCConnection, AccessToken)
        then
            succeed
        else
            RefreshToken = cookie::tryGetAuthToken(Request),
            UserID = sessionStore::tryGetUserIdForRefreshToken(ODBCConnection, RefreshToken)
        end if.

end implement wwInitialization
