% Copyright PDC

namespace wwPlatform

interface wwInitialization
    open core, json, wwPlatform, httpServerApi

properties
    project : string.
    % @short Project name defined for logging errors into PDC Notification log. Default: "wwPlatform"
    % @end
    customer : string.
    % @short Customer name defined for logging errors into PDC Notification log. Default: "PDC"
    % @end
    appName : string.
    % @short Default: "Visual-Prolog Application"
    % @end
    serviceName : string.
    % @short Set in config file"
    % @end
    appDescription : string.
    % @short Default:
    % @end
    imageStoragePath : string.
    % @short Example: "c:\temp\wwImages"
    % @end
    imageStorage : imageStorage.
    % @short Externaly initialized image storage
    % @end
    userStore : userstore.
    %Usestore; can be application specific
    % @short If not defined in Application; Default 'ww' userhandling will be implemente
    % @end
    samlFederationConfig : string.
    % @short SAML federation configuration pathname
    % @end
    openIDConfig : string.
    % @short OpenID configuration pathname
    % @end
    onPost : requestHandler_stream::postProcessor.
    % @short Custom procedure to process POST request
    % @end
    db_connectionString : string.
    % @short connection string from configuration
    % @end
    dbConnectionStringInitialization : core::predicate{string}.
    % @short Initialization of odbc connection in main application from commandline option: -DB ConStr
    % @end
    command : commandLineParser (o).
    % @short Add application specific commands here.
    % @end
    selectedLoggerName : string.
    % @short Name of current loggger
    % @end
    cmdLine : string.
    % @short string to use for Commandline parsing
    % @end
    fileHandler : requestHandler_stream.
    % @short Content request handler.
    % @end
    onStartCallback : startCallback.
    % @short OnStart callback is called by application.
    % @end
    onEndCallback : predicate{}.
    % @short OnEnd callback is called by application.
    % @end
    onInitCallback : predicate{odbcConnection}.
    % @short OnInit callback is called by application.
    % @end
    onSettingsCallback : appCallback.
    % @short OnSettings callback is called by application.
    % @end
    onAppSpecificAddPredefinedEntity : entityModel::appSpecificAddPredefinedEntity*.
    % @short onAppSpecificAddPredefinedEntity callback is called by application.
    % @end
    addPredefEntities : dataSources::addPredefEntitiesPred.
    % @short Callback predicate for Application to add to the entitymodel
    % @end
    appSpecificServiceInit : predicate{wwService}.
    % @short Callback predicate for service initialization
    % @end
    base_url : string.
    % @short base URL from config
    % @end
    internal_url : string.
    % @short internal PDC methods URL from config
    % @end
    sse_url : string.
    % @short SSE URL from config
    % @end
    url_server : string.
    % @short server URL from config
    % @end
    session : httpServerApi\session.
    % @short
    % @end
    diagService : wwService.
    % @short Diagnostics service not requiring authorization
    % @end
    authorizerService : wwService.
    % @short service not requiring authorization
    % @end
    normalService : wwService.
    % @short service going through normal authorization
    % @end
    %fileQueue : request_stream.
    % @short requestQueue initalized according to ApplType = worker/controller/other
    % @end
    wsGUID : string.
    % @short Windows Sockets queue GUID
    % @end
    wsQueueName : string.
    % @short Windows Sockets queue name
    % @end
    appType : string.
    % @short Application type: controller, worker or both
    % @end
    useDefaultConsoleLogging : boolean.
    % @short reset logging to console, if NOT running as service. Default true
    % @end
    exceptionHandler : predicate{exception::traceId}.
    % @short use different errorhandler. Default erroneous
    % @end
    sseHandler : requestHandler_sse.
    % @short SSE Handler. Default erroneous
    % @end
    url_path : string.
    url_pathDOS : string.
    clientPath : string.
    % Example: "/HelpdeskDashboard/"
    maxURLLen : core::byteCount.
    % @short Build type: Debug if true; otherwise - production (by default)
    % @end
    isDebugBuild : boolean.
    %logSQLActivity : boolean.

domains
    startCallback = predicate{wwInitialization}.
    % use properties (above here) on defaultInitialization to access deleted argumemnts
    appCallback = function_dt{methodContext Context, jsonObject ArgumentMap, jsonValue Result}.
    % application specific callback

predicates
    getServiceKey : () -> string Output.

predicates
    run : ().
    run : (predicate WaitToStop, function{boolean} ServiceExit).
    runAsService : (predicate, string* ParamList).
    uninitialize : ().

predicates
    authorizerPred : (methodContext MethodContext).
    % @short authorization on usertoken in Method context
    % @end

% private method overwritten in other applications
predicates
    runFunctionality : (predicate{} WaitToStop).

predicates
    addService : (urlGroup UrlGroup, requestQueue RequestQueue, string ServiceName, string SubUrl, requestHandler ReqeustHandler).

end interface wwInitialization
