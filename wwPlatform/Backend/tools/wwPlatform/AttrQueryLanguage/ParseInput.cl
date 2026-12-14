% Copyright PDC

namespace wwPlatform

class parseInput
    open core, aql, json

predicates
    getAQLQueryInput : (jsonObject ArgMap, aqlTools::parametrize ParametrizeSQL, integer DataSourceID [out], colSpec* ColSpecs [out],
        core::optional{string} QueryRootEntity [out], expression Filter [out], integer Limit [out], boolean Distinct [out],
        boolean SpecialMainGroupHandling [out], nullHandling NullHandling [out], continousScrollSpec ContinousScrollSpec [out],
        string QueryTimeZone [out], integer QueryFirstDayInWeek [out], integer FirstMonthOfFiscalYear [out], paramValueMap ParamValueMap [out],
        boolean ReturnSQLStatement [out], integer MinCacheTime [out], integer MaxCacheAgeInSeconds [out], integer SqlTimeOut [out],
        integer MaxNumberOfRecords [out], boolean NoLock [out]).

predicates
    getAttributeListFromArray : (jsonValue* JSONAttributeReferenceList) -> string* AttributeReference.

predicates
    getFilterForGetEditValueSet : (jsonObject, aqlTools::parametrize) -> tuple{expression Filter, paramValueMap}.

predicates
    jsonFilter2AQLFilterExpression : (json::jsonValue* JSONFilterList, forParametrizing ExParams = core::none) -> aql::expression.

domains
    forParametrizing = core::optional{tuple{paramValueMap ParamValueMap, varM_integer ParamCounter, aqlTools::parametrize ParametrizeSQL}}.

predicates
    getExpressionFromSyntaxTree : (jsonObject, forParametrizing ExParams = core::none) -> aql::expression.

predicates
    getTimeZone : (jsonObject ArgMap) -> timeZone.

end class parseInput
