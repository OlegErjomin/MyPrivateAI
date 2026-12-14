% Copyright PDC

namespace wwPlatform

implement cache
    open core, wwPlatform, json, aql

%=====================================================================================================
% AQL2SQL is cached forever
% Results are casched:
%       - for maximum tme of "maxCacheLiveTime"
%       - but refreshed if MaxCacheTime for widget is exceeded
%       - but keept at minimum at minCacheTime
%
% The results cashe are checked for MaxLiveTime at "cacheCheckInternal"
%=====================================================================================================
constants
    ticksPerSecond : unsigned64 = 10 ^ 7.
    % @short Number of ticks per second. Ticks are 100ns and hence it takes 10^7 for a second
    cacheCheckInternal = 60 * ticksPerSecond.

class facts
    sql_cache :
        mapM{tuple{integer DataSourceID, aqlQuery},
            tuple{string SQLStatement, attribute::attributetype* TypeList, integer* SizeList, boolean* IsLongFieldList,
                    boolean* ConvertToKeyValuePair, integer QueryID, jsonObject AQLQuery, setM{integer} UsedParams}} :=
        mapM_redBlack_cas::new().
    results_cache :
        mapM{resultsKey,
            tuple{gmtTimeValue SaveTime, integer MaxCacheAgeInSeconds, jsonValue* Result, real SQLTime, integer QueryID, boolean NoError}} :=
        mapM_redBlack_cas::new().
    nextCheckForExpiredcache : gmtTimeValue := time::getCurrentGmtTimeValue() + cacheCheckInternal.

%=====================================================================================================
% addcacheResults
%=====================================================================================================
clauses
    addResults(Key, Results, SQLTime, MaxCacheAgeInSeconds, QueryID, NoError) :-
        results_cache:set(Key, tuple(time::getCurrentGmtTimeValue(), MaxCacheAgeInSeconds, Results, SQLTime, QueryID, NoError)).

%=====================================================================================================
% tryGetcachedResults
%=====================================================================================================
clauses
    tryGetResults(SQLKey, MinCacheTime, MaxCacheAgeInSeconds) = tuple(Results, ExecTime, AgeInSeconds, NoError) :-
        Now = time::getCurrentGmtTimeValue(),
        if Now > nextCheckForExpiredcache then
            foreach
                tuple(OldKey, tuple(SaveTime, MaxCacheAgeInSeconds, _, _, _, _)) = results_cache:getAll_nd() and
                Now > SaveTime + MaxCacheAgeInSeconds * ticksPerSecond
            do
                results_cache:removeKey(OldKey)
            end foreach,
            nextCheckForExpiredcache := Now + cacheCheckInternal
        end if,
        tuple(SaveTime, _, Results, ExecTime, _, NoError) = results_cache:tryGet(SQLKey),
        Age = Now - SaveTime,
        MaxCacheAgeInTicks = MaxCacheAgeInSeconds * ticksPerSecond,
        MinCacheTimeInTicks = MinCacheTime * ticksPerSecond,
        if Age > MaxCacheAgeInTicks and Now > SaveTime + MinCacheTimeInTicks then
            results_cache:removeKey(SQLKey),
            fail
        end if,
        AgeInSeconds = convert(integer, Age div ticksPerSecond).

%=====================================================================================================
% addcacheResults
%=====================================================================================================
clauses
    addSQL(DataSourceID, AQLQuery, SQLStatement, ColsTypeList, ColsSizeList, IsLongFieldList, ConvertToKeyValuePair, QueryID, AQLQueryJSON,
            UsedParams) :-
        sql_cache:set(tuple(DataSourceID, AQLQuery),
            tuple(SQLStatement, ColsTypeList, ColsSizeList, IsLongFieldList, ConvertToKeyValuePair, QueryID, AQLQueryJSON, UsedParams)).

%=====================================================================================================
% tryGetcachedResults
%=====================================================================================================
clauses
    tryGetSQL(DataSourceID, Key) = sql_cache:tryGet(tuple(DataSourceID, Key)).

%=====================================================================================================
% getCachedAQLSQL
%=====================================================================================================
clauses
    getCachedAQLSQL(DataSourceID) =
        [ tuple(QueryID, SQLStatement, AQLQuery, Params) ||
            tuple(tuple(DataSourceID, _), tuple(SQLStatement, _, _, _, _, QueryID, AQLQuery, _)) = sql_cache:getAll_nd(),
            Params = getCachedResults(DataSourceID, SQLStatement)
        ].

class predicates
    getCachedResults : (integer DataSourceID, string SQLStatement) -> jsonValue* Params.
clauses
    getCachedResults(DataSourceID, SQLStatement) = Params :-
        Params =
            [ a(Param) ||
                tuple(DataSourceId, SQLStatement, ParamValueList, _) = results_cache:getKey_nd(),
                Param =
                    [ o(O) ||
                        tuple(ParamNo, ParamVal) in ParamValueList,
                        O = jsonObject::new(),
                        O:set_integer("ParamNo", ParamNo),
                        JsonVal = aqlTools::convertAQLValueToJSON(ParamVal),
                        O:set("ParamVal", JsonVal)
                    ]
            ].

%=====================================================================================================
% Clear Cache
%=====================================================================================================
clauses
    clearCache(DataSourceID) :-
        foreach tuple(Key, _) in sql_cache and tuple(DatasourceID, _) = Key do
            sql_cache:removeKey(Key)
        end foreach,
        foreach tuple(Key, _) in results_cache and tuple(DatasourceID, _, _, _) = Key do
            results_cache:removeKey(Key)
        end foreach.

%=====================================================================================================
% Adding predefined Entities for Default datasource: #CachedQuery
%=====================================================================================================
clauses
    addCachedQueryEntity(EntityMap) :-
        AttributeList =
            [
                tuple("DataSource", attribute::s, "Data Source", "Data Source"),
                tuple("QueryID", attribute::r, "Query ID", "Query ID"),
                tuple("AQLQuery", attribute::s, "AQL Query", "AQL Query"),
                tuple("SQLStatement", attribute::s, "SQL Statement", "SQL Statement")
            ],
        Attributes = mapM_redBlack::new(),
        foreach tuple(Name, Type, Description, Label) in AttributeList do
            Attribute = attribute::newPredef(Name, Type, Description, Label),
            Attributes:set(Name, Attribute)
        end foreach,
        entityModel::addPredefinedEntityEx(EntityMap, "#CachedQuery", "", "", "", "Queries", Attributes, "Built-in entity to see cached queries", "",
            false, false, getCachedQueries).

class predicates
    getCachedQueries : entityModel::predefinedEntityCallBack.
clauses
    getCachedQueries(ODBCConnection, AQLQuery, ParamValueMap) = tuple(Result, [attribute::s, attribute::r, attribute::s, attribute::s]) :-
        AQLQuery = aql::aqlQuery(_, _, Filter, _, _, _, _, _, _, _, _, _, _, _),
        FilteredQueryID =
            if Filter = aql::relation(aql::attrRef([_, "QueryID"], aql::getLinkedValue), aql::eq, aql::parameter(ParamNo), _) and
                aql::i(Val) = ParamValueMap:tryGet(ParamNo)
            then
                Val
            else
                -1
            end if,
        Result =
            [ json::a([json::s(DataSourceName), json::r(QueryID), json::s(SAQLQuery), json::s(SQLNormalized)]) ||
                tuple(tuple(DataSourceID, CachedAQLQuery), tuple(SQLStatement, ColTypeList, _, _, _, QueryID, _, _)) = sql_cache:getAll_nd(),
                if FilteredQueryID = QueryID or FilteredQueryID = -1 then
                    L = [ ParamList || tuple(tuple(_, _, ParamList, _), tuple(_, _, _, _, QueryID, _)) = results_cache:getAll_nd() ],
                    if L = [] then
                        ParameterList = []
                    else
                        L = [ParameterList | _]
                    end if,
                    SQL1 = string::replaceAll(SQLStatement, "<", "&lt;"),
                    SQL2 = string::replaceAll(SQL1, ">", "&gt;"),
                    Str = varM::new(SQL2),
                    foreach tuple(_, P) in ParameterList do
                        S = aqlPrettyPrint::getStrFromValue(P),
                        ParamStr = if P = aql::datetime(_) or P = aql::date(_) or P = aql::time(_) then string::concat("'", S, "'") else S end if,
                        Str:value := string::replaceFirst(Str:value, "?", ParamStr)
                    end foreach,
                    SQLNormalized = Str:value,
                    DataSourceName = dataSources::getNameByID(ODBCConnection, DataSourceID),
                    S = outputStream_string::new(),
                    aqlPrettyPrint::ppAQL(S, CachedAQLQuery, ColTypeList),
                    SAQLQuery = S:getString()
                else
                    fail
                end if
            ].

%=====================================================================================================
% Adding predefined Entities for Default datasource: #CachedResult
%=====================================================================================================
clauses
    addCachedResultEntity(EntityMap) :-
        AttributeList =
            [
                tuple("QueryID", attribute::r, "Query ID", "Query ID"),
                tuple("SaveTime", attribute::datetime, "Save Time", "Save Time"),
                tuple("ParamList", attribute::s, "Parameter List", "Parameter List"),
                tuple("AgeInSeconds", attribute::r, "Age In Seconds", "Age In Seconds"),
                tuple("MaxAgeInSeconds", attribute::r, "Max Age In Seconds", "Max Age In Seconds"),
                tuple("SQLExecutionTIme", attribute::r, "SQL Execution TIme", "SQL Execution TIme")
            ],
        Attributes = mapM_redBlack::new(),
        foreach tuple(Name, Type, Description, Label) in AttributeList do
            Attribute = attribute::newPredef(Name, Type, Description, Label),
            Attributes:set(Name, Attribute)
        end foreach,
        entityModel::addPredefinedEntityEx(EntityMap, "#CachedResult", "", "", "", "Results", Attributes, "Built-in entity to see cached results",
            "", false, false, getCachedResults).

class predicates
    getCachedResults : entityModel::predefinedEntityCallBack.
clauses
    getCachedResults(_ODBCConnection, AQLQuery, ParamValueMap) =
            tuple(Result, [attribute::r, attribute::datetime, attribute::s, attribute::r, attribute::r, attribute::r]) :-
        AQLQuery = aql::aqlQuery(_, _, Filter, _, _, _, _, _, _, _, _, _, _, _),
        FilteredQueryID =
            if Filter = aql::relation(aql::attrRef([_, "QueryID"], aql::getLinkedValue), aql::eq, aql::parameter(ParamNo), _) and
                aql::i(Val) = ParamValueMap:tryGet(ParamNo)
            then
                Val
            else
                -1
            end if,
        Result =
            [ json::a(
                    [
                        json::r(QueryID),
                        json::s(StrSaveTime),
                        json::s(SParamList),
                        json::r(CacheAgeInSeconds),
                        json::r(MaxCacheAgeInSeconds),
                        json::r(SQLExecTime)
                    ])
            ||
                tuple(tuple(_DataSourceId, _SQLStatement, ParamValueList, _NULLSHandlingRules),
                        tuple(SaveTime, MaxCacheAgeInSeconds, _Result, SQLExecTime, QueryID, _))
                    = results_cache:getAll_nd(),
                if FilteredQueryID = QueryID or FilteredQueryID = -1 then
                    S = outputStream_string::new(),
                    aqlPrettyPrint::ppParamList(S, ParamValueList),
                    SParamList = S:getString(),
                    StrSaveTime = iso8601::formatAsISO8601DateTime(SaveTime),
                    Now = time::getCurrentGmtTimeValue(),
                    CacheAgeInSeconds = convert(integer, (Now - SaveTime) div ticksPerSecond)
                else
                    fail
                end if
            ].

end implement cache
