% Copyright PDC

namespace wwPlatform

implement callODBC
    open core, json, odbc_native, dbManagement, attribute

%=====================================================================================================
% insertSQLStatement
%=====================================================================================================
clauses
    insertSQLStatement(OdbcConnection, SQLStatement, NewValues) :-
        NewParameters = getInputParameterList(NewValues),
        try
            ODBCConnection:execCommand(SQLStatement, NewParameters)
        catch TraceId do
            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
            then
                serviceException::frontendError(NativeMessage)
            end if
        end try.

%=====================================================================================================
% insertSQLStatementIdentity
% With identity col, the Key are automatically generated
%=====================================================================================================
clauses
    insertSQLStatementIdentity(OdbcConnection, SQLStatement, NewValues, TableName) = NewIdentityVal :-
        NewParameters = getInputParameterList(NewValues),
        try
            ODBCConnection:execCommand(SQLStatement, NewParameters),
            NewIdentityVal = dbUtils::getIdentityValue(ODBCConnection, TableName)
        catch TraceId do
            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
            then
                serviceException::frontendError(NativeMessage)
            else
                exception::continue_unknown(TraceId)
            end if
        end try.

%=====================================================================================================
% updateSQLStatement
%=====================================================================================================
clauses
    updateSQLStatement(OdbcConnection, SQLStatement, OldValues, NewValues, SQLServerType) :-
        OldParametersInput = getInputParameterList(OldValues),
        % The SQLStatement contains IS Null for the Nulls, so we must filter these away from the input
        OldParameters =
            if core::none in OldParametersInput then
                [ X ||
                    X in OldParametersInput,
                    X >< core::none
                ]
            else
                OldParametersInput
            end if,
        NewParameters = getInputParameterList(NewValues),
        try
            ODBCConnection:execCommand(SQLStatement, list::append(NewParameters, OldParameters))
        catch TraceId do
            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
            then
                serviceException::frontendError(NativeMessage)
            end if
        end try,
        dbUtils::checkOneRowModified_Command(ODBCConnection, SQLServerType).

%=====================================================================================================
% deleteSQLStatement
%=====================================================================================================
clauses
    deleteSQLStatement(OdbcConnection, SQLStatement, OldValues, SQLServerType) :-
        OldParameters = getInputParameterList(OldValues),
        try
            ODBCConnection:execCommand(SQLStatement, OldParameters)
        catch TraceId do
            if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) and
                string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter)
            then
                serviceException::frontendError(NativeMessage)
            end if
        end try,
        dbUtils::checkOneRowModified_Command(ODBCConnection, SQLServerType).

%=====================================================================================================
% getResults - The predicate for READONLY AQL
%=====================================================================================================
clauses
    getResults(ODBCConnection, SQL, TypeList, SizeList, NULLHandling, ParamValueMap, ParamTypeMap, IsLongFieldList, ConvertToKeyValuePair,
            SQLTimeOut, MaxNumberOfRecords, UserId, QueryTime, Query, Parameters, ServerType, QueryID, RaiseException) =
            tuple(Results, tuple(ErrorMessage, ExceptionType, TraceId)) :-
        Stmt = odbcStatement::new(ODBCConnection),
        cancelQueries::registerQuery(UserId, tuple(QueryTime, Stmt)),
        try
            Output = outputStream_string::new(),
            if Parameters = some(attrQueryService::csv(Options, Delimiter, TZName)) then
                getCSVColumnHeader(Output, Delimiter, Query, Options),
                Locale = Options:get_string_default("locale", "C"),
                TZIDTo = timeZones::getTimeZoneIdFromIANNAName(TZName),
                TZIDFrom = timeZones::getTimeZoneIdFromIANNAName("UTC"),
                TimeFormatter = timeZones::getTimeFormatter(TZIDFrom),
                TimeFormatter2 = timeZones::getTimeFormatter(TZIDTo)
            else
                Locale = "",
                TimeFormatter = timeZones::getTimeFormatter(timeZones::gmtTZid),
                TimeFormatter2 = TimeFormatter
            end if,
            ValueList = genParamList(ParamValueMap, ParamTypeMap, ServerType, SQL),
            Stmt:setStmtAttr_integer(sql_attr_query_timeout, SQLTimeOut),
            Stmt:execDirect(SQL, ValueList),
            Count = varM_integer::new(),
            bindcols(Stmt, 1, TypeList, SizeList, IsLongFieldList, ServerType),
            LL =
                [ a(Record) ||
                    Stmt:fetch_nd(),
                    cancelQueries::checkCancelQuery(UserID, QueryTime),
                    if MaxNumberOfRecords <> 0 then
                        Count:inc(),
                        if Count:value > MaxNumberOfRecords then
                            serviceException::userError("Number of records exceeded the specified Limit")
                        end if
                    end if,
                    if IsLongFieldList = [] then
                        Record2 = tryFetchColsAsJSON(Stmt, 1, TypeList, NULLHandling)
                    else
                        TypeList1 = reorderToLongFieldsLast(TypeList, IsLongFieldList),
                        Record1 = tryFetchColsAsJSON(Stmt, 1, TypeList1, NULLHandling),
                        LongFields = skipShortFields(IsLongFieldList, Record1),
                        Record2 = reorderFromLongFieldsLast(IsLongFieldList, Record1, LongFields)
                    end if,
                    if ConvertToKeyValuePair = [] then
                        Record = Record2
                    else
                        Record = convertToKeyValuePair(ConvertToKeyValuePair, Record2)
                    end if,
                    if Parameters = some(attrQueryService::csv(_Options1, Delimiter1, _TZName)) then
                        convertToCSV(Output, Delimiter1, Record, TypeList, TimeFormatter, TimeFormatter2, Locale),
                        fail
                    end if
                ],
            Results = if Parameters = some(_) then [s(Output:getString())] else LL end if,
            ErrorMessage = "",
            ExceptionType = "",
            TraceId = null,
            cancelQueries::checkCancelQuery(UserID, QueryTime)
        catch TraceId do
            Results = [],
            if RaiseException = true then
                handleWithException(TraceId, QueryId)
            else
                tuple(ErrorMessage, ExceptionType) = handleWithoutException(TraceId, QueryId)
            end if
        finally
            cancelQueries::unregisterQuery(UserId, tuple(QueryTime, Stmt)),
            Stmt:free()
        end try.

class predicates
    handleWithException : (exception::traceId TraceId, integer QueryId) erroneous.
clauses
    handleWithException(TraceId, QueryId) :-
        if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) then
            if string(SQLState) = exception::tryGetExtraInfo(D, odbc_exception::sqlState_parameter) and SQLState = "HYT00" then
                serviceException::userError("SQL Timeout Period exceeded the specified Limit")
            elseif integer(ErrorCode) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorCode_parameter) and ErrorCode = 1205 then
                serviceException::frontendError("Data being updated - query is delayed. Please try again later..")
            elseif integer(NativeErrorCode) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorCode_parameter) and NativeErrorCode = 100 then
                % Need to handle for canceled queries
                serviceException::serviceQueryCanceled("Operation canceled")
            elseif string(SQLState) = exception::tryGetExtraInfo(D, odbc_exception::sqlState_parameter) and SQLState in ["HY008", "01S05"] then
                serviceException::serviceQueryCanceled("SQL operation was canceled")
            elseif string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter) then
                ErrorMessage = if QueryID = -1 then NativeMessage else string::format("%s (QueryID:%s)", NativeMessage, toString(QueryID)) end if,
                serviceException::frontendError(ErrorMessage)
            else
                exception::continue_unknown(TraceId)
            end if
        else
            exception::continue_unknown(TraceId)
        end if.

class predicates
    handleWithoutException : (exception::traceId TraceId, integer QueryId) -> tuple{string ErrorMessage, string ExceptionType}.
clauses
    handleWithoutException(TraceId, QueryId) = tuple(ErrorMessage, ExceptionType) :-
        if D = exception::tryGetDescriptor(TraceId, odbc_exception::native) then
            if string(SQLState) = exception::tryGetExtraInfo(D, odbc_exception::sqlState_parameter) and SQLState = "HYT00" then
                ErrorMessage = "SQL Timeout Period exceeded the specified Limit",
                ExceptionType = "user"
            elseif integer(ErrorCode) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorCode_parameter) and ErrorCode = 1205 then
                ErrorMessage = "Data being updated - query is delayed. Please try again later..",
                ExceptionType = "frontend"
            elseif integer(NativeErrorCode) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorCode_parameter) and NativeErrorCode = 100 then
                ErrorMessage = "Operation canceled",
                ExceptionType = "canceled"
            elseif string(SQLState) = exception::tryGetExtraInfo(D, odbc_exception::sqlState_parameter) and SQLState in ["HY008", "01S05"] then
                ErrorMessage = "SQL operation was canceled",
                ExceptionType = "canceled1"
            elseif core::string(NativeMessage) = exception::tryGetExtraInfo(D, odbc_exception::nativeErrorMessage_parameter) then
                ErrorMessage = if QueryID = -1 then NativeMessage else string::format("%s (QueryID:%s)", NativeMessage, toString(QueryID)) end if,
                ExceptionType = "frontend"
            else
                ErrorMessage = "",
                ExceptionType = "unknown"
            end if
        elseif D1 = exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException) and
            Value = exception::tryGetExtraInfo(D1, "jsonRpcErrorObject") and Value = object(Obj)
        then
            Error = uncheckedConvert(jsonRpcError, Obj),
            ErrorMessage = Error:message,
            ExceptionType = "user"
        else
            ErrorMessage = "",
            ExceptionType = "unknown"
        end if.

class predicates
    getCSVColumnHeader : (outputStream_string, string Delim, jsonObject Query, jsonObject Options).
    convertToCSV : (outputStream_string, string Delim, jsonValue* Record, attribute::attributetype* TypeList, timeFormatter TimeFormatter,
        timeFormatter TimeFormatter2, string Locale).

clauses
    getCSVColumnHeader(Output, Delim, Query, Options) :-
        if Columns = Options:tryGet_array("columns") then
            ColumnsLabels = [ Label || s(Label) = list::getMember_nd(Columns) ],
            Header = string::concatWithDelimiter(ColumnsLabels, Delim)
        else
            AttribRefs = if A = Query:tryGet_array("attrib_refs") then A else [] end if,
            GroupRefs = if G = Query:tryGet_array("group_attribs") then G else [] end if,
            AllAttribRefs = list::append(GroupRefs, AttribRefs),
            AttribNames =
                [ AttribName ||
                    o(Attrib) = list::getMember_nd(AllAttribRefs),
                    AttribNameParts = [ S || s(S) = list::getMember_nd(Attrib:get_array("attrib")) ],
                    AttribName = string::concatWithDelimiter(AttribNameParts, ".")
                ],
            Header = string::concatWithDelimiter(AttribNames, Delim)
        end if,
        Output:writef("%s\n", Header).

    convertToCSV(Output, Delim, Record, TypeList, TimeFormatter, TimeFormatter2, Locale) :-
        GMTTime = time::now(),
        DataRowWithTypes = list::zip(TypeList, Record),
        StrArray =
            [ S ||
                tuple(Type, Data) = list::getMember_nd(DataRowWithTypes),
                if Type = datetime and Data = s(ISODateTimeValue) then
                    TimeFormatter:setFromString(GMTTime, ISODateTimeValue, "yyyy-MM-dd HH:mm:ss.qqq"),
                    TimeFormatter2:getDateAndTimeDetailed(GMTTime, Year, Month, Day, Hour, Minute, Second),
                    if math::fraction(Second) = 0.0 then
                        S = string::format("%04-%02-%02 %02:%02:%02", Year, Month, Day, Hour, Minute, math::round(Second))
                    else
                        S = string::format("%04-%02-%02 %02:%02:%-6.6g", Year, Month, Day, Hour, Minute, Second)
                    end if
                elseif Type = time and Data = s(ISOTimeValue) and iso8601::tryParseTime(ISOTimeValue, Hour, Minute, Second, _Rest) then
                    if math::fraction(Second) = 0.0 then
                        S = string::format("%02:%02:%02", Hour, Minute, math::round(Second))
                    else
                        S = string::format("%02:%02::%-6.6g", Hour, Minute, Second)
                    end if
                elseif Type = date and Data = s(ISODateValue) then
                    S = ISODateValue
                elseif Type = r then
                    S = tools::formatNumberWithLocale(Locale, json::asString(Data))
                elseif Type = i and Data = r(IntVal) then
                    S = string::format("%d", math::round(IntVal))
                else
                    S = if Data = n then "" else json::asString(Data) end if
                end if
            ],
        Row = string::concatWithDelimiter(StrArray, Delim),
        Output:writef("%s\n", Row).

class predicates
    convertToKeyValuePair : (boolean* ConvertToKeyValuePair, jsonValue* Values) -> jsonValue* Output.
clauses
    convertToKeyValuePair([], _) = [] :-
        !.
    convertToKeyValuePair([_, true | RestConvertToKeyValuePair], [Val, Id | RestRecord]) =
            [o(O) | convertToKeyValuePair(RestConvertToKeyValuePair, RestRecord)] :-
        !,
        O = jsonObject::new(),
        O:set("id", Id),
        O:set("val", Val).
    convertToKeyValuePair([_ | RestConvertToKeyValuePair], [Val | RestRecord]) = [Val | convertToKeyValuePair(RestConvertToKeyValuePair, RestRecord)] :-
        !.
    convertToKeyValuePair(_, _) = _ :-
        serviceException::internalError().

%=====================================================================================================
% Long SQL fields must be retrieved after retrieving all short fields!
% SQL has already been reordered so the LongFields are last.
% IsLongFieldList is a list with [false,false,true,false] indicating the fields that are long, and must be retrieved last
%=====================================================================================================
class predicates
    reorderFromLongFieldsLast : (boolean* IsLongFieldList, T* ShortFields, T* LongFields) -> T* Output.
clauses
    reorderFromLongFieldsLast([], _, _) = [] :-
        !.

    reorderFromLongFieldsLast([true | IsLongFieldRest], ShortFields, [H | T]) = [H | Result] :-
        !,
        Result = reorderFromLongFieldsLast(IsLongFieldRest, ShortFields, T).

    reorderFromLongFieldsLast([false | IsLongFieldRest], [H | T], LongFields) = [H | Result] :-
        !,
        Result = reorderFromLongFieldsLast(IsLongFieldRest, T, LongFields).

    reorderFromLongFieldsLast(_, _, _) = _ :-
        serviceException::internalError().

clauses
    reorderToLongFieldsLast(TypeList, IsLongFieldList) =
        [ X ||
            tuple(X, IsLongField) = list::zip_nd(TypeList, IsLongFieldList),
            IsLongField = false
            or
            tuple(X, IsLongField) = list::zip_nd(TypeList, IsLongFieldList),
            IsLongField = true
        ].

class predicates
    skipShortFields : (boolean* IsLongFieldList, T*) -> T*.
clauses
    skipShortFields([], L) = L :-
        !.

    skipShortFields([true | IsLongFieldRest], L) = Result :-
        !,
        Result = skipShortFields(IsLongFieldRest, L).

    skipShortFields([false | IsLongFieldRest], [_ | T]) = Result :-
        !,
        Result = skipShortFields(IsLongFieldRest, T).

    skipShortFields(_A, _B) = _ :-
        serviceException::internalError().

%=====================================================================================================
% Generate input Parms for Insert, Update and Create Operations
%=====================================================================================================
clauses
    getInputParameterList(tuple(Attributes, Values, Types)) = ParameterList :-
        ParameterList =
            [ Parameter ||
                try
                    tuple(Atribute, JSONValue, Type) = list::zip_nd(Attributes, Values, Types)
                catch _ do
                    serviceException::frontendError("Not same number of Values and types")
                end try,
                Parameter = getInputParameter(Atribute, JSONValue, Type)
            ].

class predicates
    getInputParameter : (string Attribute, jsonValue Value, attributeType Type) -> core::value Value.
clauses
    getInputParameter(_, json::n, _) = core::none :-
        !.

    getInputParameter(_, json::t, b) = integer(1) :-
        !.

    getInputParameter(_, json::f, b) = integer(0) :-
        !.

    getInputParameter(_, json::s(S), s) = string(S) :-
        !.

    getInputParameter(_, json::r(Number), r) = real(Number) :-
        !.

    getInputParameter(_, json::r(Number), bigint) = real(Number) :-
        !.

    getInputParameter(_, json::r(Number), i) = integer(math::round(Number)) :-
        !.

    getInputParameter(_, json::s(Str), time) = string(Str) :-
        !.

    getInputParameter(_, json::s(Str), date) = string(Str) :-
        !.

    getInputParameter(_, json::s(Str), datetime) = gmtTimeValue(GMTTime) :-
        GMTTime = iso8601::getFromISO8601DateTime(Str),
        !.

    getInputParameter(Attribute, _, _) = _ :-
        serviceException::frontendError("Invalid type for Attribute: ", Attribute).

%=====================================================================================================
% getEditValueSet
% Return value for editing in the Grid
% A speciality here is that for the Attributes, which links to other entities we return o(Key,Value), so we find two values in the DB
% ( In combination with IsLongFieldlist has just the length of the returned result - this is a little trickey)
%=====================================================================================================
/*
clauses
    getEditValueSet(ODBCConnection, SQL, TypeList, IsKeyList, ParamValueMap, ParamTypeMap, IsLongFieldList) = LL :-
        ValueList = genParamList(ParamValueMap, ParamTypeMap),
        Stmt = ODBCConnection:execDirect(SQL, ValueList),
        try
            bindcols(Stmt, 1, TypeList, IsLongFieldList),
            if IsLongFieldList = [] then
                LL =
                    [ a(Record) ||
                        Stmt:fetch_nd(),
                        Record = tryFetchColsAsJSONEditValueSet(Stmt, 1, TypeList, IsKeyList, aql::returnNulls)
                    ]
            else
                LL =
                    [ a(Record) ||
                        IsLongFieldListReduceKeys = reduceLongFieldsFromKeys(IsLongFieldList, IsKeyList),
                        TypeList1 = reorderToLongFieldsLast(TypeList, IsLongFieldList),
                        IsKeyList1 = reorderToLongFieldsLast(IsKeyList, IsLongFieldList),
                        Stmt:fetch_nd(),
                        Record1 = tryFetchColsAsJSONEditValueSet(Stmt, 1, TypeList1, IsKeyList1, aql::returnNulls),
                        LongFields = skipShortFields(IsLongFieldListReduceKeys, Record1),
                        Record = reorderFromLongFieldsLast(IsLongFieldListReduceKeys, Record1, LongFields)
                    ]
            end if
        finally
            Stmt:free()
        end try.

class predicates
    tryFetchColsAsJSONEditValueSet : (odbcStatement ODBCStatement, fieldIndex ColNo, attributetype* TypeL, boolean* IsKeyList,
        aql::nullHandling NullHandling) -> jsonValue* determ.
clauses
    tryFetchColsAsJSONEditValueSet(_, _, [], _, _) = [].

    tryFetchColsAsJSONEditValueSet(Stmt, ColNo, [Type1, Type2 | RestTypeList], [_, true | RestIsKeyList], NullHandling) = [o(JSONO) | RestReturn] :-
        !,
        Val = tryFetchColAsJSON(Stmt, ColNo, Type1, NullHandling),
        Id = tryFetchColAsJSON(Stmt, ColNo + 1, Type2, NullHandling),
        JSONO = jsonObject::new(),
        JSONO:set("id", Id),
        JSONO:set("val", Val),
        RestReturn = tryFetchColsAsJSONEditValueSet(Stmt, ColNo + 2, RestTypeList, RestIsKeyList, NullHandling).

    tryFetchColsAsJSONEditValueSet(Stmt, ColNo, [Type | Rest], [_ | RestIsKeyList], NullHandling) = [JSONVal | RestReturn] :-
        JSONVal = tryFetchColAsJSON(Stmt, ColNo, Type, NullHandling),
        RestReturn = tryFetchColsAsJSONEditValueSet(Stmt, ColNo + 1, Rest, RestIsKeyList, NullHandling).
*/
%=====================================================================================================
% Convert the Input Parameter list to a list of Core Values
%=====================================================================================================
class predicates
    genParamList : (aql::paramValueMap ParamValueMap, aql::paramTypeMap ParamTypeMap, sqlServerType ServerType, string SQL) -> core::value* ValueList.
clauses
    genParamList(ParamValueMap, ParamTypeMap, ms_sql, _) =
        [ convertAQLValueToCoreValue(Type, AQLValue, ms_sql) ||
            tuple(ParamNo, AQLValue) in ParamValueMap,
            Type = ParamTypeMap:get(ParamNo)
        ].
    genParamList(ParamValueMap, ParamTypeMap, oracle, SQL) = ParamList :-
        ParamNumbers = getParamNumbers(SQL, []),
        ParamList =
            [ convertAQLValueToCoreValue(Type, AQLValue, oracle) ||
                ParamNo in ParamNumbers,
                tuple(ParamNo, AQLValue) in ParamValueMap,
                Type = ParamTypeMap:get(ParamNo)
            ].
    genParamList(ParamValueMap, ParamTypeMap, postgreSql, _) =
        [ convertAQLValueToCoreValue(Type, AQLValue, postgreSql) ||
            tuple(ParamNo, AQLValue) in ParamValueMap,
            Type = ParamTypeMap:get(ParamNo)
        ].

%=====================================================================================================
% ...:Param02...:ParamXX... -> [2,NN]
%=====================================================================================================
class predicates
    getParamNumbers : (string S, integer* L) -> integer* ParamNumbers.
clauses
    getParamNumbers(S, L) = LL :-
        Pos = string::search(S, ":Param") + 6,
        string::front(S, Pos, _, Rest),
        StrN = string::subString(Rest, 0, 2),
        N = toTerm(StrN),
        LL = getParamNumbers(Rest, [N | L]),
        !.
    getParamNumbers(_, L) = list::reverse(L).

%=====================================================================================================
% Fetch the cols as a list of JSON values
% Fail if NullHandling is true!
%=====================================================================================================
class predicates
    tryFetchColsAsJSON : (odbcStatement ODBCStatement, fieldIndex ColNo, attributetype* TypeL, aql::nullHandling NullHandling) -> jsonValue* determ.
clauses
    tryFetchColsAsJSON(_, _, [], _) = [].

    tryFetchColsAsJSON(Stmt, ColNo, [Type | Rest], NullHandling) = [JSONVal | RestReturn] :-
        JSONVal = tryFetchColAsJSON(Stmt, ColNo, Type, NullHandling),
        RestReturn = tryFetchColsAsJSON(Stmt, ColNo + 1, Rest, NullHandling).

class predicates
    tryFetchColAsJSON : (odbcStatement ODBCStatement, fieldIndex ColNo, attributetype Type, aql::nullHandling NullHandling) -> jsonValue determ.
clauses
    tryFetchColAsJSON(Stmt, ColNo, Type, NullHandling) = Result :-
        Val = Stmt:getColumnValue(ColNo),
        if VAL = core::none then
            if NullHandling = aql::ignoreNULLS then
                fail
            elseif NullHandling = aql::errorIfNulls then
                serviceexception::userError("Results contain NULL values")
            else
                Result = n
            end if
        else
            Result = convertCoreValueToJSON(Val, Type)
        end if.

%=====================================================================================================
% bindcols
%=====================================================================================================
class predicates
    bindcols : (odbcStatement ODBCStatement, fieldIndex ColNo, attributetype* TypeL, integer* SizeL, boolean* IsLongFieldList,
        sqlServerType ServerType).
clauses
    bindcols(_, _, [], _, _, _) :-
        !.

    bindcols(Stmt, ColNo, [Type | Rest], [Size | SizeRest], IsLongFieldList, ServerType) :-
        (IsLongFieldList = [] and IsLongFieldRest = [] or IsLongFieldList = [false | IsLongFieldRest]),
        !,
        if Type = date then
            % Retrieve date as string
            bindCol(Stmt, ColNo, s, 200, ServerType)
        else
            bindCol(Stmt, ColNo, Type, Size, ServerType)
        end if,
        bindcols(Stmt, ColNo + 1, Rest, SizeRest, IsLongFieldRest, ServerType).

    bindcols(Stmt, ColNo, [_ | Rest], [_ | SizeRest], [true | IsLongFieldRest], ServerType) :-
        !,
        bindcols(Stmt, ColNo, Rest, SizeRest, IsLongFieldRest, ServerType).

    bindcols(_, _, _, _, _, _) :-
        serviceexception::internalError().

class predicates
    bindcol : (odbcStatement ODBCStatement, fieldIndex ColNo, attributetype Type, integer Size, sqlServerType ServerType).
clauses
    bindCol(Stmt, ColNo, r, _, _) :-
        Stmt:bindCol_real(ColNo).

    bindCol(Stmt, ColNo, i, _, _) :-
        Stmt:bindCol_integer(ColNo).

    bindCol(Stmt, ColNo, bigint, _, ms_sql) :-
        Stmt:bindCol_integer64(ColNo).

    bindCol(Stmt, ColNo, bigint, _, postgreSql) :-
        Stmt:bindCol_integer64(ColNo).

    bindCol(Stmt, ColNo, bigint, _, oracle) :-
        Stmt:bindCol_real(ColNo).

    bindCol(_Stmt, _ColNo, s, 0, _) :-
        !.

    bindCol(Stmt, ColNo, s, Size, _) :-
        Stmt:bindCol_string(ColNo, convert(charCount, Size)).

    bindCol(_Stmt, _ColNo, time, _, _).

    bindCol(_Stmt, _ColNo, date, _, _).

    bindCol(Stmt, ColNo, datetime, _, _) :-
        Stmt:bindCol_time(ColNo).

    bindCol(Stmt, ColNo, b, _, _) :-
        Stmt:bindCol_integer(ColNo).

%=====================================================================================================
% convertCoreValueToJSON
%=====================================================================================================
class predicates
    convertCoreValueToJSON : (core::value, attributetype Type) -> jsonValue.
clauses
    convertCoreValueToJSON(core::integer(Val), i) = r(Val) :-
        !.
    convertCoreValueToJSON(core::integer64(Val), bigint) = r(Val) :-
        !.
    convertCoreValueToJSON(core::real(Val), r) = r(Val) :-
        !.
    convertCoreValueToJSON(core::real(Val), bigint) = r(Val) :-
        !.
    convertCoreValueToJSON(localTimeValue(LocalTimeValue), date) = s(Result) :-
        %2DO Check that this is correct - that TZconversions don't spoil results!!!
        Time = time::newFromLocalTime(LocalTimeValue),
        Result = Time:formatDate("yyyy-MM-dd"),
        !.
    convertCoreValueToJSON(localTimeValue(LocalTimeValue), datetime) =
            s(iso8601::formatAsISO8601DateTime(time_api::localTimeToGmtTime(LocalTimeValue))) :-
        !.
    convertCoreValueToJSON(localTimeValue(LocalTimeValue), time) = s(Result) :-
        DateTimeStr = iso8601::formatAsISO8601DateTime(time_api::localTimeToGmtTime(LocalTimeValue)),
        Result = string::subString(DateTimeStr, 11, 8),
        !.
    convertCoreValueToJSON(integer(1), b) = t :-
        !.
    convertCoreValueToJSON(integer(0), b) = f :-
        !.

    % Note: We pass time and date in same format
    convertCoreValueToJSON(string(S), date) = s(Result) :-
        Result = string::substring(S, 0, 10),
        !.
    convertCoreValueToJSON(string(S), _) = s(S) :-
        !.
    convertCoreValueToJSON(string8(S8), _) = s(string8::fromUtf8(S8)) :-
        !.

    convertCoreValueToJSON(localTimeValue(LocalTimeValue), s) = s(iso8601::formatAsISO8601DateTime(time_api::localTimeToGmtTime(LocalTimeValue))) :-
        !.

    convertCoreValueToJSON(_, _) = _ :-
        serviceexception::internalError("Internal Error in ''convertCoreValueToJSON").

%=====================================================================================================
% convertAQLValueToCoreValue
%=====================================================================================================
class predicates
    convertAQLValueToCoreValue : (attribute::attributetype, aql::value, sqlServerType) -> core::value.
clauses
    convertAQLValueToCoreValue(i, aql::i(V), _) = integer(V) :-
        !.

    convertAQLValueToCoreValue(bigint, aql::bigint(V), ms_sql) = integer64(V) :-
        !.

    convertAQLValueToCoreValue(bigint, aql::bigint(V), oracle) = real(V) :-
        !.

    convertAQLValueToCoreValue(i, aql::r(V), _) = integer(math::round(V)) :-
        !.

    convertAQLValueToCoreValue(r, aql::r(V), _) = real(V) :-
        !.

    convertAQLValueToCoreValue(s, aql::s(V), _) = string(V) :-
        !.

    convertAQLValueToCoreValue(b, aql::b(true), _) = integer(1) :-
        !.

    convertAQLValueToCoreValue(b, aql::b(false), _) = integer(0) :-
        !.

    convertAQLValueToCoreValue(datetime, aql::datetime(DateTime), _) = gmtTimeValue(DateTime) :-
        !.

    convertAQLValueToCoreValue(time, aql::time(Time), _) = string(Time) :-
        !.

    convertAQLValueToCoreValue(date, aql::date(Date), _) = string(Date) :-
        !.

    convertAQLValueToCoreValue(_, aql::null, _) = core::none :-
        !.

    convertAQLValueToCoreValue(_, _, _) = _ :-
        serviceException::frontendError("Type error in Query").

end implement callODBC
