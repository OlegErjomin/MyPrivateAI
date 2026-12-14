% Copyright PDC

namespace wwPlatform

implement wwService inherits jsonRpcServiceSupport2{methodContext}
    open core, pfc\log

facts
    exceptionLogLevel : log::level := log::debug.
    isDebugBuild : boolean := erroneous.

class facts
    seqNo : unsigned := 0.
    cs : criticalSection := criticalSection::new() [immediate, constant].
    appName : string := erroneous.

clauses
    init(AppName, IsDebugBuild) :-
        appName := AppName,
        isDebugBuild := IsDebugBuild.

clauses
    new() :-
        ContextFactory = { (RpcContext) = methodContext::new(RpcContext) },
        jsonRpcServiceSupport2::new(ContextFactory).

class predicates
    getAndIncrementSequenceNumber : () -> unsigned SequenceNumber.
clauses
    getAndIncrementSequenceNumber() = SeqNo :-
        if seqNo <> 0 then
            SeqNo = multiThread_native::interlockedIncrement(fact_address(seqNo))
        else
            cs:enter(),
            if SeqNo = logSupport::tryGetSequenceNumber() then
                seqNo := SeqNo + 1
            else
                SeqNo = 0
            end if,
            cs:leave()
        end if.

clauses
    setProc_name(Name, Proc) :-
        jsonRpcServiceSupport2::setProc_name(Name,
            { (Context, ArgMap) = Result :-
                LogDebug = toBoolean(log::isActive(log::debug)),
                if true = LogDebug then
                    StartTime = performanceCounter::getTick(),
                    ArgMapCloned = ArgMap:clone(true),
                    deletePasswordsFromLogging(ArgMapCloned),
                    Arguments = string::present(ArgMapCloned),
                    SeqNo = getAndIncrementSequenceNumber(),
                    log::writeToODBCAppender(log::debug,
                        [tuple("sequence", toString(SeqNo)), tuple("AppName", appName), tuple("methodname", Name), tuple("Input", Arguments)]),
                    log::writef(log::debug, "Call: %s(%s)", Name, Arguments)
                else
                    StartTime = 0,
                    SeqNo = 0
                end if,
                tableDispatcher::checkCounters(Context:odbcConnection),
                Succeeded = varM_boolean::new(true),
                try
                    Result = Proc(Context, ArgMap)
                catch TraceId do
                    deletePasswordsFromLogging(ArgMap),
                    Succeeded:setFalse(),
                    if D = exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException) and
                        Value = exception::tryGetExtraInfo(D, "jsonRpcErrorObject") and Value = object(Obj)
                    then
                        Error = uncheckedConvert(jsonRpcError, Obj),
                        if string::split_delimiter(Error:message, "]") = [_, _, _, CleanErrorMessage] then
                            Error:message := string::concat("Error from SQL data query: ", CleanErrorMessage)
                        end if,
                        if Error:code = jsonRpcError::serverError_first then
                            % User errors are only put to the Debug log (and reported back to the user in the browser)
                            log::writef(exceptionLogLevel, "Error: code = %d message = %s", Error:code, Error:message)
                        else
                            % All other errors must also go to the notification log
                            log::writef(exceptionLogLevel, "Error: code = %d message = %s", Error:code, Error:message)
                        end if,
                        Result = json::o(Error)
                    elseif D = exception::tryGetDescriptor(TraceId, json::jsonAttributeException) and S = exceptionDump::tryGetUserMessage(TraceID)
                    then
                        Msg = string::concat("Error in parameter: ", S),
                        log::write(log::error, Msg),
                        JsonError = jsonRpcError::new(jsonRpcError::invalidParams, Msg),
                        Result = json::o(JsonError)
                    elseif exception::isDefiniteUserError(TraceId) and S = exceptionDump::tryGetUserMessage(TraceId) then
                        if Information = exception::tryGetErrorDescriptorInformation(TraceID) then
                            log::write(exceptionLogLevel, Information)
                        end if,
                        log::write(exceptionLogLevel, "Exception: ", S),
                        JsonError = jsonRpcError::new(jsonRpcError::serverError_first, S),
                        Result = json::o(JsonError)
                    elseif D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                        string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
                    then
                        log::writeException(exceptionLogLevel, TraceID),
                        ErrorMessage = attrQueryService::notifyOnException(Context:odbcConnection, NativeMessage),
                        JsonError = jsonRpcError::new(jsonRpcError::serverError_first, ErrorMessage),
                        Result = json::o(JsonError)
                    elseif _D = exception::tryGetDescriptor(TraceId, runtime_exception::heapOverflow) then
                        log::writef(log::error, "Heap Overflow in method: %s(%p)", Name, ArgMap),
                        JsonError = jsonRpcError::new(jsonRpcError::internalError, "Heap Overflow"),
                        Result = json::o(JsonError)
                    elseif D = exception::tryGetDescriptor(TraceId, runtime_exception::systemException) and
                        string(NativeMessage) = exception::tryGetExtraInfo(D, runtime_exception::runtimeExceptionInfo_parameter)
                    then
                        log::writef(log::error, "%. System exception in method: %s(%p)", NativeMessage, Name, ArgMap),
                        JsonError = jsonRpcError::new(jsonRpcError::internalError, "System exception"),
                        Result = json::o(JsonError)
                    else
                        log::writeExceptionF(log::error, TraceId, "Service method call error: %s Input Parameters: %p", Name, ArgMap),
                        if isDebugBuild = true then
                            JsonError = jsonRpcError::new(jsonRpcError::serverError_last, ""),
                            JsonError:addExceptionDump(jsonRpcError::allTraces, TraceId),
                            Result = json::o(JsonError)
                        else
                            exception::continue_unknown(TraceID, "")
                        end if
                    end if
                end try,
                if true = LogDebug then
                    EndTime = performanceCounter::getTick(),
                    ExecTime = (EndTime - StartTime) / 10 ^ 7,
                    try
                        Output = string::present(Result)
                    catch _E do
                        Output = "Error presenting result "
                    end try,
                    StrLen = string::length(Output),
                    %log::writef(log::debug, "Exit: %s, Secs=%p, Size=%d, Result=%s ", Name, ExecTime, StrLen, Output),
                    log::writef(log::debug, "Exit: %s, Secs=%p, Size=%d", Name, ExecTime, StrLen),
                    log::writeToODBCAppender(log::debug,
                        [
                            tuple("sequence", toString(SeqNo)),
                            tuple("AppName", appName),
                            tuple("Output", Output),
                            tuple("methodexectime", toString(ExecTime))
                        ])
                end if %,
                % CHKM: According to JSON-RPC spec, any kind of error including application errors should be reported to the backend in the "error" attribute. Currently, the wwPlatform code
                % only does this for errors with parsing the json request or if method is not found. Other errors are reported in the "result" attribute, which is really confusing to handle in the frontend.
                % Here we "fix" it by throwing a jsonRpcError
                /* It is commented because it crashes our test system. Will address it later.
                if false = Succeeded:value and json::o(JsonO) = Result
                    and Code = tryConvert(jsonRpcError::serverErrorCode, JsonO:tryGet_integer("code")) and Message = JsonO:tryGet_string("message")
                then
                    jsonRpcServiceSupport2::raise_serviceError(Code, Message)
                end if
                */
            }).

class predicates
    deletePasswordsFromLogging : (jsonObject ArgMap).
clauses
    deletePasswordsFromLogging(ArgMap) :-
        ArgMap:removeKeyList(["oldPassword", "newPassword", "Password", "password"]).

end implement wwService
