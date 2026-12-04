class exprfunctions

predicates
    init : ().
    getFuncType : (string Name, integer NumOfParams, string* TypeList) -> string Type.
    getFuncSQLTemplate : (string FuncName, integer NumOfParams) -> string SQLTemplate.

end class exprfunctions
