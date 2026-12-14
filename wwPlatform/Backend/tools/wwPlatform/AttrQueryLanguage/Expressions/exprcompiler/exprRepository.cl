% Copyright PDC

namespace wwPlatform

class exprRepository

predicates
    getFuncType : (string Name, integer NumOfParams, string* TypeList, core::optional{entity Entity}) -> string Type.
    getFuncTypeWithCursor : (string Name, integer NumOfParams, string* TypeList, pfc\syntax\syntax::cursor Position, core::optional{entity Entity})
        -> string Type.
    tryGetTemplate : (string FuncName, integer NumOfParams, dbmanagement::sqlServerType SQLServerType) -> string SQLTemplate determ.
    genSQLFromTemplate : (string FName, string Template, string* ArgList, dbmanagement::sqlServerType SQLServerType) -> string SQL.
    getFunctionPosition : (pfc\syntax\syntax::cursor Cursor, unsigned LineNumberStart [out], unsigned LinePositionStart [out],
        unsigned LineNumberEnd [out], unsigned LinePositionEnd [out]).
    getFuncReturnValueSize : (string FuncName) -> integer Size.
    isFunctionDefined : (string FuncName) determ.
    isFunctionDefined : (string FuncName, integer NumberOfParams) determ.

end class exprRepository
