% Copyright PDC

namespace wwPlatform

class callPredefined
    open core, aql, json

predicates
    getResults : (odbcConnection OdbcConnection, aql::aqlQuery, paramValueMap, entityModel::predefinedEntityCallBack Callback)
        -> tuple{jsonValue* ArrayOfArrays, attribute::attributetype* TypeList}.

end class callPredefined
