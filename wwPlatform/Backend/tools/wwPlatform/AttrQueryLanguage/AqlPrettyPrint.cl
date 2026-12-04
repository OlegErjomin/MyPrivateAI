% Copyright PDC

namespace wwPlatform

class aqlPrettyPrint
    open aql

predicates
    ppAQL : (outputStream S, aqlQuery AQL, attribute::attributetype* OutputTypeList).
    ppParamList : (outputStream S, paramValue* ParamList).
    ppAQLJsonObj : (outputStream S, jsonObject AQL).
    getStrFromValue : (aql::value Value) -> string StrValue.

end class aqlPrettyPrint
