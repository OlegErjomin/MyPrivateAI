% Copyright PDC

namespace wwPlatform

implement exprCompiler
    open core, json, pfc\syntax\

facts
    outputStream : outputStream_string [constant].
    entityModel : wwPlatform\entityModel := erroneous.
    odbcConn : odbcConnection := erroneous.

clauses
    new(OutputStream) :-
        outputStream := OutputStream.

%=====================================================================================================
% Compile text to JSON abstract syntax tree
%=====================================================================================================
domains
    varMap = mapM{string VarName, string VarType}.

clauses
    compileForEntityModel(ODBCConnection, EntityModel, Text, DataSourceId) = Result :-
        odbcConn := dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            entityModel := EntityModel,
            Result = compileHelper(Text, mapM_redBlack::new())
        finally
            odbcConn:disconnect()
        end try.

clauses
    compile(ODBCConnection, DataSourceID, Text, Variables, IsDataSet) = Result :-
        odbcConn := dataSources::getConnection(ODBCConnection, DataSourceID),
        try
            entityModel := dataSources::getEntityModel(OdbcConnection, DataSourceID),
            VarMap = mapM_redBlack::new(),
            foreach o(O) in Variables do
                if s(Name) = O:tryGet("name") and s(Type) = O:tryGet("type") then
                    VarMap:set(Name, Type)
                end if
            end foreach,
            VarMap:set("@UserID", "i"),
            Result = compileHelper(Text, VarMap, IsDataSet)
        finally
            odbcConn:disconnect()
        end try.

predicates
    compileHelper : (string Text, varMap VarMap, boolean IsDataSet = false) -> json::jsonValue Result.
clauses
    compileHelper(Text, VarMap, IsDataSet) = o(Result) :-
        Result = jsonObject::new(),
        TextNorm = replaceEscapesInText(Text),
        S = outputStream_string::new(),
        S:write(TextNorm),
        SegmentedStr = S:getSegmented_utf16(),
        Parser = expressionGrm::new(errorCallback),
        if Expression = Parser:tryParse_exp(SegmentedStr) then
            outputStream:flush(),
            Err = outputStream:getString(),
            if Err <> "" then
                Result:set_string("error", Err)
            else
                try
                    SyntaxTree = jsonObject::new(),
                    Type = createSyntaxTree(Expression, SyntaxTree, VarMap, 0, LogicalExpr),
                    if IsDataSet = true and LogicalExpr = true then
                        serviceException::userError("Logical expressions can be used only in filters. Use if-then-else instead.")
                    end if,
                    Result:set_object("syntaxTree", SyntaxTree),
                    if LogicalExpr = true and Type = "b" then
                        Result:set_string("rettype", "logical")
                    else
                        Result:set_string("rettype", Type)
                    end if
                catch TraceId do
                    if exception::isDefiniteUserError(TraceId) and ErrorMessage = exceptionDump::tryGetUserMessage(TraceId) then
                        Result:set_string("error", ErrorMessage)
                    elseif D = exception::tryGetDescriptor(TraceId, jsonRpcApiMap::jsonCallException) and
                        Value = exception::tryGetExtraInfo(D, "jsonRpcErrorObject") and Value = object(Obj)
                    then
                        Error = uncheckedConvert(jsonRpcError, Obj),
                        if Error:code = jsonRpcError::serverError_first then
                            Result:set_string("error", Error:message)
                        end if
                    end if
                end try
            end if
        else
            outputStream:flush(),
            Result:set_string("error", outputStream:getString())
        end if.

%=====================================================================================================
% Replace [ with [' and ] with '] if not inside string
%=====================================================================================================
class predicates
    replaceEscapesInText : (string T) -> string T1.
clauses
    replaceEscapesInText(T) = TNew :-
        CharList = string::toCharList(T),
        I = varM_integer::new(),
        Out = varM{char*}::new([]),
        PrevChar = varM{char}::new(' '),
        foreach Char in CharList do
            if Char = '\"' and PrevChar:value <> '\"' then
                I:inc()
            elseif Char = '\'' and PrevChar:value <> '\'' then
                I:inc()
            end if,
            Out:value :=
                if Char = '[' and I:value mod 2 = 0 then
                    ['\'', '[' | Out:value]
                elseif Char = ']' and I:value mod 2 = 0 then
                    [']', '\'' | Out:value]
                else
                    [Char | Out:value]
                end if,
            PrevChar:value := Char
        end foreach,
        TNew = string::createFromCharList(list::reverse(Out:value)).

%=====================================================================================================
% Convert Compiler expression to JSON Abstract syntax tree
%=====================================================================================================
predicates
    createSyntaxTree : (expression Expression, jsonObject SyntaxTree, varMap VarMap, integer Level, boolean LogicalExpr [out]) -> string Type.
clauses
    createSyntaxTree(var(N), JSON, VarMap, _, false) = RetType :-
        N = syntax::name(_Cursor, _Id, S),
        JSON:set_string("var", S),
        if RetType = VarMap:tryGet(S) then
        else
            Error = string::format("Variable '%s' not found", S),
            exception::raise_definiteUser(Error)
        end if.

    createSyntaxTree(bool(N), JSON, _, _, false) = "b" :-
        JSON:set_boolean("bool", N).

    createSyntaxTree(number(N), JSON, _, _, false) = "r" :-
        JSON:set_real("number", N).

    createSyntaxTree(str(S), JSON, VarMap, _, false) = Type :-
        Type = parseElem(JSON, S, VarMap).

    createSyntaxTree(strList(StrList), JSON, _VarMap, _, false) = "s" :-
        JSON:set_string("strlist", string::concatWithDelimiter(StrList, " ")).

    createSyntaxTree(attr(N), JSON, _, _, false) = Type :-
        AttrRefListWithCursor = getAttrRef(N),
        list::unzip(AttrRefListWithCursor, AttrRefList, CursorList),
        AttrRefListNorm = normalizeForFuncInputParams(entityModel, AttrRefList),
        validateAttrRefList(entityModel, AttrRefListNorm, CursorList),
        Type = if AttrRefListNorm = [] then "s" else calcAttrRefType(AttrRefListNorm) end if,
        List = [ s(S) || S in AttrRefListNorm ],
        JSON:set_array("attr", List).

    createSyntaxTree(isIn(Expr, _, ValList), JSON, VarMap, Level, LogExpr) = "b" :-
        P = jsonObject::new(),
        Type = createSyntaxTree(Expr, P, VarMap, Level + 1, _),
        validateValListType(ValList, Type, VarMap, "'IN' values have different types or left part type of 'IN' is different"),
        LogExpr = if Level = 0 then true else false end if,
        VL = getValueList(ValList, "'IN' operator is invalid."),
        O = jsonObject::new(),
        O:set_array("valList", VL),
        O:set_object("exprValue", P),
        JSON:set_object("in", O).

    createSyntaxTree(isSubnodeOf(Attr, Parent, _, ValList), JSON, VarMap, Level, LogExpr) = "b" :-
        LogExpr = if Level = 0 then true else false end if,
        AttrRefListWithCursor = getAttrRef(Attr),
        list::unzip(AttrRefListWithCursor, AttrRefList, CursorList),
        validateAttrRefList(entityModel, AttrRefList, CursorList),
        List = [ s(S) || S in AttrRefList ],
        AttrRefListWithCursorParent = getAttrRef(Parent),
        list::unzip(AttrRefListWithCursorParent, AttrRefListParent, CursorList1),
        validateAttrRefList(entityModel, AttrRefListParent, CursorList1),
        if AttrRefListParent = [_] then
            exception::raise_definiteUser("Parent attribute is not specified correctly.")
        end if,
        List1 = [ s(S) || S in AttrRefListParent ],
        VL = getValueList(ValList, "'isSubnodeOf' operator is invalid."),
        Type = if AttrRefList = [] then "s" else calcAttrRefType(AttrRefList) end if,
        validateValListType(ValList, Type, VarMap, "All values beginning from the third parameter must have the same type as the first parameter"),
        O = jsonObject::new(),
        O:set_array("attr", List),
        ParentObj = jsonObject::new(),
        ParentObj:set_array("attr", List1),
        O:set_object("parent", ParentObj),
        O:set_array("valList", VL),
        JSON:set_object("issubnodeof", O).

    createSyntaxTree(func(N, ArgList), JSON, VarMap, Level, LogExpr) = Type :-
        N = pfc\syntax\syntax::name(Cursor, _, Name),
        O = jsonObject::new(),
        O:set_string("name", Name),
        O:set_array("params", []),
        JSON:set_object("func", O),
        LowerCaseName = string::toLowerCase(Name),
        LogExpr = if Level = 0 and LowerCaseName in ["isnull", "exists"] and list::length(ArgList) = 1 then true else false end if,
        TypeList = varM{string*}::new([]),
        Len = list::length(ArgList),
        foreach Arg in ArgList do
            P = jsonObject::new(),
            T = createSyntaxTree(Arg, P, VarMap, Level + 1, _),
            TypeList:value := [T | Typelist:value],
            O:set_array("params", list::append(O:get_array("params"), [o(P)]))
        end foreach,
        ServerType = dbmanagement::getServerType(odbcConn),
        Entity = if E = entityModel:tryGetEntity(Name) then some(E) else none end if,
        if ServerType = dbmanagement::oracle and Type = entityModel:getAQLTypeFromSQL(dbMetaInfo::tryGetFuncType(odbcConn, Name), ServerType) then
        else
            Type = exprRepository::getFuncTypeWithCursor(string::toLowerCase(Name), Len, list::reverse(TypeList:value), Cursor, Entity)
        end if.

    createSyntaxTree(binOp(A, Op, B), JSON, VarMap, Level, LogExpr) = Type :-
        OpStr = getOpStr(Op),
        O = jsonObject::new(),
        O:set_string("name", OpStr),
        O:set_array("params", []),
        JSON:set_object("func", O),
        LogExpr = if Level = 0 and Op in [less, lessEq, eq, greater, greaterEq, notEq, andop, orop, like] then true else false end if,
        P1 = jsonObject::new(),
        T1 = createSyntaxTree(A, P1, VarMap, Level + 1, _),
        P2 = jsonObject::new(),
        T2 = createSyntaxTree(B, P2, VarMap, Level + 1, _),
        O:set_array("params", [o(P1), o(P2)]),
        Type = validateType(T1, OpStr, T2).
        % REVISIT: Keep existing validation or validate through functions?
        %Type = exprRepository::getFuncType(OpStr, 2, [T1, T2]).

    createSyntaxTree(unaryOp(Op, B), JSON, VarMap, Level, LogExpr) = Type :-
        OpStr = getOpStr(Op),
        O = jsonObject::new(),
        O:set_string("name", OpStr),
        O:set_array("params", []),
        JSON:set_object("func", O),
        LogExpr = if Level = 0 and Op = notop then true else false end if,
        P = jsonObject::new(),
        T = createSyntaxTree(B, P, VarMap, Level, _),
        O:set_array("params", [o(P)]),
        Type = validateType(OpStr, T).

    createSyntaxTree(ifThenElseTerm(_Cursor, Condition, Then, Else), JSON, VarMap, _Level, false) = Type :-
        O = jsonObject::new(),
        JSON:set_object("if_then_else", O),
        P1 = jsonObject::new(),
        T1 = createSyntaxTree(Condition, P1, VarMap, 0, LogExprIf),
        if LogExprIf = false then
            exception::raise_definiteUser("Logical Expression must be in the 'IF'/'ELSEIF' part.")
        end if,
        P2 = jsonObject::new(),
        T2 = createSyntaxTree(Then, P2, VarMap, 0, LogExprThen),
        if LogExprThen = true then
            exception::raise_definiteUser("Logical Expression cannot be in the 'THEN' part. Use if-then-else instead.")
        end if,
        P3 = jsonObject::new(),
        T3 = createSyntaxTree(Else, P3, VarMap, 0, LogExprElse),
        if LogExprElse = true then
            exception::raise_definiteUser("Logical Expression cannot be in the 'ELSE' part. Use if-then-else instead.")
        end if,
        O:set_object("condition", P1),
        O:set_object("then", P2),
        if not(P3:isEmpty()) then
            O:set_object("else", P3)
        end if,
        if T1 <> "b" then
            exception::raise_definiteUser("Condition is not boolean in if-then-else")
        elseif T3 = "null" then
        elseif T2 = "anytype" or T3 = "anytype" then
        elseif T2 = "i" and T3 = "r" then
        elseif T2 = "r" and T3 = "i" then
        elseif T2 <> T3 then
            exception::raise_definiteUser("'Then' and 'Else' parts have different types")
        end if,
        Type = if T2 = "i" and T3 = "r" then "r" elseif T2 = "r" and T3 = "i" then "r" else T2 end if.

    createSyntaxTree(over(_Cursor, Aggregation, PartitionBy, OrderBy, RowsRange), JSON, VarMap, Level, false) = Type :-
        O = jsonObject::new(),
        JSON:set_object("over", O),
        if OrderBy = empty and RowsRange = strList(RRList) and RRList <> [] then
            exception::raise_definiteUser("ROWS/RANGE part must have an ORDER BY clause")
        end if,
        if Aggregation = func(N, ParamList) then
            N = pfc\syntax\syntax::name(_, _, Name),
            LowerName = string::toLowerCase(Name),
            validateAggrOver(LowerName, ParamList),
            O:set_string("aggrFunc", LowerName),
            if ParamList = [AttrRef] then
                if AttrRef = attr(_) then
                    OAggr = jsonObject::new(),
                    O:set_object("aggregation", OAggr),
                    Type = createSyntaxTree(AttrRef, OAggr, VarMap, Level, _)
                else
                    exception::raise_definiteUser("Aggregate function must have attribute reference as parameter")
                end if
            else
                Type = "r"
            end if
        else
            exception::raise_definiteUser("Aggregate part is invalid")
        end if,
        if PartitionBy <> empty then
            OPartitionBy = jsonObject::new(),
            O:set_object("partitionBy", OPartitionBy),
            _ = createSyntaxTree(PartitionBy, OPartitionBy, VarMap, Level, _)
        end if,
        if OrderBy <> empty then
            ObjOrderBy = jsonObject::new(),
            O:set_object("orderBy", ObjOrderBy),
            _ = createSyntaxTree(OrderBy, ObjOrderBy, VarMap, Level, _)
        end if,
        if RowsRange = strList(_) then
            ObjRowRange = jsonObject::new(),
            O:set_object("rowRange", ObjRowRange),
            _ = createSyntaxTree(RowsRange, ObjRowRange, VarMap, Level, _),
            succeed
        end if.

    createSyntaxTree(expList(ExpList), JSON, VarMap, Level, false) = "s" :-
        JSON:set_array("explist", []),
        foreach Exp in ExpList do
            P = jsonObject::new(),
            _T = createSyntaxTree(Exp, P, VarMap, Level + 1, _),
            JSON:set_array("explist", list::append(JSON:get_array("explist"), [o(P)]))
        end foreach.

    createSyntaxTree(asOf(_Cursor, AttrRefList, TimeStampExpr), JSON, VarMap, Level, false) = Type :-
        O = jsonObject::new(),
        JSON:set_object("asof", O),
        AttrRefListNorm = normalizeAttrRefList(AttrRefList),
        validateIfSystemVersionedTable(list::nth(0, AttrRefListNorm)),
        Type = calcAttrRefType(AttrRefListNorm),
        TimeStampObj = jsonObject::new(),
        Type1 = createSyntaxTree(TimeStampExpr, TimeStampObj, VarMap, Level, _),
        if not(Type1 in ["datetime", "date"]) then
            exception::raise_definiteUser("Time stamp is invalid")
        end if,
        List = [ s(S) || S in AttrRefListNorm ],
        O:set_array("attr", List),
        O:set_object("dt", TimeStampObj).

    createSyntaxTree(all(_Cursor, AttrRefList), JSON, _VarMap, _Level, false) = Type :-
        O = jsonObject::new(),
        JSON:set_object("all", O),
        AttrRefListNorm = normalizeAttrRefList(AttrRefList),
        validateIfSystemVersionedTable(list::nth(0, AttrRefListNorm)),
        Type = calcAttrRefType(AttrRefListNorm),
        List = [ s(S) || S in AttrRefListNorm ],
        O:set_array("attr", List).

    createSyntaxTree(containedIn(_Cursor, AttrRefList, From, To), JSON, VarMap, Level, false) = Type :-
        O = jsonObject::new(),
        JSON:set_object("containedin", O),
        AttrRefListNorm = normalizeAttrRefList(AttrRefList),
        validateIfSystemVersionedTable(list::nth(0, AttrRefListNorm)),
        Type = calcAttrRefType(AttrRefListNorm),
        TimeStampFromObj = jsonObject::new(),
        Type1 = createSyntaxTree(str(From), TimeStampFromObj, VarMap, Level, _),
        if not(Type1 in ["datetime", "date"]) then
            exception::raise_definiteUser("Time stamp 'From' is invalid")
        end if,
        TimeStampToObj = jsonObject::new(),
        Type2 = createSyntaxTree(str(To), TimeStampToObj, VarMap, Level, _),
        if not(Type2 in ["datetime", "date"]) then
            exception::raise_definiteUser("Time stamp 'To' is invalid")
        end if,
        List = [ s(S) || S in AttrRefListNorm ],
        O:set_array("attr", List),
        O:set_object("fromdt", TimeStampFromObj),
        O:set_object("todt", TimeStampToObj).

    createSyntaxTree(empty, _JSON, _, _, false) = "null".

%=====================================================================================================
% Helpers
%=====================================================================================================
class predicates
    getAttrRef : (pfc\syntax\syntax::name* Names) -> tuple{string, pfc\syntax\syntax::cursor}* AttrRefListWithCursor.
clauses
    getAttrRef(Names) =
        [ tuple(S1, Cursor) ||
            pfc\syntax\syntax::name(Cursor, _, S) in Names,
            S1 =
                if FC = string::tryFrontChar(S) and LC = string::tryLastChar(S) and FC = '\'' and FC = LC then
                    string::subString(S, 1, string::length(S) - 2)
                else
                    S
                end if
        ].

class predicates
    getValueList : (expression* ValList, string Error) -> jsonValue* VL.
clauses
    getValueList(ValList, Error) =
        [ X ||
            Val in ValList,
            if Val = str(S) then
                if string::tryFront(S, 2, First, _) and First = "'@" then
                    VarObj = jsonObject::new(),
                    VarObj:set_string("var", S),
                    X = o(VarObj)
                else
                    SNorm =
                        if '\'' = string::frontChar(S) and '\'' = string::lastChar(S) then
                            string::subString(S, 1, string::length(S) - 2)
                        else
                            S
                        end if,
                    X = s(SNorm)
                end if
            elseif Val = var(V) then
                V = syntax::name(_Cursor, _Id, S),
                VarObj = jsonObject::new(),
                VarObj:set_string("var", S),
                X = o(VarObj)
            elseif Val = number(Num) then
                X = r(Num)
            else
                exception::raise_definiteUser(Error)
            end if
        ].

class predicates
    normalizeAttrRefList : (pfc\syntax\syntax::name* AttrRefList) -> string* AttrRefListNorm.
clauses
    normalizeAttrRefList(AttrRefList) =
        [ S1 ||
            pfc\syntax\syntax::name(_Cursor1, _, S) in AttrRefList,
            S1 =
                if FC = string::tryFrontChar(S) and LC = string::tryLastChar(S) and FC = '\'' and FC = LC then
                    string::subString(S, 1, string::length(S) - 2)
                else
                    S
                end if
        ].

%=====================================================================================================
% Validate that all elements of ValList have type Type
%=====================================================================================================
predicates
    validateValListType : (expression* ValList, string Type, varMap VarMap, string ErrorMessage).
clauses
    validateValListType(ValList, Type, VarMap, ErrorMessage) :-
        foreach Val in ValList do
            SyntaxTree = jsonObject::new(),
            T = createSyntaxTree(Val, SyntaxTree, VarMap, 0, _),
            if Type in ["i", "r", "bigint"] and T in ["i", "r", "bigint"] then
            elseif Type <> T then
                exception::raise_definiteUser(ErrorMessage)
            elseif not(Type in ["i", "r", "s", "bigint", "date", "time", "datetime"]) then
                exception::raise_definiteUser("Operator may not contain boolean values and lists.")
            end if
        end foreach.

%=====================================================================================================
% parse 'string' element
%=====================================================================================================
class predicates
    parseElem : (jsonObject JSON, string Elem, varMap VarMap) -> string Type.
clauses
    parseElem(JSON, S, VarMap) = RetType :-
        string::tryFront(S, 2, First, _),
        First = "'@",
        !,
        JSON:set_string("var", S),
        RetType = if Type = VarMap:tryGet(string::subString(S, 1, string::length(S) - 2)) then Type else "anytype" end if.

    parseElem(JSON, S, _) = "time" :-
        T = string::subString(S, 1, string::length(S) - 2),
        wwPlatform\iso8601::tryGetFromISO8601Time(T, _, _, _),
        !,
        JSON:set_string("time", T).
    parseElem(JSON, S, _) = "date" :-
        D = string::subString(S, 1, string::length(S) - 2),
        wwPlatform\iso8601::tryGetFromISO8601Date(D, _, _, _),
        !,
        JSON:set_string("date", D).
    parseElem(JSON, S, _) = "datetime" :-
        DT = string::subString(S, 1, string::length(S) - 2),
        _ = wwPlatform\iso8601::tryGetFromISO8601DateTime(DT),
        !,
        JSON:set_string("datetime", DT).
    parseElem(JSON, S, _) = "s" :-
        string::frontChar(S, FirstChar, Remainder),
        FirstChar = '\'',
        string::lastChar(Remainder, String, LastChar),
        LastChar = '\'',
        !,
        JSON:set_string("str", String).
    parseElem(JSON, S, _) = "s" :-
        !,
        JSON:set_string("str", S).

%=====================================================================================================
% Validate aggregation part of OVER clause
%=====================================================================================================
class predicates
    validateAggrOver : (string LowerName, expression* ParamList).
clauses
    validateAggrOver(LowerName, ParamList) :-
        if LowerName = "row_number" then
            if ParamList <> [] then
                exception::raise_definiteUser("row_number() must have zero parameters")
            end if
        elseif not(LowerName in ["sum", "min", "max", "avg", "count"]) then
            exception::raise_definiteUser("Aggregate function must be used: sum/min/max/avg/count")
        elseif list::length(ParamList) <> 1 then
            exception::raise_definiteUser("Aggregate function must have one parameter")
        end if.

%=====================================================================================================
% Validate if system-versioned table
%=====================================================================================================
predicates
    validateIfSystemVersionedTable : (string EntityName).
clauses
    validateIfSystemVersionedTable(EntityName) :-
        if Entity = entityModel:tryGetEntity(EntityName) and Entity:isSystemVersioned = false then
            exception::raise_definiteUser("ASOF/ALL/CONTAINEDIN must be used only for system-versioned entities.")
        end if.

%=====================================================================================================
% Error callback for parser
%=====================================================================================================
predicates
    errorCallback : syntax::errorCallback.
clauses
    errorCallback(ShortCursor, _ErrorCode, Message, _Info) :-
        syntax::shortCursor(_SourceFile, StartCursor, _) = ShortCursor,
        unpackCursor(StartCursor, Line, Pos),
        outputStream:writef("(Line %d, Position %d): %s\n", Line, Pos, Message).

%=====================================================================================================
% Validate binop type
%=====================================================================================================
class predicates
    isArithmeticOp : (string Op) determ.
clauses
    isArithmeticOp(Op) :-
        Op in ["+", "-", "*", "/", "idiv", "&", "|", "~"].

class predicates
    isConditionalOp : (string Op) determ.
clauses
    isConditionalOp(Op) :-
        Op in [">", "<", "=", ">=", "<=", "<>", "!=", "><", "and", "or", "like"].

class predicates
    allowedArithmetic : (string Type) determ.
clauses
    allowedArithmetic(Type) :-
        Type in ["i", "r", "bigint"].

class predicates
    allowedCompare : (string Type) determ.
clauses
    allowedCompare(Type) :-
        Type in ["i", "r", "b", "s", "time", "date", "datetime", "bigint", "anytype"].

% Validate type for unary ops
class predicates
    validateType : (string Op, string Right) -> string Type.
clauses
    validateType(Op, X) = X :-
        Op in ["-", "+"],
        allowedArithmetic(X),
        !.
    validateType("not", "b") = "b" :-
        !.
    validateType(Op, R) = _ :-
        Error = string::format("Type error: %s %s", Op, R),
        exception::raise_definiteUser(Error).

% Validate type for binary ops
class predicates
    validateType : (string Left, string Op, string Right) -> string Type.
clauses
    validateType("i", "/", "i") = "r" :-
        !.
    validateType(X, Op, X) = X :-
        isArithmeticOp(Op),
        allowedArithmetic(X),
        !.
    validateType("r", Op, Right) = "r" :-
        isArithmeticOp(Op),
        allowedArithmetic(Right),
        !.
    validateType(Left, Op, "r") = "r" :-
        isArithmeticOp(Op),
        allowedArithmetic(Left),
        !.
    validateType(X, Op, X) = "b" :-
        isConditionalOp(Op),
        allowedCompare(X),
        !.
    validateType("r", Op, "i") = "b" :-
        isConditionalOp(Op),
        !.
    validateType("i", Op, "r") = "b" :-
        isConditionalOp(Op),
        !.
    validateType("r", Op, "bigint") = "b" :-
        isConditionalOp(Op),
        !.
    validateType("bigint", Op, "r") = "b" :-
        isConditionalOp(Op),
        !.
    validateType("i", Op, "bigint") = "b" :-
        isConditionalOp(Op),
        !.
    validateType("bigint", Op, "i") = "b" :-
        isConditionalOp(Op),
        !.
    validateType(X, Op, "anytype") = "b" :-
        isConditionalOp(Op),
        allowedCompare(X),
        !.
    validateType("anytype", Op, X) = "b" :-
        isConditionalOp(Op),
        allowedCompare(X),
        !.
    validateType(X, Op, "anytype") = X :-
        isArithmeticOp(Op),
        allowedCompare(X),
        !.
    validateType("anytype", Op, X) = X :-
        isArithmeticOp(Op),
        allowedCompare(X),
        !.
    validateType(L, Op, R) = _ :-
        Error = string::format("Type error: %s %s %s", L, Op, R),
        exception::raise_definiteUser(Error).

%=====================================================================================================
% Calculate AttrRef Type
%=====================================================================================================
predicates
    calcAttrRefType : (string* AttributeList) -> string Type.
clauses
    calcAttrRefType([Entity | Rest]) = Type :-
        !,
        Type = calcAttrRefType1(Entity, Rest).

    calcAttrRefType(_) = _ :-
        exception::raise_definiteUser("Internal error: calcAttrRefType").

predicates
    calcAttrRefType1 : (string Entity, string* AttrRef) -> string Type.
clauses
    calcAttrRefType1(Entity, [Attrib]) = Type :-
        !,
        if tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, Attrib) then
            Type = calcAttrRefType1(DestEntity, [])
        else
            tuple(Type1, _) = entityModel:getAttribType(odbcConn, Entity, Attrib),
            Type = toString(Type1)
        end if.

    calcAttrRefType1(Entity, [Attrib | Rest]) = Type :-
        tuple(DestEntity, _) = entityModel:tryGetReferEntity(Entity, Attrib),
        !,
        Type = calcAttrRefType1(DestEntity, Rest).

    calcAttrRefType1(Entity, _) = Type :-
        DefAttr = entityModel:tryGetDefaultAttribute(Entity),
        !,
        Type = calcAttrRefType1(Entity, [DefAttr]).

    calcAttrRefType1(_, _) = _ :-
        exception::raise_definiteUser("Internal error: calcAttrRefType1").

%=====================================================================================================
% Normalize attr ref for table-valued function input parameter.
%=====================================================================================================
class predicates
    normalizeForFuncInputParams : (wwPlatform\entityModel EntityModel, string* AttrRefList) -> string* AttrRefListNorm.
clauses
    normalizeForFuncInputParams(EntityModel, [EntityName, AttribName]) = [EntityName, AttribNameNorm] :-
        !,
        AttribNameNorm =
            if E = EntityModel:tryGetEntity(EntityName) and not(_ = E:tryGetAttribute(AttribName)) and E:isFunc = true and E:isScalarFunc = false then
                string::concat("@", AttribName)
            else
                AttribName
            end if.
    normalizeForFuncInputParams(_, AttrRefList) = AttrRefList.

%=====================================================================================================
% Validate attribute reference list
%=====================================================================================================
clauses
    validateAttrRefList(EntityModel, AttrRefList, PositionList) :-
        validateAttrRefListHelper(EntityModel, AttrRefList, AttrRefList, PositionList).

class predicates
    validateAttrRefListHelper : (wwPlatform\entityModel EntityModel, string* FullAttributeList, string* AttributeList,
        pfc\syntax\syntax::cursor* PositionList = []).
clauses
    validateAttrRefListHelper(_EntityModel, [], [], []) :-
        !.
    validateAttrRefListHelper(EntityModel, _, [Entity, Attrib], PositionList) :-
        if Entity1 = EntityModel:tryGetEntity(Entity) then
            if _Attribute = Entity1:tryGetAttribute(Attrib) then
            else
                Error = string::format("Unknown Attribute Name: %", Attrib),
                ErrorPos = if PositionList = [_, Cursor] then Cursor else syntax::cursor_dummy end if,
                raiseError(Error, ErrorPos)
            end if
        else
            Error = string::format("Unknown Entity: %", Entity),
            ErrorPos = if PositionList = [Cursor | _] then Cursor else syntax::cursor_dummy end if,
            raiseError(Error, ErrorPos)
        end if,
        if _ = EntityModel:tryGetReferEntity(Entity, Attrib) then
            fail
        end if,
        !.
    validateAttrRefListHelper(EntityModel, AttrRefList, [Entity, Attrib | Rest], PositionList) :-
        if tuple(DestEntity, _) = EntityModel:tryGetReferEntity(Entity, Attrib) then
            if PositionList = [] then
                PositionListNormalized = []
            else
                PositionList == [_, Cursor | T],
                PositionListNormalized = [Cursor | T]
            end if,
            validateAttrRefListHelper(EntityModel, AttrRefList, [DestEntity | Rest], PositionListNormalized)
        else
            Error = string::format("Unknown Entity: %", Attrib),
            ErrorPos = if PositionList = [_, Cursor | _] then Cursor else syntax::cursor_dummy end if,
            raiseError(Error, ErrorPos)
        end if,
        !.

    validateAttrRefListHelper(EntityModel, _, [AttrRef], [Position]) :-
        EntityModel:isFunction(AttrRef),
        !,
        Error = string::format("Continue with the '%s' function", AttrRef),
        raiseError(Error, Position).

    validateAttrRefListHelper(EntityModel, _, [AttrRef], [Position]) :-
        if not(_ = EntityModel:tryGetDefaultAttribute(AttrRef)) then
            Error = string::format("Entity '%s' does not have default attribute. Attribute reference must be fully specified in this case", AttrRef),
            raiseError(Error, Position)
        end if,
        !.

    validateAttrRefListHelper(_, _, _, _).

class predicates
    raiseError : (string Error, pfc\syntax\syntax::cursor ErrorPos) erroneous.
clauses
    raiseError(Error, syntax::cursor_dummy) :-
        serviceException::userError(Error).
    raiseError(Error, ErrorPos) :-
        exprRepository::getFunctionPosition(ErrorPos, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
        serviceException::userErrorf("% (%,% - %,%)", Error, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd).

%=====================================================================================================
% Get expression from the syntax tree
%=====================================================================================================
clauses
    getExpression(S, Expr) :-
        PP = ppStream::new(S),
        PP:maxLineLength := 80,
        PP:start(ppStream::byNeed, false),
        getExpression_pp(PP, Expr),
        PP:stop(),
        PP:flush().

class predicates
    getExpression_pp : (ppStream S, jsonObject Expr, string Func = "").
clauses
    getExpression_pp(PP, Expr, F) :-
        if BinOp = Expr:tryGet_object("binop") then
            Left = BinOp:get_object("left"),
            getExpression_pp(PP, Left, F),
            OpStr = BinOp:get_string("op"),
            PP:write(OpStr),
            Right = BinOp:get_object("right"),
            getExpression_pp(PP, Right, F)
        elseif Number = Expr:tryGet_real("number") then
            PP:write(toString(Number))
        elseif Number = Expr:tryGet_integer("number") then
            PP:write(toString(Number))
        elseif Str = Expr:tryGet_string("str") then
            PP:writef("'%'", Str)
        elseif StrFromList = Expr:tryGet_string("strlist") then
            PP:writef(StrFromList)
        elseif Var = Expr:tryGet_string("var") then
            PP:write(Var)
        elseif Time = Expr:tryGet_string("time") then
            PP:writef("'%'", Time)
        elseif Date = Expr:tryGet_string("date") then
            PP:writef("'%'", Date)
        elseif DateTime = Expr:tryGet_string("datetime") then
            PP:writef("'%'", DateTime)
        elseif Bool = Expr:tryGet_boolean("bool") then
            PP:write(
                if Bool = true then
                    "true"
                else
                    "false"
                end if)
        elseif AttrRefList = Expr:tryGet_array("attr") then
            AttrList =
                [ Y ||
                    json::s(X) in AttrRefList,
                    Y =
                        if _ = string::search(X, " ") or _ = string::search(X, "/") or FrontChar = string::frontChar(X) and FrontChar = '#' then
                            string::concat("[", X, "]")
                        else
                            X
                        end if
                ],
            PP:write(string::concatWithDelimiter(AttrList, "."))
        elseif IN = Expr:tryGet_object("in") then
            OExprValue = IN:get_object("exprValue"),
            ValList = IN:get_array("valList"),
            getExpression_pp(PP, OExprValue),
            ValueList =
                [ Value ||
                    Val in ValList,
                    if Val = json::s(S) then
                        Value = string::concat("'", S, "'")
                    elseif Val = json::r(R) then
                        Value = toString(R)
                    elseif Val = o(O) then
                        Value = O:get_string("var")
                    else
                        fail
                    end if
                ],
            Expression = string::concat(" IN (", string::concatWithDelimiter(ValueList, ","), ")"),
            PP:write(Expression)
        elseif IsSubnodeOf = Expr:tryGet_object("issubnodeof") then
            PP:write("isSubnodeOf("),
            % write "attr"
            getExpression_pp(PP, IsSubnodeOf),
            PP:write(", "),
            ParentObj = IsSubnodeOf:get_object("parent"),
            % write parent
            getExpression_pp(PP, ParentObj),
            PP:write(", "),
            ValList = IsSubnodeOf:get_array("valList"),
            ValueList =
                [ Value ||
                    Val in ValList,
                    if Val = json::s(S) then
                        Value = string::concat("'", S, "'")
                    elseif Val = json::r(R) then
                        Value = toString(R)
                    elseif Val = o(O) then
                        Value = O:get_string("var")
                    else
                        fail
                    end if
                ],
            Expression = string::concatWithDelimiter(ValueList, ", "),
            PP:write(Expression),
            PP:write(")")
        elseif IfThenElse = Expr:tryGet_Object("if_then_else") then
            if F in ["", "+", "-", "*", "/", "~", "|", "&", "<", "<=", "=", ">", ">=", "<>", "!=", "idiv", "like"] then
                PP:write("if ")
            end if,
            Cond = IfThenElse:get_object("condition"),
            getExpression_pp(PP, Cond),
            PP:write(" then"),
            Then = IfThenElse:get_object("then"),
            startIndent(PP, ppStream::all),
            getExpression_pp(PP, Then),
            endIndent(PP),
            if Else = IfThenElse:tryGet_object("else") then
                if _ = Else:tryGet_Object("if_then_else") then
                    PP:write("elseif "),
                    getExpression_pp(PP, Else, "...")
                else
                    PP:write("else "),
                    startIndent(PP, ppStream::all),
                    getExpression_pp(PP, Else),
                    endIndent(PP)
                end if
            end if,
            if F in ["", "+", "-", "*", "/", "~", "|", "&", "<", "<=", "=", ">", ">=", "<>", "!=", "idiv", "like"] then
                PP:nl(),
                PP:write("end")
            end if
        elseif Func = Expr:tryGet_Object("func") and Name = Func:get_string("name") then
            if Name in ["+", "-", "*", "/", "~", "|", "&", "<", "<=", "=", ">", ">=", "<>", "!=", "idiv", "like"] then
                if [o(P1), o(P2)] = Func:tryGet_array("params") then
                    Brackets =
                        if F = "" then
                            false
                        elseif opPriority(Name) < opPriority(F) then
                            true
                        elseif opPriority(Name) = opPriority(F) and Name <> F then
                            true
                        else
                            false
                        end if,
                    if Brackets = true then
                        PP:write("(")
                    end if,
                    getExpression_pp(PP, P1, Name),
                    if Name in ["idiv", "like"] then
                        PP:write(" ", Name, " ")
                    else
                        PP:write(Name)
                    end if,
                    getExpression_pp(PP, P2, Name),
                    if Brackets = true then
                        PP:write(")")
                    end if
                elseif [o(P)] = Func:tryGet_array("params") then
                    PP:write(Name),
                    getExpression_pp(PP, P)
                end if
            elseif Name in ["and", "or"] then
                if [o(P1), o(P2)] = Func:tryGet_array("params") then
                    Brackets1 = if opPriority(Name) < opPriority(F) then true else false end if,
                    if Brackets1 = true then
                        PP:write("(")
                    end if,
                    getExpression_pp(PP, P1, Name),
                    PP:nl,
                    PP:write(" ", Name, " "),
                    PP:nl,
                    getExpression_pp(PP, P2, Name),
                    if Brackets1 = true then
                        PP:write(")")
                    end if
                end if
            elseif Name = "ifthenelseendif" then
                %OBSOLETE
                PP:write("if "),
                Params = Func:get_array("params"),
                Len = list::length(Params),
                if Len mod 2 = 0 then
                    [json::o(THEN), json::o(IF) | ElseIfParts] == list::reverse(Params),
                    ELSE = jsonObject::new()
                else
                    [json::o(ELSE), json::o(THEN), json::o(IF) | ElseIfParts] == list::reverse(Params)
                end if,
                getExpression_pp(PP, IF),
                PP:write(" then"),
                startIndent(PP),
                getExpression_pp(PP, THEN),
                endIndent(PP),
                getElseIfParts(PP, list::reverse(ElseIfParts)),
                if Len mod 2 = 1 then
                    PP:write("else"),
                    startIndent(PP),
                    getExpression_pp(PP, ELSE),
                    PP:stop()
                end if,
                PP:nl(),
                PP:write("end")
            elseif Name = "ifthenendif" then
                % OBSOLETE
                PP:write("if "),
                [json::o(P1), json::o(P2)] == Func:get_array("params"),
                getExpression_pp(PP, P1),
                PP:write(" then"),
                startIndent(PP),
                getExpression_pp(PP, P2),
                endIndent(PP),
                PP:write("end")
            else
                Params = Func:get_array("params"),
                Len = list::length(Params),
                PP:write(Name),
                PP:write("("),
                Idx = varM_integer::new(1),
                foreach json::o(Param) in Params do
                    getExpression_pp(PP, Param),
                    if Idx:value < Len then
                        PP:write(", ")
                    end if,
                    Idx:inc()
                end foreach,
                PP:write(")")
            end if
        elseif Over = Expr:tryGet_object("over") then
            AggrFuncName = Over:get_string("aggrFunc"),
            PP:write(AggrFuncName),
            PP:write("("),
            if AttrRefObj = Over:tryGet_object("aggregation") then
                getExpression_pp(PP, AttrRefObj)
            end if,
            PP:write(")"),
            PP:write("\n over("),
            if PartitionByObj = Over:tryGet_object("partitionBy") and PartitionByExpList = PartitionByObj:tryGet_array("explist") then
                startIndent(PP),
                PP:write("partition by "),
                Len = list::length(PartitionByExpList),
                Idx = varM_integer::new(1),
                foreach o(Exp) in PartitionByExpList do
                    getExpression_pp(PP, Exp),
                    if Idx:value < Len then
                        PP:write(", ")
                    end if,
                    Idx:inc()
                end foreach,
                endIndent(PP)
            end if,
            if OrderByObj = Over:tryGet_object("orderBy") and OrderByExpList = OrderByObj:tryGet_array("explist") then
                startIndent(PP),
                PP:write("order by "),
                Len1 = list::length(OrderByExpList),
                Pos = Len1 div 2,
                list::split(Pos, OrderByExpList, LList, RList),
                OrderByExpListNorm = list::zip(LList, RList),
                Idx1 = varM_integer::new(1),
                foreach tuple(o(Exp), o(AscDesc)) in OrderByExpListNorm do
                    getExpression_pp(PP, Exp),
                    if Order = AscDesc:tryGet_string("str") then
                        PP:writef(" %s", Order)
                    end if,
                    if Idx1:value < Pos then
                        PP:write(", ")
                    end if,
                    Idx1:inc()
                end foreach,
                endIndent(PP)
            end if,
            if RowsRangeObj = Over:tryGet_object("rowRange") then
                startIndent(PP),
                getExpression_pp(PP, RowsRangeObj),
                endIndent(PP)
            end if,
            PP:write("\n)")
        elseif AsOfObj = Expr:tryGet_object("asof") then
            if AttrRefList = AsOfObj:tryGet_array("attr") and DTObj = AsOfObj:tryGet_object("dt") then
                AttrList =
                    [ Y ||
                        json::s(X) in AttrRefList,
                        Y =
                            if _ = string::search(X, " ") or _ = string::search(X, "/") or FrontChar = string::frontChar(X) and FrontChar = '#' then
                                string::concat("[", X, "]")
                            else
                                X
                            end if
                    ],
                PP:write(string::concatWithDelimiter(AttrList, ".")),
                PP:write(" ASOF "),
                getExpression_pp(PP, DTObj)
            end if
        elseif AllObj = Expr:tryGet_object("all") then
            if AttrRefList = AllObj:tryGet_array("attr") then
                AttrList =
                    [ Y ||
                        json::s(X) in AttrRefList,
                        Y =
                            if _ = string::search(X, " ") or _ = string::search(X, "/") or FrontChar = string::frontChar(X) and FrontChar = '#' then
                                string::concat("[", X, "]")
                            else
                                X
                            end if
                    ],
                PP:write(string::concatWithDelimiter(AttrList, ".")),
                PP:write(" ALL ")
            end if
        elseif AsOfObj = Expr:tryGet_object("containedin") then
            if AttrRefList = AsOfObj:tryGet_array("attr") and FromObj = AsOfObj:tryGet_object("fromdt") and ToObj = AsOfObj:tryGet_object("todt") then
                AttrList =
                    [ Y ||
                        json::s(X) in AttrRefList,
                        Y =
                            if _ = string::search(X, " ") or _ = string::search(X, "/") or FrontChar = string::frontChar(X) and FrontChar = '#' then
                                string::concat("[", X, "]")
                            else
                                X
                            end if
                    ],
                PP:write(string::concatWithDelimiter(AttrList, ".")),
                PP:write(" CONTAINEDIN "),
                getExpression_pp(PP, FromObj),
                PP:write(","),
                getExpression_pp(PP, ToObj)
            end if
        end if.

class predicates
    startIndent : (ppStream S, ppStream::kind Kind = ppStream::byNeed).
    endIndent : (ppStream S).

clauses
    startIndent(PP, Kind) :-
        PP:start(Kind, true),
        PP:nl.
    endIndent(PP) :-
        PP:stop(),
        PP:nl().

class predicates
    opPriority : (string Op) -> integer Priority.
clauses
    opPriority(Op) = 1 :-
        Op in ["+", "-", "or"],
        !.
    opPriority(Op) = 2 :-
        Op in ["*", "/", "and", "idiv", "~", "|", "&"],
        !.
    opPriority(Op) = 3 :-
        Op in ["<", "<=", "=", ">", ">=", "<>", "!="],
        !.
    opPriority(_) = 0.

class predicates
    % OBSOLETE
    getElseIfParts : (ppStream PP, jsonValue* ElseIfParts).
clauses
    getElseIfParts(_PP, []) :-
        !.
    getElseIfParts(PP, ElseIfParts) :-
        [json::o(ELSEIF), json::o(THEN) | Rest] == ElseIfParts,
        PP:write("elseif "),
        getExpression_pp(PP, ELSEIF),
        PP:write(" then"),
        PP:start(ppStream::byNeed, true),
        PP:nl(),
        getExpression_pp(PP, THEN),
        PP:stop(),
        PP:nl(),
        getElseIfParts(PP, Rest).

class predicates
    getOpStr : (operator Op) -> string OpStr.
clauses
    getOpStr(Op) = OpStr :-
        opStr(Op, OpStr).

class predicates
    opStr : (operator Op, string OpStr [out]).
clauses
    opStr(less, "<").
    opStr(lessEq, "<=").
    opStr(eq, "=").
    opStr(greater, ">").
    opStr(greaterEq, ">=").
    opStr(notEq, "<>").
    opStr(plus, "+").
    opStr(minus, "-").
    opStr(multiply, "*").
    opStr(divide, "/").
    opStr(bitwise_exclisive_or, "~").
    opStr(bitwise_or, "|").
    opStr(bitwise_and, "&").
    opStr(orop, "or").
    opStr(andop, "and").
    opStr(notop, "not").
    opStr(in, "in").
    opStr(idiv, "idiv").
    opStr(like, "like").
    opStr(issubnodeof, "isSubnodeOf").

clauses
    mkUnaryOp("-", A) = unaryOp(minus, A) :-
        !.
    mkUnaryOp("+", A) = unaryOp(plus, A) :-
        !.
    mkUnaryOp(Op, A) = unaryOp(notop, A) :-
        string::toLowerCase(Op) = "not",
        !.
    mkUnaryOp("NOT", A) = unaryOp(notop, A) :-
        !.
    mkUnaryOp(Str, _) = _ :-
        exception::raise_errorf("Unknown operator: %", Str).

clauses
    mkBinOp(Op, A, B) = binOp(A, mkOp(string::toLowerCase(Op)), B).

clauses
    mkIsIn(_, A, B) = isIn(A, exprcompiler::in, B) :-
        !.

clauses
    mkIsSubnodeOf(_, ValueList, Attr, Parent) = isSubnodeOf(Attr, Parent, exprcompiler::issubnodeof, ValueList) :-
        !.

class predicates
    mkOp : (string OpString) -> operator Op.
clauses
    mkOp("<") = exprCompiler::less :-
        !.
    mkOp("<=") = lessEq :-
        !.
    mkOp("=") = eq :-
        !.
    mkOp(">") = exprCompiler::greater :-
        !.
    mkOp(">=") = greaterEq :-
        !.
    mkOp("<>") = notEq :-
        !.
    mkOp("!=") = notEq :-
        !.
    mkOp("like") = like :-
        !.
    mkOp("+") = plus :-
        !.
    mkOp("-") = minus :-
        !.
    mkOp("*") = multiply :-
        !.
    mkOp("/") = divide :-
        !.
    mkOp("idiv") = idiv :-
        !.
    mkOp("~") = bitwise_exclisive_or :-
        !.
    mkOp("|") = bitwise_or :-
        !.
    mkOp("&") = bitwise_and :-
        !.
    mkOp("and") = andop :-
        !.
    mkOp("or") = orop :-
        !.
    mkOp(Str) = _ :-
        exception::raise_errorf("Unknown operator: %s", Str).

end implement exprCompiler
