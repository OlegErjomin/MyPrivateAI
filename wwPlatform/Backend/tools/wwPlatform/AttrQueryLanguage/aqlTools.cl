% Copyright PDC

namespace wwPlatform

class aqlTools
    open core, aql

predicates
    tryConvertStringToRelationOP : (string RelationOP) -> relationOp determ.

predicates
    convertStringToRelationOP : (string RelationOP) -> relationOp.

predicates
    convertRelationOPToString : (relationOp) -> string RelationOP.

predicates
    attributeType2SQLType : (attribute::attributetype, dbmanagement::sqlServerType) -> string SQLType.

predicates
    getAQLTypeFromString : (string In) -> wwPlatform\attribute::attributetype Type.

predicates
    convertTimepartKindToString : (timepartKind) -> string TimePartStr.

predicates
    convertStringToTimepartKind : (string TimePartStr) -> timepartKind.
    str_TimePartKind : (string TimePartStr, timepartKind) determ (i,o) procedure (o,i) multi (o,o).

predicates
    getUnitsInOneDay : (timepartKind) -> real UnitsInOneDay.

predicates
    getMonthsInDatePart : (timepartKind) -> real Units.

predicates
    calcAQLValueType : (aql::value) -> attribute::attributetype.

predicates
    calcAQLValueListType : (aql::value*) -> attribute::attributetype.

predicates
    convertJSONToAQLValue : (json::jsonValue) -> aql::value.

predicates
    convertAQLValueToJSON : (aql::value) -> json::jsonValue.

predicates
    convertStringToAgregationSpec : (string AgregationString) -> aggregationKind.

predicates
    str_Aggregation : (string AgregationString, aggregationKind [out]) determ.

domains
    conversionFunction = (expression E) -> expression EConverted determ.

predicates
    convExpr : (expression, conversionFunction) -> expression ConvertedExpression.

domains
    traverseFunction = (expression E) determ.

domains
    parametrize = doParametrize; doNotParametrize.

predicates
    traverseExpr : (expression, traverseFunction).

predicates
    genParamTypeMapFromParamValueMap : (paramValueMap) -> paramTypeMap.

predicates
    createParamTypeMapFromList : (paramType*) -> paramTypeMap.

predicates
    convertFilterWithConstantValuesToFilterWithParmReferences : (expression FilterWithConstantValues, continousScrollSpec, parametrize,
        paramValueMap, integer InitParamNo) -> tuple{expression FilterWithParmReferences, continousScrollSpec}.

predicates
    dropLastListElem : (Typ*) -> Typ*.

predicates
    tryDropLastListElem : (Typ*) -> Typ* determ.

predicates
    reduce : (aql::expression Left) -> aql::expression Result.

predicates
    dropLastAttributeNameFromPath : (string* AttrRef) -> string* EntityRef.

predicates
    tryGetEntityRefFromPath : (string* EntityAttrRef) -> string* EntityRef determ.
    getEntityRefFromPath : (string* EntityAttrRef) -> string* EntityRef.

predicates
    tryGetAttributeNameFromPath : (string* AttributeRef) -> string LastAttributeName determ.
    getAttributeNameFromPath : (string* AttributeRef) -> string LastAttributeName.

predicates
    substituteUserID : (aql::expression From, integer UserID) -> aql::expression To.

predicates
    constructParamDeclarationMS : (varM{string} Str, aql::value V, string SValue) -> string Declaration.
    constructParamDeclarationOracle : (varM{string} Str, aql::value V, string SValue, integer) -> string Declaration.

predicates
    tryConvertAQLListToString : (aql::value V) -> string S determ.

end class aqlTools
