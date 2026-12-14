% Copyright PDC

namespace wwPlatform

implement compareResults
    open core, pfc\log\, json

%=====================================================================================================
% Export SQL Test Cases
%=====================================================================================================
clauses
    sqlTestExportTestCases(OdbcConnection, DataSourceIDList) = a(JSONLIST) :-
        JSONList =
            [ o(Object) ||
                DataSourceID in DataSourceIDList,
                if Name = dataSources::tryGetNameByID(OdbcConnection, DataSourceID) then
                    Object = jsonObject::new(),
                    Object:set_string("EntityModelName", Name),
                    compareResults::saveQueryCache(DataSourceID, Object)
                else
                    exception::raise_DefiniteUser(string::format("Invalid Datasource: %", DataSourceID))
                end if
            ].

class predicates
    saveQueryCache : (integer DataSourceID, jsonObject O).
clauses
    saveQueryCache(DataSourceID, JSONObj) :-
        try
            Queries = cache::getCachedAQLSQL(DataSourceID),
            TestObjects =
                [ o(O) ||
                    tuple(_, SQL, AQL, Params) in Queries,
                    O = jsonObject::new(),
                    O:set_string("AQL", AQL:asString()),
                    O:set_string("SQL", SQL),
                    O:set_array("Params", Params)
                ],
            JSONObj:set_array("Tests", TestObjects)
        catch _ do
            succeed
        end try.

%=====================================================================================================
% Import SQL Test Cases
%=====================================================================================================
constants
    sql_Delete : string = "DELETE FROM wwSQLTests WHERE dataSourceId = ?".
    sql_DeleteParams : string =
        "DELETE FROM wwSQLTestsParmValues WHERE QueryID IN ( SELECT a.QueryID FROM wwSQLTestsParmValues a INNER JOIN wwSQLTests b on b.Id = a.QueryID WHERE b.dataSourceId = ?)".
    sql_Exists : string = "SELECT dataSourceId FROM wwSQLTests WHERE dataSourceId=?".
    sql_Insert : string = "INSERT INTO wwSQLTests WITH(TABLOCK) (dataSourceId,AQL,SQL)VALUES (?,?,?)".
    sql_InsertParams : string = "INSERT INTO wwSQLTestsParmValues WITH(TABLOCK) (QueryID,ParamValueList)VALUES (?,?)".
    % WITH(TABLOCK) is MS-SQL only
    sql_InsertOther : string = "INSERT INTO wwSQLTests (dataSourceId,AQL,SQL) VALUES (?,?,?)".
    sql_InsertParamsOther : string = "INSERT INTO wwSQLTestsParmValues (QueryID,ParamValueList) VALUES (?,?)".

clauses
    sqlTestImportTestCases(OdbcConnection, ImportAsJSON, Override) = Messages :-
        Messages = setM_redBlack::new(),
        try
            if a(List) = ImportAsJSON then
                foreach o(O) in List do
                    if Name = O:tryGet_string("EntityModelName") and DataSourceId = datasources::tryGetIDByName(ODBCConnection, Name) and
                        SQLTestCasesAsJSON = O:tryGet_array("Tests")
                    then
                        tuple(Error, Msg) = importSQLTestCaseSet(ODBCConnection, Name, DataSourceId, SQLTestCasesAsJSON, Override),
                        Messages:insert(tuple(Error, Msg))
                    else
                        exception::raise_DefiniteUser("Invalid format for SQL Test Cases Import")
                    end if
                end foreach
            end if
        catch TraceId do
            exception::continue_unknown(TraceId)
        end try.

class predicates
    importSQLTestCaseSet : (odbcConnection ODBCConnection, string EMName, integer DataSourceId, jsonValue* TestCases, boolean Override)
        -> tuple{boolean Error, string Msg}.
clauses
    importSQLTestCaseSet(ODBCConnection, EMName, DataSourceId, TestCases, Override) = tuple(Error, Msg) :-
        try
            if checkValueExists(ODBCConnection, DataSourceId) then
                if true = Override then
                    ODBCConnection:execCommand(sql_DeleteParams, [integer(DataSourceId)]),
                    ODBCConnection:execCommand(sql_Delete, [integer(DataSourceId)]),
                    insertTestCases(ODBCConnection, DataSourceId, TestCases),
                    Error = false,
                    Msg = string::format("Test cases for '%s' updated", EMName)
                else
                    Error = true,
                    Msg = string::format("Test cases for '%s' already exists", EMName)
                end if
            else
                insertTestCases(ODBCConnection, DataSourceId, TestCases),
                Error = false,
                Msg = string::format("Test cases for '%s' created", EMName)
            end if
        catch _ do
            exception::raise_DefiniteUser("Internal error in ''importSQLTestCaseSet")
        end try.

class predicates
    checkValueExists : (odbcConnection ODBCConnection, integer ParamValue) determ.
clauses
    checkValueExists(ODBCConnection, ParamValue) :-
        Stmt = ODBCConnection:execDirect(sql_Exists, [integer(ParamValue)]),
        try
            Stmt:fetch()
        finally
            Stmt:free()
        end try.

class predicates
    insertTestCases : (odbcConnection ODBCConnection, integer DataSourceId, jsonValue* TestCases).
clauses
    insertTestCases(ODBCConnection, DataSourceId, TestCases) :-
        IsMSSQL = if dbmanagement::ms_sql = dbmanagement::getServerType(ODBCConnection) then true else false end if,
        SQLInsert = if IsMSSQL = true then sql_Insert else sql_InsertOther end if,
        SQLInsertParams = if IsMSSQL = true then sql_InsertParams else sql_InsertParamsOther end if,
        foreach o(Test) in TestCases do
            if AQL = Test:tryGet_string("AQL") and SQL = Test:tryGet_string("SQL") then
                try
                    AQLPrettyPrinted = getPrettyPrintedAQL(AQL),
                    ODBCConnection:execCommand(SQLInsert, [integer(DataSourceId), string(AQLPrettyPrinted), string(SQL)]),
                    if TestParams = Test:tryGet_array("Params") then
                        % SELECT @@IDENTITY on MS-SQL, the matching query on Oracle and PostgreSQL
                        ID = dbUtils::getIdentityValue(ODBCConnection, "wwSQLTests"),
                        foreach a(TestParam) in TestParams do
                            O = jsonObject::new(),
                            O:set_array("Params", TestParam),
                            TestParamStr = O:asString(),
                            ODBCConnection:execCommand(SQLInsertParams, [integer(ID), string(TestParamStr)])
                        end foreach
                    end if
                catch _ do
                    exception::raise_DefiniteUser("Internal Error in 'insertTestCases'")
                end try
            end if
        end foreach.

class predicates
    getPrettyPrintedAQL : (string AQL) -> string AQLPrettyPrinted.
clauses
    getPrettyPrintedAQL(AQL) = AQLPrettyPrinted :-
        AQLObject = jsonObject::fromString(AQL),
        S = outputStream_string::new(),
        aqlPrettyPrint::ppAQLJsonObj(S, AQLObject),
        AQLPrettyPrinted = S:getString().

%=====================================================================================================
% Run test
%=====================================================================================================
clauses
    sqlTestRun(ConnectionString, TestNum, SaveToFiles) :-
        log::write(log::debug, "============ Running SQL Tests ============="),
        if tuple(TotalTests, FailedTests) = tryProcessTests(ConnectionString, TestNum, run, SaveToFiles) then
            log::write(log::debug, "============ Test Statistics ==================="),
            Statistics = string::format("Total number of Tests: %   Failed Tests: %", TotalTests, FailedTests),
            log::write(log::debug, Statistics),
            log::write(log::debug, "============ End Running SQL Tests =============")
        end if.

%=====================================================================================================
% Update test
%=====================================================================================================
clauses
    sqlTestUpdate(ConnectionString, TestNum) :-
        log::write(log::debug, "============ Updating SQL Tests ============="),
        if tuple(TotalTests, UpdatedTests) = tryProcessTests(ConnectionString, TestNum, update) then
            log::write(log::debug, "============ Test Statistics ==================="),
            Statistics = string::format("Total number of Tests: %   Updated Tests: %", TotalTests, UpdatedTests),
            log::write(log::debug, Statistics),
            log::write(log::debug, "============ End Updating SQL Tests =============")
        end if.

%=====================================================================================================
% Compare Results
%=====================================================================================================
clauses
    sqlTestCompareResults(ConnectionString, TestNum, _SaveToFiles) :-
        log::write(log::debug, "============ Compare SQL Test Results ============="),
        if tuple(TotalTests, FailedTests) = tryProcessTests(ConnectionString, TestNum, compareResults, true) then
            log::write(log::debug, "============ Test Statistics ==================="),
            Statistics = string::format("Total number of Tests: %   Failed Tests: %", TotalTests, FailedTests),
            log::write(log::debug, Statistics),
            log::write(log::debug, "========== End Compare SQL Test Results =============")
        end if.

%=====================================================================================================
% Helpers
%=====================================================================================================
domains
    operation = run; update; compareResults.

constants
    execTimeExceededSQLTimeout = 99999.
    %
    sql_GetAll : string = "SELECT Id, dataSourceId, AQL, SQL FROM wwSQLTests ORDER BY dataSourceId, Id".
    sql_GetOneTest : string = "SELECT Id, dataSourceId, AQL, SQL FROM wwSQLTests WHERE Id=? ORDER BY dataSourceId, Id".
    sql_Update : string = "UPDATE wwSQLTests SET SQL=? WHERE Id=?".
    sql_UpdateOrInsertParams : string = @"IF EXISTS (SELECT Id FROM wwSQLTestsParmValues WHERE QueryId=?)
        UPDATE wwSQLTestsParmValues SET ParamValueList=? WHERE QueryID=?
        ELSE INSERT INTO wwSQLTestsParmValues (QueryId, ParamValueList) VALUES(?, ?)".
    % PostgreSQL has no IF in plain SQL: update, and insert only if the update found no row.
    % Parameters: ParamValueList, QueryID, QueryID, ParamValueList
    sql_UpdateOrInsertParamsPostgreSql : string = @"WITH upd AS (
            UPDATE wwSQLTestsParmValues SET ParamValueList = CAST(? AS text) WHERE QueryID = CAST(? AS integer) RETURNING 1)
        INSERT INTO wwSQLTestsParmValues (QueryId, ParamValueList)
        SELECT CAST(? AS integer), CAST(? AS text) WHERE NOT EXISTS (SELECT 1 FROM upd)".
    %
    formatSQL : string = @"DataSource:%

AQL:
%

SQL:
%

".
    formatResults : string = @"DataSource:%

AQL:
%

SQL:
%

Results, Exec time:=%
%
".

class predicates
    tryProcessTests : (string ConnectionString, integer TestNum, operation Op, boolean SaveToFiles = false)
        -> tuple{integer TotalTests, integer NumberOfFailedTests} determ.
clauses
    tryProcessTests(ConnectionString, TestNum, Op, SaveToFiles) = tuple(TotalTests, NumberOfFailedTests) :-
        ODBCConnection = dbmanagement::openNoCheck(ConnectionString),
        ODBCConnection:setConnectAttr_integer(odbc_native::sql_attr_connection_timeout, 180),
        try
            % Initialize necessary components
            timeZones::init(),
            dataSources::initForSQLTests(ODBCConnection),
            Stmt =
                if TestNum = -1 then
                    ODBCConnection:execDirect(sql_GetAll, [])
                else
                    ODBCConnection:execDirect(sql_GetOneTest, [integer(TestNum)])
                end if,
            try
                log::writef(log::all, "Fetch test cases from SQL server"),
                ServerType = dbManagement::getServerType(ODBCConnection),
                AllTests = [ getTest(Stmt, ServerType) || Stmt:fetch_nd() ],
                TotalNumberOfTests = list::length(AllTests),
                log::writef(log::all, "% Test cases. Now generate new SQL and compare with Old SQL", TotalNumberOfTests),
                TestsWithDifferentSQL =
                    [ tuple(TestCaseNo, DataSourceId, JSON, OldSQL, NewSQL, ColTypeList, ColSizeList, IsLongFieldList, ConvertToKeyValuePair,
                            UsedParams)
                    ||
                        tuple(TestCaseNo, DataSourceId, JSON, OldSQL) in AllTests,
                        AQL = jsonObject::fromString(JSON),
                        try
                            tuple(NewSQL, ColTypeList, ColSizeList, IsLongFieldList, _, UsedParams) =
                                attrQueryService::getSQLForQuery(ODBCConnection, DataSourceId, AQL)
                        catch TraceId do
                            log::writef(log::error, "Test %: SQL generation failed: %s", TestCaseNo, describeError(TraceId)),
                            NewSQL = "ERROR",
                            ColTypeList = [],
                            ColSizeList = [],
                            IsLongFieldList = [],
                            UsedParams = setM_redBlack::new()
                        end try,
                        %2DO!!!!
                        ConvertToKeyValuePair = []
                        %OldSQL <> NewSQL
                    ],
                NoOfFailedTests = varM_integer::new(0),
                CurrentDir = directory::getCurrentDirectory(),
                NumberOfTests = list::length(TestsWithDifferentSQL),
                if Op = run or Op = compareResults then
                    prepareDirs(["OldSQLTests", "NewSQLTests"], NumberOfTests, CurrentDir, SaveToFiles)
                end if,
                %
                if Op = compareResults then
                    log::writef(log::all, "% testcases are generating different SQL, now comparing results", NumberOfTests)
                end if,
                foreach
                    tuple(TestCaseNo, DataSourceId, AQL, OldSQL, NewSQL, ColTypeList, ColSizeList, IsLongFieldList, ConvertToKeyValuePair, UsedParams) in
                        TestsWithDifferentSQL
                do
                    if DataSourceName = datasources::tryGetNameByID(ODBCConnection, DataSourceId) then
                        if dataSourceUsable(Op, ODBCConnection, DataSourceID) then
                            if Op = update then
                                AQLJSON = jsonObject::fromString(AQL),
                                parseInput::getAQLQueryInput(AQLJSON, aqlTools::doParametrize, _DataSourceIDNew, _ColSpecs, _QueryRootEntity,
                                    _FilterFromFrontend, _Limit, _Distinct, _SpecialMainGroupHandling, _NULLHandling, _ContinousScroll, _TZFromInput,
                                    _FirstDayInWeek, _FirstMonthOfFiscalYear, ParamValueMapNew, _ReturnSQLStatement, _MinCacheTime,
                                    _MaxCacheAgeInSeconds, _SqlTimeOut, _MaxNumberOfRecords, _NoLock),
                                ParamValueMapNew:set(0, aql::i(0)),
                                foreach tuple(P, _) in ParamValueMapNew do
                                    if not(UsedParams:contains(P)) then
                                        ParamValueMapNew:removeKey(P)
                                    end if
                                end foreach,
                                Obj = jsonObject::new(),
                                Params =
                                    [ o(O) ||
                                        tuple(ParamNo, ParamVal) in ParamValueMapNew,
                                        O = jsonObject::new(),
                                        O:set_integer("ParamNo", ParamNo),
                                        JsonVal = aqlTools::convertAQLValueToJSON(ParamVal),
                                        O:set("ParamVal", JsonVal)
                                    ],
                                Obj:set_array("Params", Params),
                                ParamValueListStr = Obj:asString(),
                                dbUtils::transaction(ODBCConnection,
                                    {  :-
                                        if ServerType = dbmanagement::postgreSql then
                                            ODBCConnection:execCommand(sql_UpdateOrInsertParamsPostgreSql,
                                                [
                                                    string(ParamValueListStr),
                                                    integer(TestCaseNo),
                                                    integer(TestCaseNo),
                                                    string(ParamValueListStr)
                                                ])
                                        else
                                            ODBCConnection:execCommand(sql_UpdateOrInsertParams,
                                                [
                                                    integer(TestCaseNo),
                                                    string(ParamValueListStr),
                                                    integer(TestCaseNo),
                                                    integer(TestCaseNo),
                                                    string(ParamValueListStr)
                                                ])
                                        end if,
                                        ODBCConnection:execCommand(sql_Update, [string(NewSQL), integer(TestCaseNo)])
                                    })
                            elseif Op = run then
                                if SaveToFiles = true then
                                    AQLPrettyPrinted = getPrettyPrintedAQL(AQL),
                                    saveToFile(CurrentDir, string::format(@"OldSQLTests\%d.txt", TestCaseNo),
                                        string::format(formatSQL, DataSourceName, AQLPrettyPrinted, OldSQL)),
                                    saveToFile(CurrentDir, string::format(@"NewSQLTests\%d.txt", TestCaseNo),
                                        string::format(formatSQL, DataSourceName, AQLPrettyPrinted, NewSQL))
                                end if
                            elseif Op = compareResults then
                                try
                                    if [tuple(_, ParamValueMap) | _] = getTestParams(ODBCConnection, TestCaseNo) then
                                        AQLJSON = jsonObject::fromString(AQL),
                                        if tuple(-1, _) in ParamValueMap then
                                            ParamValueMap:removeKey(-1)
                                        end if,
                                        tuple(ExecTimeOld, ResultsOld) =
                                            getResults(ODBCConnection, DataSourceId, AQLJSON, OldSQL, ParamValueMap, ColTypeList, ColSizeList,
                                                IsLongFieldList, ConvertToKeyValuePair),
                                        if NewSQL >< "ERROR" then
                                            parseInput::getAQLQueryInput(AQLJSON, aqlTools::doParametrize, _DataSourceIDNew, _ColSpecs,
                                                _QueryRootEntity, _FilterFromFrontend, _Limit, _Distinct, _SpecialMainGroupHandling, _NULLHandling,
                                                _ContinousScroll, _TZFromInput, _FirstDayInWeek, _FirstMonthOfFiscalYear, ParamValueMapNew,
                                                _ReturnSQLStatement, _MinCacheTime, _MaxCacheAgeInSeconds, _SqlTimeOut, _MaxNumberOfRecords, _NoLock),
                                            if UserID = ParamValueMap:tryGet(-1) then
                                                ParamValueMapNew:set(0, UserID)
                                            elseif UserID = ParamValueMap:tryGet(0) then
                                                ParamValueMapNew:set(0, UserID)
                                            end if,
                                            foreach tuple(P, _) in ParamValueMapNew do
                                                if not(UsedParams:contains(P)) then
                                                    ParamValueMapNew:removeKey(P)
                                                end if
                                            end foreach,
                                            tuple(ExecTimeNew, ResultsNew) =
                                                getResults(ODBCConnection, DataSourceId, AQLJSON, NewSQL, ParamValueMapNew, ColTypeList, ColSizeList,
                                                    IsLongFieldList, ConvertToKeyValuePair)
                                        else
                                            ExecTimeNew = execTimeExceededSQLTimeout,
                                            ResultsNew = []
                                        end if,
                                        SOldResults = outputStream_string::new(),
                                        jsonPrettyPrint::ppArray(SOldResults, list::sort(ResultsOld)),
                                        OldResultsAsString = SOldResults:getString(),
                                        SNewResults = outputStream_string::new(),
                                        jsonPrettyPrint::ppArray(SNewResults, list::sort(ResultsNew)),
                                        NewResultsAsString = SNewResults:getString(),
                                        ExecTimeNewStr =
                                            if ExecTimeNew = execTimeExceededSQLTimeout then
                                                "OldSQL Timeout Period exceeded the specified Limit"
                                            else
                                                toString(ExecTimeNew)
                                            end if,
                                        if OldResultsAsString >< NewResultsAsString then
                                            Result = "Fail",
                                            NoOfFailedTests:inc()
                                        else
                                            Result = "Success"
                                        end if,
                                        log::writef(log::all, "%, %: %,  OldTime=%, NewTime=%", DataSourceName, TestCaseNo, Result, ExecTimeOld,
                                            ExecTimeNew),
                                        if OldResultsAsString >< NewResultsAsString then
                                            AQLPrettyPrinted = getPrettyPrintedAQL(AQL),
                                            saveToFile(CurrentDir, string::format(@"OldSQLTests\%d.txt", TestCaseNo),
                                                string::format(formatResults, DataSourceName, AQLPrettyPrinted, OldSQL, ExecTimeOld,
                                                    OldResultsAsString)),
                                            saveToFile(CurrentDir, string::format(@"NewSQLTests\%d.txt", TestCaseNo),
                                                string::format(formatResults, DataSourceName, AQLPrettyPrinted, NewSQL, ExecTimeNewStr,
                                                    NewResultsAsString))
                                        end if
/*
                            ExectimeDiffPCT = (ExecTimeNew - ExecTimeOld) / ExecTimeOld,
                            if ExecTimeNew > 0.1 and ExectimeDiffPCT > 0.5 and OldResultsAsString = NewResultsAsString then
                                saveToFile(CurrentDir, string::format(@"OldSQLTests\%d.txt", TestCaseNo),
                                    string::format(formatResults, DataSourceName, AQLPrettyPrinted, OldSQL, ExecTimeOld, OldResultsAsString)),
                                saveToFile(CurrentDir, string::format(@"NewSQLTests\%d.txt", TestCaseNo),
                                    string::format(formatResults, DataSourceName, AQLPrettyPrinted, NewSQL, ExecTimeNewStr, NewResultsAsString))
                            end if
*/
                                    end if
                                finally
                                    succeed
                                end try
                            end if
                        else
                            log::writef(log::all, "DataSource % not accessible", DataSourceName)
                        end if
                    else
                        log::writef(log::all, "DataSource % not available", DataSourceId)
                    end if
                end foreach,
                NumberOfFailedTests = if Op = compareResults then NoOfFailedTests:value else list::length(TestsWithDifferentSQL) end if,
                TotalTests = list::length(AllTests)
            finally
                Stmt:free(),
                ODBCConnection:disconnect()
            end try
        catch TraceID do
            handleException(TraceID),
            fail
        end try.

% Only compareResults reads from the data source. run and update work from the SQL already
% generated, so probing the connection there only hid their output when it was unreachable.
class predicates
    dataSourceUsable : (operation Op, odbcConnection, integer DataSourceID) determ.
clauses
    dataSourceUsable(Op, _, _) :-
        Op >< compareResults,
        !.
    dataSourceUsable(_, ODBCConnection, DataSourceID) :-
        DataSourceConnection = dataSources::tryGetConnection(ODBCConnection, DataSourceID),
        DataSourceConnection:disconnect().

class predicates
    describeError : (exception::traceId TraceId) -> string Description.
clauses
    describeError(TraceId) = Description :-
        if D = exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException) and
            Value = exception::tryGetExtraInfo(D, "jsonRpcErrorObject") and Value = object(Obj)
        then
            Error = uncheckedConvert(jsonRpcError, Obj),
            Description = Error:message
        elseif UserMessage = exceptionDump::tryGetUserMessage(TraceId) then
            % same fallback chain the JSON-RPC layer uses (jsonRpcApiMap::call_json2_async)
            Description = UserMessage
        else
            Description = "unknown error"
        end if.

class predicates
    prepareDirs : (string* Dirs, integer NumberOfTests, string CurrentDir, boolean SaveToFiles).
clauses
    prepareDirs(Dirs, NumberOfTests, CurrentDir, SaveToFiles) :-
        foreach Dir in Dirs do
            NormDir = string::concat(CurrentDir, "\\", Dir),
            try
                directory::forAllFiles(NormDir, { (F) :- file::delete(F) }, "*.*", false),
                if directory::existExactDirectory(NormDir) then
                    directory::deleteDirectory(NormDir)
                end if
            catch _ do
                succeed % in case if some app blocks directory/files from being deleted
            end try
        end foreach,
        if NumberOfTests <> 0 and SaveToFiles = true then
            foreach Dir in Dirs do
                NormDir = string::concat(CurrentDir, "\\", Dir),
                if not(directory::existExactDirectory(NormDir)) then
                    fileSystem_api::createDirectory(Dir, windowsAPI::nullSecurityAttributes)
                end if
            end foreach,
            directory::setCurrentDirectory(CurrentDir)
        end if.

class predicates
    handleException : (exception::traceId TraceId).
clauses
    handleException(TraceId) :-
        if D = exception::tryGetDescriptor(TraceId, exception::nativeCallException) and
            unsigned(ErrorCode) = exception::tryGetExtraInfo(D, "ErrorCode")
        then
            if ErrorCode = winErrors::error_connection_invalid
                or ErrorCode = winErrors::error_netname_deleted
                or ErrorCode = winErrors::error_sem_timeout
                or ErrorCode = winErrors::error_operation_aborted
            then
                if ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription") then
                    log::writef(log::debug, "% (%)", ErrorDescription, ErrorCode)
                else
                    log::writef(log::debug, "Communication between server and client terminated (errorcode=%)", ErrorCode)
                end if
            elseif ErrorCode = winErrors::error_invalid_parameter then
                if ErrorDescription = exception::tryGetExtraInfo(D, "ErrorDescription") then
                    log::writef(log::error, "% (%)", ErrorDescription, ErrorCode)
                end if
            else
                log::write(log::error, "Unknown error")
            end if
        else
            log::write(log::error, "Unknown error: no extra info")
        end if.

class predicates
    saveToFile : (string Directory, string Filename, string Content).
clauses
    saveToFile(Directory, FileName, Content) :-
        FullFileName = filename::normalize(string::concat(Directory, @"\", FileName)),
        file::writeStringUtf8(FullFileName, Content).

class predicates
    getTest : (odbcStatement, dbManagement::sqlServerType) -> tuple{integer Id, integer DataSourceId, string AQL, string SQL}.
clauses
    getTest(Stmt, ServerType) = tuple(Id, DataSourceId, AQL, SQL) :-
        if ServerType = dbmanagement::oracle then
            Stmt:bindCol_string(3, 10000),
            Stmt:bindCol_string(4, 10000)
        end if,
        Id = Stmt:getColumnValue_integer(1),
        DataSourceId = Stmt:getColumnValue_integer(2),
        AQL = Stmt:getColumnValue_string(3),
        SQL = Stmt:getColumnValue_string(4).

constants
    sql_GetTestParams : string = "SELECT ParamValueList FROM wwSQLTestsParmValues WHERE QueryID = ?".

class predicates
    getTestParams : (odbcConnection ODBCConnection, integer QueryId) -> tuple{string Params, aql::paramValueMap ParamValueMaps}*.
clauses
    getTestParams(ODBCConnection, QueryId) = ParamValueMaps :-
        Stmt = ODBCConnection:execDirect(sql_GetTestParams, [integer(QueryId)]),
        try
            if dbmanagement::oracle = dbmanagement::getServerType(ODBCConnection) then
                Stmt:bindCol_string(1, 102400)
            end if,
            ParamValueMaps =
                [ tuple(TestParamStr, ParamValueMap) ||
                    Stmt:fetch_nd(),
                    TestParamStr = Stmt:getColumnValue_string(1),
                    TestParamJSON = jsonObject::fromString(TestParamStr),
                    Params = TestParamJSON:get_array("Params"),
                    ParamValueMap = mapM_redBlack{integer, aql::value}::new(),
                    foreach o(O) in Params do
                        ParamNo = O:get_integer("ParamNo"),
                        ParamValJSON = O:get("ParamVal"),
                        ParamValAQL = aqlTools::convertJSONToAQLValue(ParamValJSON),
                        ParamValueMap:set(ParamNo, ParamValAQL)
                    end foreach
                ]
        finally
            Stmt:free()
        end try.

class predicates
    getResults : (odbcConnection ODBCConnection, integer DataSourceID, jsonObject AQL, string SQL, aql::paramValueMap ParamValueMap,
        attribute::attributetype* ColTypeList, integer* ColSizeList, boolean* IsLongFieldList, boolean* ConvertToKeyValuePair)
        -> tuple{real ExecTime, jsonValue* ArrayOfArrays}.
clauses
    getResults(ODBCConnection, DataSourceID, AQL, SQL, ParamValueMap, ColTypeList, ColSizeList, IsLongFieldList, ConvertToKeyValuePair) =
            tuple(ExecTime, ValueResult) :-
        DataSourceConnection = dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            DBLayer = callODBC::new(),
            parseInput::getAQLQueryInput(AQL, aqlTools::doParametrize, _, _ColSpecs, _, _FilterFromFrontend, _Limit, _Distinct,
                _SpecialMainGroupHandling, NULLHandling, _ContinousScroll, _TZFromInput, _ParamValueMap, _ReturnSQLStatement, _MinCacheTime,
                _MaxCacheAgeInSeconds, _SqlTimeOut, MaxNumberOfRecords, _NoLock),
            ParamTypeMap = aqlTools::genParamTypeMapFromParamValueMap(ParamValueMap),
            QueryTime = time::now(),
            UserID = 1,
            SqlTimeOut = 60 * 60, %Run up to one hour!
            StartTime = performanceCounter::getTick(),
            tuple(ValueResult, _) =
                DBLayer:getResults(DataSourceConnection, SQL, ColTypeList, ColSizeList, NULLHandling, ParamValueMap, ParamTypeMap, IsLongFieldList,
                    ConvertToKeyValuePair, SqlTimeOut, MaxNumberOfRecords, UserId, QueryTime, jsonObject::new(), core::none, dbmanagement::ms_sql, -1),
            EndTime = performanceCounter::getTick(),
            ExecTime = (EndTime - StartTime) / 10 ^ 7
        catch TraceId do
            if D = exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException) and
                Value = exception::tryGetExtraInfo(D, "jsonRpcErrorObject") and Value = object(Obj)
            then
                Error = uncheckedConvert(jsonRpcError, Obj),
                ValueResult = [s(string::concat("Error:", Error:message))]
            else
                ValueResult = [s("Unknown error")]
            end if,
            ExecTime = execTimeExceededSQLTimeout
        finally
            DataSourceConnection:disconnect()
        end try.

end implement compareResults
