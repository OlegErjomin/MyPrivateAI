% Copyright (c) PDC A/S

namespace wwPlatform

implement activeButton
    open core

clauses
    init() :-
        attrQueryService::addActiveButtonListener(activeButtonExecute).

class predicates
    activeButtonExecute : (odbcConnection ODBCConnection, integer UserID, jsonObject JSONObject).
clauses
    activeButtonExecute(ODBCConnection, _UserID, JSONObject) :-
        DataSourceID = JSONObject:get_integer_default("dataSourceID", 1),
        Name = JSONObject:get_string("name"),
        ExprText = JSONObject:get_string("expr"),
        Variables = if Array = JSONObject:tryGet_array("variables") then Array else [] end if,
        Compiler = exprcompiler::new(outputStream_string::new()),
        _Result = Compiler:compile(ODBCConnection, DataSourceID, ExprText, Variables).

end implement activeButton
