% Copyright PDC

interface exprCompiler
    open json

predicates
    compile : (odbcConnection ODBCConnection, integer DataSourceID, string Text, jsonValue* Variable, boolean IsDataSet) -> json::jsonValue Result.
    compileForEntityModel : (odbcConnection, wwPlatform\entityModel, string Text, integer DataSourceId) -> json::jsonValue Result.
    validateAttrRefList : (wwPlatform\entityModel EntityModel, string* AttributeList, pfc\syntax\syntax::cursor* PositionList = []).

end interface exprCompiler
