% Copyright PDC

namespace wwPlatform

class cache
    open core, aql, json

domains
    resultsKey = tuple{integer DataSourceId, string SQLStatement, paramValue* ParamValueList, nullHandling NULLSHandlingRules}.

predicates
    addSQL : (integer DataSourceID, aqlQuery, string SQLStatement, attribute::attributetype* ColsTypeList, integer* ColSizeList,
        boolean* IsLongFieldList, boolean* ConvertToKeyValuePair, integer QueryID, jsonObject AQLQuery, setM{integer} UsedParams).

predicates
    tryGetSQL : (integer DataSourceID, aqlQuery)
        -> tuple{string SQLStatement, attribute::attributetype* ColsTypeList, integer* ColSizeList, boolean* IsLongFieldList,
                boolean* ConvertToKeyValuePair, integer QueryID, jsonObject AQLQuery, setM{integer} UsedParams} determ.

predicates
    getCachedAQLSQL : (integer DataSourceID) -> tuple{integer QueryID, string SQLStatement, jsonObject AQLQuery, jsonValue* Params}*.

predicates
    addResults : (resultsKey Key, jsonValue* ResultsFromSQL, real SQLExecTime, integer MaxCacheAgeInSeconds, integer QueryID, boolean NoError = true).

predicates
    tryGetResults : (resultsKey Key, integer MinCacheTime, integer MaxCacheAgeInSeconds)
        -> tuple{jsonValue* ResultsFromSQL, real SQLExecTime, integer AgeInSeconds, boolean NoError} determ.

predicates
    clearCache : (integer DataSourceID).

predicates
    addCachedQueryEntity : (entityModel::entityMap).
    addCachedResultEntity : (entityModel::entityMap).

end class cache
