% Copyright PDC

implement webSockets
    open core, wwPlatform, pfc\asynchronous\, pfc\log, continuationExtension

%=====================================================================================================
% Cache: maps WebSocket to the JSON filter
%=====================================================================================================
class facts
    wsMapToFilter : mapM{webSocket User, jsonObject JSONObject} := mapM_redBlack_cas::new().

%=====================================================================================================
% Constructor
%=====================================================================================================
clauses
    new() :-
        log::write(log::debug, "Init WebSockets service"),
        _Thread = thread::start(checkSockets).

%=====================================================================================================
% Initialization
%=====================================================================================================
clauses
    init(InitializationObject) :-
        UrlGroup_ws = httpServerApi\urlGroup::new(InitializationObject:session),
        WSURL = string::concat(InitializationObject:base_url, "ws/"),
        if InitializationObject:appType = "controller" then
            UrlGroup_ws:addUrl(WSURL),
            ReqQueue_ws = httpServerApi\requestQueueController::new(InitializationObject:wsGUID)
        elseif InitializationObject:appType = "worker" then
            ReqQueue_ws = httpServerApi\requestQueue_webSocket::openQueue(InitializationObject:threadpool, This, InitializationObject:wsQueueName)
        else
            UrlGroup_ws:addUrl(WSURL),
            _ = httpServerApi\requestQueueController::new(InitializationObject:wsGUID),
            ReqQueue_ws = httpServerApi\requestQueue_webSocket::openQueue(InitializationObject:threadpool, This, InitializationObject:wsGUID)
        end if,
        UrlGroup_ws:binding := ReqQueue_ws,
        wwInitialization::addAppExitListener(ReqQueue_ws:dispose),
        wwInitialization::addAppExitListener(UrlGroup_ws:dispose).

%=====================================================================================================
% Check if web sockets are still opened on client
%=====================================================================================================
constants
    numberOfMinutes = 1.

class predicates
    checkSockets : ().
clauses
    checkSockets() :-
        Cancelable = cancelable::new(),
        foreach WebSocket in wsMapToFilter:keyList do
            try
                Continuation = continuation::new(Cancelable, {  :- succeed }, {  :- wsMapToFilter:removeKey(WebSocket) }),
                WebSocket:writeMessage_async(webSocket::ss(segmented_utf16::mkSegment("ping")), Continuation)
            catch _ do
                wsMapToFilter:removeKey(WebSocket)
            end try
        end foreach,
        multiThread_native::sleep(1000 * 60 * numberOfMinutes),
        checkSockets().

%=====================================================================================================
% Send data to frontend
%=====================================================================================================
class predicates
    send : (webSocket WebSocket, jsonObject JSONObject, continuation{unit} Continuation).
clauses
    send(WebSocket, JSONObject, Continuation) :-
        WebSocket:writeJsonValue_async(json::o(JSONObject), Continuation).

%=====================================================================================================
% Update frontend
%=====================================================================================================
clauses
    update() :-
        OdbcConnection = odbcConnection::new(),
        if not(_ = OdbcConnection:driverConnect(nullHandle, dbmanagement::getConnectionString(), odbc_native::sql_driver_noprompt)) then
            serviceException::infrastructureError("Could not connect to Database")
        end if.
        % TODO:

%=====================================================================================================
% WEB Sockets support
%=====================================================================================================
clauses
    onAttach_async(Request, WebSocket, Continuation) :-
        onAttach2_async(filename::getLastDirectory(Request:path, _), WebSocket, Continuation).

class predicates
    onAttach2_async : (string Last, webSocket WebSocket, continuation{unit} Continuation).
clauses
    onAttach2_async("GetGantt", WebSocket, Continuation) :-
        !,
        jsonAsync_GetGantt(WebSocket, Continuation).

    onAttach2_async(Service, WebSocket, Continuation) :-
        WebSocket:writeMessage_async(webSocket::close(210, string::format("Unknown service %", Service)), Continuation).

%=====================================================================================================
% GetGantt method
%=====================================================================================================
class predicates
    jsonAsync_GetGantt : (webSocket WebSocket, continuation{unit} Continuation).
clauses
    jsonAsync_GetGantt(WebSocket, Continuation) :-
        WebSocket:readJsonValue_async(
            Continuation:mkContinue(
                { (JsonValueOpt) :-
                    if some(JsonValue) = JsonValueOpt then
                        json::o(JsonObject) == JsonValue,
                        if not(_ = wsMapToFilter:tryGet(WebSocket)) then
                            wsMapToFilter:set(WebSocket, JsonObject),
                            % TODO: what to send back. Now it is just a small example
                            ResultJSONObject = jsonObject::new(),
                            ResultJSONObject:set_integer("id", 1000),
                            ResultJSONObject:set_string("result", "Some Gantt data..."),
                            send(WebSocket, ResultJSONObject, Continuation:mkContinue({  :- jsonAsync_GetGantt(WebSocket, Continuation) }))
                        else
                            ResultJSONObject = jsonObject::new(),
                            ResultJSONObject:set_integer("id", 1000),
                            ResultJSONObject:set_string("result", "Some Gantt data on the same socket..."),
                            send(WebSocket, ResultJSONObject, Continuation:mkContinue({  :- jsonAsync_GetGantt(WebSocket, Continuation) }))
                        end if
                    else
                        Continuation:success(unit)
                    end if
                })).

end implement webSockets
