% Copyright PDC

namespace wwPlatform

interface genSQL
    open core, aql, attribute, aqlTools

predicates
    genReadSQLStatement : (aqlQuery, paramValueMap, paramTypeMap, parametrize ParameterizedSQL)
        -> tuple{string SQLStatement, attributetype* ColTypeList, integer* ColTypeSize, boolean* IsLongFieldList, boolean AddToCache,
                setM{integer} UsedParams}.
    genDeleteSQLStatement : (string EntityName, boolean IsSysDeletedExists, string* Atributes, json::jsonValue* ValueList)
        -> tuple{string SQLStatement, attributetype* TypeList}.
    genUpdateSQLStatement : (string EntityName, string* OldAttributes, json::jsonValue* OldValueList, string* NewAtributes)
        -> tuple{string SQLStatement, attributetype* OldTypeList, attributetype* NewTypeList}.
    genInsertSQLStatement : (string EntityName, string* NewAtributes, json::jsonValue* NewValueList)
        -> tuple{string SQLStatement, string* NewAttributeNames, json::jsonValue* NewValueList, attributetype* NewTypeList}.
    genReadForEditSQLStatement2 : (aqlQuery, paramValueMap, paramTypeMap, parametrize ParameterizedSQL)
        -> tuple{string SQLStatement, attributetype* TypeList, integer* SizeList, boolean* ConvertToKeyValuePair, boolean* IsLongFieldList,
                boolean AddToCache, setM{integer} UsedParams}.

predicates
    getReferredEntityList : (aql::colspec* ColSpecs) -> string* Entity.
    extractSystemVersionedFilter : (aql::colspec* ColSpecs) -> expression Filter.

predicates
    expandFiltersToFullPath : (string CommonRoot, expression FilterWithAbreviatedPaths) -> expression FilterWithFullPaths.

predicates
    getSQLParameters : (aql::paramValueMap) -> string Parameters.

end interface genSQL
