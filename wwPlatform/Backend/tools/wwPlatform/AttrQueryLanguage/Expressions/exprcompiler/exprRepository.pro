% Copyright PDC

namespace wwPlatform

implement exprRepository
    open core, pfc\syntax\syntax

%=====================================================================================================
% Return type from functioncall with parameters
% Simple ussage inside Expression editing
%=====================================================================================================
domains
    attrType = b; s; i; r; date; time; datetime; number; anytype; bigint; none.

clauses
    getFuncType(Name, NumOfParams, TypeList, Entity) = getFuncTypeWithCursor(Name, NumOfParams, TypeList, cursor_dummy, Entity).

clauses
    getFuncTypeWithCursor("cumulativetotalex", 3, [_, _, _], _, _) = "r" :-
        !.
    getFuncTypeWithCursor("ismember", 2, [_, _], _, _) = "b" :-
        !.
    getFuncTypeWithCursor("inforvariables", 2, [_, _], _, _) = "b" :-
        !.
    getFuncTypeWithCursor("iif", 3, ["anytype", X, X], _, _) = X :-
        !.
    getFuncTypeWithCursor("ifthenelseendif", Len, TypeList, _, _) = getIfThenElseType(Len, TypeList, "") :-
        !.
    getFuncTypeWithCursor("ifthenendif", 2, ["b", X], _, _) = X :-
        !.
    getFuncTypeWithCursor("count", _, _, _, _) = "i" :-
        !.
    getFuncTypeWithCursor("distinct", _, [Type], _, _) = Type :-
        !.
    getFuncTypeWithCursor("tostr", 1, _, _, _) = "s" :-
        !.
    getFuncTypeWithCursor("substring", _, _, _, _) = "s" :-
        !.
    getFuncTypeWithCursor("like", 2, ["s", "s"], _, _) = "b" :-
        !.
    getFuncTypeWithCursor(Name, _, _, _, _) = "b" :-
        Name in ["<", "<=", "=", ">", ">=", "<>", "!="],
        !.
    getFuncTypeWithCursor("callfunction", _, [_, RetType | _], _, _) = RetType :-
        !.
    getFuncTypeWithCursor(Name, Len, TypeList, _, _) = RetType :-
        TList =
            [ T ||
                Type in TypeList,
                T = getTypeFromString(Type)
            ],
        functionDefinition(string::toLowerCase(Name), Len, TList, T),
        !,
        RetType = toString(T).

    getFuncTypeWithCursor(Name, Len, TypeList, Cursor, some(Entity)) = toString(RetType) :-
        not(functionDefinition(string::toLowerCase(Name), _, _, _)),
        Entity:isScalarFunc = true,
        !,
        Attributes = Entity:attributes,
        % Verify only while editing
        if Cursor <> cursor_dummy then
            % Verify number of parameters
            if list::length(Attributes:asList) <> Len + 1 then
                getFunctionPosition(Cursor, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
                Error =
                    string::format("Function '%s' (%,% - %,%) has invalid number of parameters.", Name, LineNumberStart, LinePositionStart,
                        LineNumberEnd, LinePositionEnd),
                exception::raise_definiteUser(Error)
            end if,
            % Verify parameter types
            _ =
                [ 1 ||
                    tuple(_, Attr) in Attributes,
                    if Attr:isInput = true then
                        AttrType = toString(Attr:type),
                        Type = list::nth(Attr:order - 1, TypeList),
                        if AttrType in ["i", "r"] and Type in ["i", "r"] then
                        elseif AttrType <> Type then
                            getFunctionPosition(Cursor, LineNumberStart1, LinePositionStart1, LineNumberEnd1, LinePositionEnd1),
                            Error1 =
                                string::format("Function '%s' (%,% - %,%) has invalid parameter type (parameter %d)", Name, LineNumberStart1,
                                    LinePositionStart1, LineNumberEnd1, LinePositionEnd1, Attr:order),
                            exception::raise_definiteUser(Error1)
                        end if
                    end if
                ]
        end if,
        AttrList =
            [ Attr ||
                tuple(_, Attr) in Attributes,
                Attr:isInput = false
            ],
        AttrList == [OutputAttr],
        RetType = OutputAttr:type.

    getFuncTypeWithCursor(Name, _, _, Cursor, _) = _ :-
        not(functionDefinition(string::toLowerCase(Name), _, _, _)),
        getFunctionPosition(Cursor, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
        Error = string::format("Function '%s' (%,% - %,%) does not exist", Name, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
        exception::raise_definiteUser(Error).

    getFuncTypeWithCursor(Name, Len, _, Cursor, _) = _ :-
        not(functionDefinition(string::toLowerCase(Name), Len, _, _)),
        getFunctionPosition(Cursor, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
        Error =
            string::format("Function '%s' (%,% - %,%) has invalid number of parameters.", Name, LineNumberStart, LinePositionStart, LineNumberEnd,
                LinePositionEnd),
        exception::raise_definiteUser(Error).

    getFuncTypeWithCursor(Name, _Len, _TypeList, Cursor, _) = _ :-
        getFunctionPosition(Cursor, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd),
        Error =
            string::format("Function '%s' (%,% - %,%) has invalid parameter types.", Name, LineNumberStart, LinePositionStart, LineNumberEnd,
                LinePositionEnd),
        exception::raise_definiteUser(Error).

constants
    errMsg = "All 'then' types in the 'if-then-else' construction must be the same".

class predicates
    getIfThenElseType : (integer Len, string* Types, string Type) -> string Type.
clauses
    getIfThenElseType(2, ["b", T1], T2) = if T = isCompatibleTypes(T1, T2) then T else exception::raise_definiteUser(errMsg) end if :-
        !.
    getIfThenElseType(3, ["b", T1, T2], T3) =
            if T = isCompatibleTypes(T3, isCompatibleTypes(T1, T2)) then T else exception::raise_definiteUser(errMsg) end if :-
        !.

    getIfThenElseType(Len, TypeList, Type) = T :-
        [ELSEIF, THEN | Rest] == TypeList,
        if ELSEIF <> "b" then
            exception::raise_definiteUser("All 'if-elseif' expression types must be boolean")
        end if,
        T = if Type = "" then THEN elseif TT = isCompatibleTypes(THEN, Type) then TT else exception::raise_definiteUser(errMsg) end if,
        _ = getIfThenElseType(Len - 2, Rest, T).

class predicates
    isCompatibleTypes : (string Type1, string Type2) -> string ResultType determ.
clauses
    isCompatibleTypes(T, T) = T :-
        !.
    isCompatibleTypes("r", "i") = "r" :-
        !.
    isCompatibleTypes("i", "r") = "r" :-
        !.
    isCompatibleTypes("r", "bigint") = "r" :-
        !.
    isCompatibleTypes("bigint", "r") = "r" :-
        !.
    isCompatibleTypes("", T) = T :-
        !.
    isCompatibleTypes(T, "") = T.

clauses
    getFunctionPosition(Cursor, LineNumberStart, LinePositionStart, LineNumberEnd, LinePositionEnd) :-
        Cursor = cursor(shortCursor(_, PackedStart, PackedEnd), _, _),
        unpackCursor(PackedStart, LineNumberStart, LinePositionStart),
        unpackCursor(PackedEnd, LineNumberEnd, LinePositionEnd).

class predicates
    getTypeFromString : (string Type) -> attrType Type.
clauses
    getTypeFromString(X) = R :-
        if R = tryToTerm(X) then
        else
            exception::raise_definiteUser(string::format("Unsupported type: %", X))
        end if.

%=====================================================================================================
% For at given function with number of arguments; return the SQL template
%=====================================================================================================
domains
    sqlSrvType = ms_sql; oracle; postgreSql; both.

clauses
    tryGetTemplate(FuncName, NumOfParams, SQLServerType) = Template :-
        LowerCaseFuncName = string::toLowerCase(FuncName),
        if sqlTemplate(LowerCaseFuncName, NumOfParams, Template, both)
            or sqlTemplate(LowerCaseFuncName, NumOfParams, Template, getLocalServerType(SQLServerType))
        then
        else
            fail
        end if.

class predicates
    getLocalServerType : (dbManagement::sqlServerType) -> sqlSrvType.
clauses
    getLocalServerType(dbManagement::ms_sql) = ms_sql.
    getLocalServerType(dbManagement::oracle) = oracle.
    getLocalServerType(dbManagement::postgreSql) = postgreSql.

%=====================================================================================================
% Generate SQL from template and parameter list
%=====================================================================================================
clauses
    genSQLFromTemplate(FName, Template, ArgList, SQLServerType) =
        genSQLFromTemplateLowerCase(string::toLowerCase(FName), Template, ArgList, list::length(ArgList), SQLServerType).

class predicates
    genSQLFromTemplateLowerCase : (string FName, string Template, string* ArgList, integer NumOfArgs, dbmanagement::sqlServerType SQLServerType)
        -> string SQL.
clauses
    genSQLFromTemplateLowerCase("padright", Template, ArgList, Len, SQLServerType) = Result :-
        Len = 2,
        !,
        SList = string::split_delimiter(Template, "%"),
        N = if SQLServerType = dbManagement::oracle then 1 else 2 end if,
        if Len <> list::length(SList) - N then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase("remove", Template, ArgList, Len, dbManagement::oracle) = Result :-
        Len = 2,
        !,
        SList = string::split_delimiter(Template, "%"),
        Len1 = list::length(SList),
        if Len <> Len1 - 5 then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase("remove", Template, ArgList, Len, dbManagement::oracle) = Result :-
        Len = 3,
        !,
        SList = string::split_delimiter(Template, "%"),
        Len1 = list::length(SList),
        if Len <> Len1 - 6 then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase("endswith", Template, ArgList, Len, dbManagement::oracle) = Result :-
        Len = 2,
        !,
        SList = string::split_delimiter(Template, "%"),
        if Len <> list::length(SList) - 5 then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase(FName, Template, ArgList, Len, _) = Result :-
        FName in ["remove", "substring", "min", "max", "endswith"],
        Len = 2,
        !,
        SList = string::split_delimiter(Template, "%"),
        if Len <> list::length(SList) - 3 then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase("insert", Template, ArgList, Len, SQLServerType) = Result :-
        Len = 3,
        !,
        SList = string::split_delimiter(Template, "%"),
        N = if SQLServerType = dbManagement::oracle then 5 else 6 end if,
        if Len <> list::length(SList) - N then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase("constructdatetime", Template, ArgList, Len, SQLServerType) = Result :-
        Len = 2,
        !,
        SList = string::split_delimiter(Template, "%"),
        N = if SQLServerType = dbManagement::oracle then 5 else 6 end if,
        if Len <> list::length(SList) - N then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase(FName, Template, ArgList, _Len, _) = Result :-
        SList = string::split_delimiter(Template, "%"),
        FName in ["padleft", "padright"],
        !,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase(FName, Template, ArgList, _Len, _) = Result :-
        SList = string::split_delimiter(Template, "%"),
        FName in ["do_date", "dt_minut_offset", "dt_minut_offset_end", "mo_date"],
        !,
        Result = genSQLFromTemplateInner(SList, ArgList).

    genSQLFromTemplateLowerCase(_FName, Template, ArgList, Len, _) = Result :-
        SList = string::split_delimiter(Template, "%"),
        if Len >< list::length(SList) - 1 then
            serviceException::internalError()
        end if,
        Result = genSQLFromTemplateInner(SList, ArgList).

class predicates
    genSQLFromTemplateInner : (string* TemplateAsList, string* ArgList) -> string SQL.
clauses
    genSQLFromTemplateInner(TemplateAsList, ArgList) = SQL :-
        TemplateAsList == [Name | Tail],
        L =
            [ string::concat(Argument, RestTemplatePart) ||
                TemplatePart in Tail,
                string::frontToken(TemplatePart, ParamNoStr, RestTemplatePart),
                ParamNo = toTerm(ParamNoStr),
                Argument = list::nth(ParamNo - 1, ArgList)
            ],
        SQL = string::concatList([Name | L]).

%=====================================================================================================
% Function declarations; could be stored in external file
%=====================================================================================================
class facts
    functionDefinition : (string Name, integer NumberOfParams, attrtype* ParamTypes, attrtype ReturnType).
    sqlTemplate : (string Name, integer NumberOfParams, string Template, sqlSrvType SQLServerType).

clauses
    isFunctionDefined(FuncName) :-
        functionDefinition(FuncName, _, _, _),
        !.

    isFunctionDefined(FuncName, NumberOfParams) :-
        functionDefinition(FuncName, NumberOfParams, _, _),
        !.

%=====================================================================================================
% Function declarations
%=====================================================================================================
clauses
    % +/-/etc/
    functionDefinition("+", 1, [i], i).
    functionDefinition("+", 1, [r], r).
    functionDefinition("+", 1, [bigint], bigint).
    functionDefinition("-", 1, [i], i).
    functionDefinition("-", 1, [r], r).
    functionDefinition("-", 1, [bigint], bigint).
    functionDefinition("-", 2, [i, i], i).
    functionDefinition("-", 2, [i, r], r).
    functionDefinition("-", 2, [r, i], r).
    functionDefinition("-", 2, [r, r], r).
    functionDefinition("-", 2, [bigint, r], r).
    functionDefinition("-", 2, [r, bigint], r).
    functionDefinition("-", 2, [bigint, i], bigint).
    functionDefinition("-", 2, [i, bigint], bigint).
    functionDefinition("-", 2, [bigint, bigint], bigint).
    functionDefinition("+", 2, [i, i], i).
    functionDefinition("+", 2, [i, r], r).
    functionDefinition("+", 2, [r, i], r).
    functionDefinition("+", 2, [r, r], r).
    functionDefinition("+", 2, [bigint, r], r).
    functionDefinition("+", 2, [r, bigint], r).
    functionDefinition("+", 2, [bigint, i], bigint).
    functionDefinition("+", 2, [i, bigint], bigint).
    functionDefinition("+", 2, [bigint, bigint], bigint).
    functionDefinition("*", 2, [i, i], i).
    functionDefinition("*", 2, [i, r], r).
    functionDefinition("*", 2, [r, i], r).
    functionDefinition("*", 2, [r, r], r).
    functionDefinition("*", 2, [bigint, r], r).
    functionDefinition("*", 2, [r, bigint], r).
    functionDefinition("*", 2, [bigint, i], bigint).
    functionDefinition("*", 2, [i, bigint], bigint).
    functionDefinition("*", 2, [bigint, bigint], r).
    functionDefinition("/", 2, [i, i], r).
    functionDefinition("/", 2, [i, r], r).
    functionDefinition("/", 2, [r, i], r).
    functionDefinition("/", 2, [r, r], r).
    functionDefinition("/", 2, [bigint, i], r).
    functionDefinition("/", 2, [bigint, r], r).
    functionDefinition("/", 2, [i, bigint], r).
    functionDefinition("/", 2, [r, bigint], r).
    functionDefinition("/", 2, [bigint, bigint], r).
    functionDefinition("~", 2, [i, i], i).
    functionDefinition("~", 2, [i, r], r).
    functionDefinition("~", 2, [r, i], r).
    functionDefinition("~", 2, [r, r], r).
    functionDefinition("~", 2, [bigint, bigint], bigint).
    functionDefinition("|", 2, [i, i], i).
    functionDefinition("|", 2, [i, r], r).
    functionDefinition("|", 2, [r, i], r).
    functionDefinition("|", 2, [r, r], r).
    functionDefinition("|", 2, [bigint, bigint], bigint).
    functionDefinition("&", 2, [i, i], i).
    functionDefinition("&", 2, [i, r], r).
    functionDefinition("&", 2, [r, i], r).
    functionDefinition("&", 2, [r, r], r).
    functionDefinition("&", 2, [bigint, bigint], bigint).
    functionDefinition("or", 2, [b, b], b).
    functionDefinition("and", 2, [b, b], b).
    functionDefinition("not", 1, [b], b).
        % statistical function
    functionDefinition("var", 1, [i], r).
    functionDefinition("var", 1, [r], r).
    functionDefinition("vardistinct", 1, [i], r).
    functionDefinition("vardistinct", 1, [r], r).
    functionDefinition("varp", 1, [i], r).
    functionDefinition("varp", 1, [r], r).
    functionDefinition("varpdistinct", 1, [i], r).
    functionDefinition("varpdistinct", 1, [r], r).
    functionDefinition("stdev", 1, [i], r).
    functionDefinition("stdev", 1, [r], r).
    functionDefinition("stdevdistinct", 1, [i], r).
    functionDefinition("stdevdistinct", 1, [r], r).
    functionDefinition("stdevp", 1, [i], r).
    functionDefinition("stdevp", 1, [r], r).
    functionDefinition("stdevpdistinct", 1, [i], r).
    functionDefinition("stdevpdistinct", 1, [r], r).

    % special function: refers to variable
    functionDefinition("isMember", 2, [anytype, anytype], b).
    functionDefinition("in", 2, [anytype, anytype], b).
        % aggregate functions
    functionDefinition("avg", 1, [i], r).
    functionDefinition("avg", 1, [r], r).
    functionDefinition("avg", 1, [bigint], bigint).
    functionDefinition("string_agg", 1, [i], s).
    functionDefinition("string_agg", 1, [r], s).
    functionDefinition("string_agg", 1, [s], s).
    functionDefinition("string_agg", 1, [b], s).
    functionDefinition("string_agg", 1, [date], s).
    functionDefinition("string_agg", 1, [time], s).
    functionDefinition("string_agg", 1, [datetime], s).
    functionDefinition("string_agg", 2, [i, s], s).
    functionDefinition("string_agg", 2, [r, s], s).
    functionDefinition("string_agg", 2, [s, s], s).
    functionDefinition("string_agg", 2, [b, s], s).
    functionDefinition("string_agg", 2, [date, s], s).
    functionDefinition("string_agg", 2, [time, s], s).
    functionDefinition("string_agg", 2, [datetime, s], s).

    functionDefinition("max", 1, [i], i).
    functionDefinition("max", 1, [r], r).
    functionDefinition("max", 1, [s], s).
    functionDefinition("max", 1, [time], time).
    functionDefinition("max", 1, [date], date).
    functionDefinition("max", 1, [datetime], datetime).
    functionDefinition("max", 1, [bigint], bigint).
    functionDefinition("min", 1, [i], i).
    functionDefinition("min", 1, [r], r).
    functionDefinition("min", 1, [s], s).
    functionDefinition("min", 1, [time], time).
    functionDefinition("min", 1, [date], date).
    functionDefinition("min", 1, [datetime], datetime).
    functionDefinition("min", 1, [bigint], bigint).
    functionDefinition("count", 1, [anytype], i).
    functionDefinition("distinct", 1, [anytype], i).
    functionDefinition("sum", 1, [i], i).
    functionDefinition("sum", 1, [r], r).
    functionDefinition("sum", 1, [bigint], bigint).
        % logical functions
    functionDefinition("iif", 3, [b, r, r], r).
    functionDefinition("iif", 3, [b, i, i], i).
    functionDefinition("iif", 3, [b, i, r], r).
    functionDefinition("iif", 3, [b, r, i], r).
    functionDefinition("iif", 3, [b, b, b], b).
    functionDefinition("iif", 3, [b, s, s], s).
    functionDefinition("iif", 3, [b, date, date], date).
    functionDefinition("iif", 3, [b, time, time], time).
    functionDefinition("iif", 3, [b, datetime, datetime], datetime).

    functionDefinition("ifthenendif", 2, [b, r], r).
    functionDefinition("ifthenendif", 2, [b, i], i).
    functionDefinition("ifthenendif", 2, [b, b], b).
    functionDefinition("ifthenendif", 2, [b, s], s).
    functionDefinition("ifthenendif", 2, [b, date], date).
    functionDefinition("ifthenendif", 2, [b, time], time).
    functionDefinition("ifthenendif", 2, [b, datetime], datetime).
    functionDefinition("ifthenendif", 2, [b, bigint], bigint).
        %
    functionDefinition("exists", 1, [i], b).
    functionDefinition("exists", 1, [b], b).
    functionDefinition("exists", 1, [s], b).
    functionDefinition("exists", 1, [r], b).
    functionDefinition("exists", 1, [date], b).
    functionDefinition("exists", 1, [time], b).
    functionDefinition("exists", 1, [datetime], b).
    functionDefinition("exists", 1, [bigint], b).
        %
    functionDefinition("isnull", 2, [b, b], b).
    functionDefinition("isnull", 2, [s, s], s).
    functionDefinition("isnull", 2, [i, i], i).
    functionDefinition("isnull", 2, [r, r], r).
    functionDefinition("isnull", 2, [r, i], r).
    functionDefinition("isnull", 2, [i, r], r).
    functionDefinition("isnull", 2, [date, date], date).
    functionDefinition("isnull", 2, [time, time], time).
    functionDefinition("isnull", 2, [datetime, datetime], datetime).
    functionDefinition("isnull", 2, [bigint, bigint], bigint).
    functionDefinition("isnull", 2, [s, b], b).
    functionDefinition("isnull", 2, [s, i], i).
    functionDefinition("isnull", 2, [s, r], r).
    functionDefinition("isnull", 2, [s, date], date).
    functionDefinition("isnull", 2, [s, time], time).
    functionDefinition("isnull", 2, [s, datetime], datetime).
    functionDefinition("isnull", 2, [s, bigint], bigint).
        %
    functionDefinition("isnull", 1, [i], b).
    functionDefinition("isnull", 1, [b], b).
    functionDefinition("isnull", 1, [s], b).
    functionDefinition("isnull", 1, [r], b).
    functionDefinition("isnull", 1, [date], b).
    functionDefinition("isnull", 1, [time], b).
    functionDefinition("isnull", 1, [datetime], b).
    functionDefinition("isnull", 1, [bigint], b).
        %
    functionDefinition("nullif", 2, [b, b], b).
    functionDefinition("nullif", 2, [s, s], s).
    functionDefinition("nullif", 2, [i, i], i).
    functionDefinition("nullif", 2, [r, r], r).
    functionDefinition("nullif", 2, [r, i], r).
    functionDefinition("nullif", 2, [i, r], r).
    functionDefinition("nullif", 2, [date, date], date).
    functionDefinition("nullif", 2, [time, time], time).
    functionDefinition("nullif", 2, [datetime, datetime], datetime).
    functionDefinition("nullif", 2, [bigint, bigint], bigint).
        % math functions
    functionDefinition("abs", 1, [i], r).
    functionDefinition("abs", 1, [r], r).
    functionDefinition("abs", 1, [bigint], bigint).
    functionDefinition("ceiling", 1, [i], i).
    functionDefinition("ceiling", 1, [r], i).
    functionDefinition("ceiling", 1, [bigint], bigint).
    functionDefinition("exp", 1, [r], r).
    functionDefinition("exp", 1, [i], r).
    functionDefinition("floor", 1, [i], i).
    functionDefinition("floor", 1, [r], i).
    functionDefinition("floor", 1, [bigint], bigint).
    functionDefinition("log", 1, [r], r).
    functionDefinition("log", 1, [i], r).
    functionDefinition("log", 1, [bigint], bigint).
    functionDefinition("log10", 1, [r], r).
    functionDefinition("log10", 1, [i], r).
    functionDefinition("log10", 1, [bigint], bigint).
    functionDefinition("max", 2, [i, i], r).
    functionDefinition("max", 2, [i, r], r).
    functionDefinition("max", 2, [r, i], r).
    functionDefinition("max", 2, [r, r], r).
    functionDefinition("max", 2, [time, time], time).
    functionDefinition("max", 2, [date, date], date).
    functionDefinition("max", 2, [datetime, datetime], datetime).
    functionDefinition("max", 2, [bigint, bigint], bigint).
    functionDefinition("min", 2, [i, i], r).
    functionDefinition("min", 2, [i, r], r).
    functionDefinition("min", 2, [r, i], r).
    functionDefinition("min", 2, [r, r], r).
    functionDefinition("min", 2, [time, time], time).
    functionDefinition("min", 2, [date, date], date).
    functionDefinition("min", 2, [datetime, datetime], datetime).
    functionDefinition("min", 2, [bigint, bigint], bigint).
    functionDefinition("power", 2, [r, i], r).
    functionDefinition("power", 2, [r, r], r).
    functionDefinition("power", 2, [i, i], r).
    functionDefinition("power", 2, [i, r], r).
    functionDefinition("rand", 0, [], r).
    functionDefinition("round", 1, [i], i).
    functionDefinition("round", 1, [r], i).
    functionDefinition("round", 2, [i, i], r).
    functionDefinition("round", 2, [r, i], r).
    functionDefinition("round", 2, [i, r], r).
    functionDefinition("round", 2, [r, r], r).
    functionDefinition("sign", 1, [i], i).
    functionDefinition("sign", 1, [r], i).
    functionDefinition("sqrt", 1, [r], r).
    functionDefinition("sqrt", 1, [i], r).
    functionDefinition("sqrt", 1, [bigint], r).
    functionDefinition("tofloat", 1, [i], r).
    functionDefinition("tofloat", 1, [bigint], r).
    functionDefinition("tofloat", 1, [r], r).
    functionDefinition("tofloat", 1, [s], r).
    functionDefinition("tofloat", 1, [anytype], r).
    functionDefinition("tofloatornull", 1, [s], r).
    functionDefinition("toint", 1, [i], i).
    functionDefinition("toint", 1, [r], i).
    functionDefinition("toint", 1, [s], i).
    functionDefinition("toint", 1, [anytype], i).
    functionDefinition("idiv", 2, [i, i], i).
    functionDefinition("idiv", 2, [i, r], i).
    functionDefinition("idiv", 2, [r, i], i).
    functionDefinition("idiv", 2, [r, r], i).
        % string functions
    functionDefinition("ascii", 1, [s], i).
    functionDefinition("char", 1, [i], s).
    functionDefinition("char", 1, [r], s).
    functionDefinition("charindex", 2, [s, s], i).
    functionDefinition("charindex", 3, [s, s, i], i).
    functionDefinition("charindex", 3, [s, s, r], i).
    functionDefinition("concat", 2, [s, s], s).
    functionDefinition("concat", 3, [s, s, s], s).
    functionDefinition("concat", 4, [s, s, s, s], s).
    functionDefinition("concat", 5, [s, s, s, s, s], s).
    functionDefinition("concat", 6, [s, s, s, s, s, s], s).
    functionDefinition("concat", 7, [s, s, s, s, s, s, s], s).
    functionDefinition("concat", 8, [s, s, s, s, s, s, s, s], s).
    functionDefinition("concat", 9, [s, s, s, s, s, s, s, s, s], s).
    functionDefinition("concat", 10, [s, s, s, s, s, s, s, s, s, s], s).
    functionDefinition("contains", 2, [s, s], b).
    functionDefinition("converttovarsizestring", 1, [s], s).
    functionDefinition("startswith", 2, [s, s], b).
    functionDefinition("endswith", 2, [s, s], b).
    functionDefinition("insert", 3, [s, i, s], s).
    functionDefinition("insert", 3, [s, r, s], s).
    functionDefinition("like", 2, [s, s], b).
    functionDefinition("len", 1, [s], i).
    functionDefinition("lower", 1, [s], s).
    functionDefinition("maxlen", 2, [s, i], s).
    functionDefinition("maxlen", 2, [s, r], s).
    functionDefinition("upper", 1, [s], s).
    functionDefinition("padleft", 2, [s, i], s).
    functionDefinition("padleft", 2, [s, r], s).
    functionDefinition("padleft", 3, [s, i, s], s).
    functionDefinition("padleft", 3, [s, r, s], s).
    functionDefinition("padright", 2, [s, i], s).
    functionDefinition("padright", 2, [s, r], s).
    functionDefinition("padright", 3, [s, i, s], s).
    functionDefinition("padright", 3, [s, r, s], s).
    functionDefinition("remove", 2, [s, i], s).
    functionDefinition("remove", 2, [s, r], s).
    functionDefinition("remove", 3, [s, i, i], s).
    functionDefinition("remove", 3, [s, r, r], s).
    functionDefinition("replace", 3, [s, s, s], s).
    functionDefinition("reverse", 1, [s], s).
    functionDefinition("substring", 2, [s, i], s).
    functionDefinition("substring", 2, [s, r], s).
    functionDefinition("substring", 3, [s, i, i], s).
    functionDefinition("substring", 3, [s, i, r], s).
    functionDefinition("substring", 3, [s, r, i], s).
    functionDefinition("substring", 3, [s, r, r], s).
    functionDefinition("tostr", 1, [b], s).
    functionDefinition("tostr", 1, [s], s).
    functionDefinition("tostr", 1, [i], s).
    functionDefinition("tostr", 1, [r], s).
    functionDefinition("tostr", 1, [date], s).
    functionDefinition("tostr", 1, [time], s).
    functionDefinition("tostr", 1, [datetime], s).
    functionDefinition("trim", 1, [s], s).
    functionDefinition("lefttrim", 1, [s], s).
    functionDefinition("righttrim", 1, [s], s).
        % date-time functions
    functionDefinition("addyears", 2, [r, datetime], datetime).
    functionDefinition("addyears", 2, [r, date], datetime).
    functionDefinition("addyears", 2, [r, time], datetime).
    functionDefinition("addyears", 2, [i, datetime], datetime).
    functionDefinition("addyears", 2, [i, date], datetime).
    functionDefinition("addyears", 2, [i, time], datetime).
    functionDefinition("addyears", 2, [r, anytype], datetime).
    functionDefinition("addyears", 2, [i, anytype], datetime).
    functionDefinition("addquarters", 2, [r, datetime], datetime).
    functionDefinition("addquarters", 2, [r, date], datetime).
    functionDefinition("addquarters", 2, [r, time], datetime).
    functionDefinition("addquarters", 2, [i, datetime], datetime).
    functionDefinition("addquarters", 2, [i, date], datetime).
    functionDefinition("addquarters", 2, [i, time], datetime).
    functionDefinition("addquarters", 2, [r, anytype], datetime).
    functionDefinition("addquarters", 2, [i, anytype], datetime).
    functionDefinition("addmonths", 2, [r, datetime], datetime).
    functionDefinition("addmonths", 2, [r, date], datetime).
    functionDefinition("addmonths", 2, [r, time], datetime).
    functionDefinition("addmonths", 2, [i, datetime], datetime).
    functionDefinition("addmonths", 2, [i, date], datetime).
    functionDefinition("addmonths", 2, [i, time], datetime).
    functionDefinition("addmonths", 2, [r, anytype], datetime).
    functionDefinition("addmonths", 2, [i, anytype], datetime).
    functionDefinition("addweeks", 2, [r, datetime], datetime).
    functionDefinition("addweeks", 2, [r, date], datetime).
    functionDefinition("addweeks", 2, [r, time], datetime).
    functionDefinition("addweeks", 2, [i, datetime], datetime).
    functionDefinition("addweeks", 2, [i, date], datetime).
    functionDefinition("addweeks", 2, [i, time], datetime).
    functionDefinition("addweeks", 2, [r, anytype], datetime).
    functionDefinition("addweeks", 2, [i, anytype], datetime).
    functionDefinition("adddays", 2, [r, datetime], datetime).
    functionDefinition("adddays", 2, [r, date], datetime).
    functionDefinition("adddays", 2, [r, time], datetime).
    functionDefinition("adddays", 2, [i, datetime], datetime).
    functionDefinition("adddays", 2, [i, date], datetime).
    functionDefinition("adddays", 2, [i, time], datetime).
    functionDefinition("adddays", 2, [i, s], datetime).
    functionDefinition("adddays", 2, [r, anytype], datetime).
    functionDefinition("adddays", 2, [i, anytype], datetime).
    functionDefinition("addhours", 2, [r, datetime], datetime).
    functionDefinition("addhHours", 2, [r, date], datetime).
    functionDefinition("addhours", 2, [r, time], datetime).
    functionDefinition("addhours", 2, [i, datetime], datetime).
    functionDefinition("addhours", 2, [i, date], datetime).
    functionDefinition("addhours", 2, [i, time], datetime).
    functionDefinition("addhours", 2, [i, s], datetime).
    functionDefinition("addhours", 2, [r, anytype], datetime).
    functionDefinition("addhours", 2, [i, anytype], datetime).
    functionDefinition("addminutes", 2, [r, datetime], datetime).
    functionDefinition("addminutes", 2, [r, date], datetime).
    functionDefinition("addminutes", 2, [r, time], datetime).
    functionDefinition("addminutes", 2, [i, datetime], datetime).
    functionDefinition("addminutes", 2, [i, date], datetime).
    functionDefinition("addminutes", 2, [i, time], datetime).
    functionDefinition("addminutes", 2, [i, s], datetime).
    functionDefinition("addminutes", 2, [r, anytype], datetime).
    functionDefinition("addminutes", 2, [i, anytype], datetime).
    functionDefinition("addseconds", 2, [r, datetime], datetime).
    functionDefinition("addseconds", 2, [r, date], datetime).
    functionDefinition("addseconds", 2, [r, time], datetime).
    functionDefinition("addseconds", 2, [i, datetime], datetime).
    functionDefinition("addseconds", 2, [i, date], datetime).
    functionDefinition("addseconds", 2, [i, time], datetime).
    functionDefinition("addseconds", 2, [i, s], datetime).
    functionDefinition("addseconds", 2, [r, anytype], datetime).
    functionDefinition("addseconds", 2, [i, anytype], datetime).
    functionDefinition("addmilliseconds", 2, [r, datetime], datetime).
    functionDefinition("addmilliseconds", 2, [r, date], datetime).
    functionDefinition("addmilliseconds", 2, [r, time], datetime).
    functionDefinition("addmilliseconds", 2, [i, datetime], datetime).
    functionDefinition("addmilliseconds", 2, [i, date], datetime).
    functionDefinition("addmilliseconds", 2, [i, time], datetime).
    functionDefinition("addmilliseconds", 2, [r, anytype], datetime).
    functionDefinition("addmilliseconds", 2, [i, anytype], datetime).
    functionDefinition("datediffyears", 2, [datetime, datetime], r).
    functionDefinition("datediffquarters", 2, [datetime, datetime], r).
    functionDefinition("datediffmonths", 2, [datetime, datetime], r).
    functionDefinition("datediffweeks", 2, [datetime, datetime], r).
    functionDefinition("datediffdays", 2, [datetime, datetime], r).
    functionDefinition("datediffhours", 2, [datetime, datetime], r).
    functionDefinition("datediffminutes", 2, [datetime, datetime], r).
    functionDefinition("datediffseconds", 2, [datetime, datetime], r).
    functionDefinition("datediffmilliseconds", 2, [datetime, datetime], r).
    functionDefinition("getyear", 1, [datetime], r).
    functionDefinition("getyear", 1, [date], r).
    functionDefinition("getyear", 1, [anytype], r).
    functionDefinition("getquarter", 1, [datetime], r).
    functionDefinition("getquarter", 1, [date], r).
    functionDefinition("getquarter", 1, [anytype], r).
    functionDefinition("getmonth", 1, [datetime], r).
    functionDefinition("getmonth", 1, [date], r).
    functionDefinition("getmonth", 1, [anytype], r).
    functionDefinition("getweek", 1, [datetime], r).
    functionDefinition("getweek", 1, [date], r).
    functionDefinition("getweek", 1, [anytype], r).
    functionDefinition("getisoweek", 1, [datetime], r).
    functionDefinition("getisoweek", 1, [date], r).
    functionDefinition("getisoweek", 1, [anytype], r).
    functionDefinition("getday", 1, [datetime], r).
    functionDefinition("getday", 1, [date], r).
    functionDefinition("getday", 1, [anytype], r).
    functionDefinition("gethour", 1, [datetime], r).
    functionDefinition("gethour", 1, [time], r).
    functionDefinition("gethour", 1, [anytype], r).
    functionDefinition("getminute", 1, [datetime], r).
    functionDefinition("getminute", 1, [time], r).
    functionDefinition("getminute", 1, [anytype], r).
    functionDefinition("getsecond", 1, [datetime], r).
    functionDefinition("getsecond", 1, [time], r).
    functionDefinition("getsecond", 1, [anytype], r).
    functionDefinition("getmillisecond", 1, [datetime], r).
    functionDefinition("getmillisecond", 1, [time], r).
    functionDefinition("getmillisecond", 1, [anytype], r).
    functionDefinition("getdayofweek", 1, [datetime], r).
    functionDefinition("getdayofweek", 1, [date], r).
    functionDefinition("getdayofweek", 1, [anytype], r).
    functionDefinition("getdayofyear", 1, [datetime], r).
    functionDefinition("getdayofyear", 1, [date], r).
    functionDefinition("getdayofyear", 1, [anytype], r).
    functionDefinition("utcnow", 0, [], datetime).
    functionDefinition("now", 0, [], datetime).
        % date-time conversions
    functionDefinition("gettime", 1, [datetime], time).
    functionDefinition("gettime", 1, [time], time).
    functionDefinition("gettime", 1, [s], time).
    functionDefinition("gettime", 1, [anytype], time).
    functionDefinition("getdate", 1, [datetime], date).
    functionDefinition("getdate", 1, [date], date).
    functionDefinition("getdate", 1, [s], date).
    functionDefinition("getdate", 1, [anytype], date).
    functionDefinition("getdate", 2, [datetime, s], date).
    functionDefinition("gettime", 2, [datetime, s], time).
    functionDefinition("getdateora", 1, [s], date).
    functionDefinition("constructdatetime", 2, [date, time], datetime).
    functionDefinition("todatetime", 1, [date], datetime).
    functionDefinition("todatetime", 1, [datetime], datetime).
    functionDefinition("todatetime", 1, [anytype], datetime).
    functionDefinition("todatetime", 1, [s], datetime).
    functionDefinition("getdatestr", 1, [datetime], s).
    functionDefinition("getdatestr", 1, [date], s).
    functionDefinition("getdatestr", 1, [anytype], s).
    functionDefinition("gettimestr", 1, [datetime], s).
    functionDefinition("gettimestr", 1, [time], s).
    functionDefinition("gettimestr", 1, [anytype], s).
        % special functions
    functionDefinition("cumulativetotal", 2, [r, r], r).
    functionDefinition("cumulativetotal", 2, [i, i], r).
    functionDefinition("cumulativetotal", 2, [i, r], r).
    functionDefinition("cumulativetotal", 2, [r, i], r).
    functionDefinition("cumulativetotalex", 3, [anytype, anytype, anytype], r).

    functionDefinition("settzforinneroperations", 2, [i, s], r).
    functionDefinition("settzforinneroperations", 2, [r, s], r).
    functionDefinition("setfirstweekdayforinneroperations", 2, [r, i], r).
    functionDefinition("setfirstweekdayforinneroperations", 2, [r, r], r).
    functionDefinition("setfirstmonthoffiscalyearforinneroperations", 2, [r, i], r).
    functionDefinition("setfirstmonthoffiscalyearforinneroperations", 2, [r, r], r).

    functionDefinition("row_number", 0, [], r).

    % special for Oracle
    functionDefinition("do_date", 1, [i], date).
    functionDefinition("do_date", 1, [r], date).
    functionDefinition("dt_minut_offset", 2, [datetime, i], i).
    functionDefinition("dt_minut_offset", 2, [datetime, r], i).
    functionDefinition("dt_minut_offset", 2, [anytype, i], i).
    functionDefinition("dt_minut_offset", 2, [anytype, r], i).
    functionDefinition("dt_minut_offset_end", 2, [datetime, i], i).
    functionDefinition("dt_minut_offset_end", 2, [datetime, r], i).
    functionDefinition("mo_date", 1, [i], datetime).
    functionDefinition("mo_date", 1, [r], datetime).

    % internal function
    functionDefinition("getlocalizedtext", 2, [s, s], s).

%=====================================================================================================
% SQL templates for code generation
%=====================================================================================================
clauses
    % special function
    sqlTemplate("ismember", 2, "%1 in (%2)", both).

    % statistical function (some only for MSSQL - mentioned in help)
    sqlTemplate("var", 1, "var(%1)", ms_sql).
    sqlTemplate("var", 1, "variance(%1)", oracle).
    sqlTemplate("vardistinct", 1, "var(distinct %1)", ms_sql).
    sqlTemplate("vardistinct", 1, "variance(distinct %1)", oracle).
    sqlTemplate("varp", 1, "varp(%1)", ms_sql).
    sqlTemplate("varp", 1, "var_pop(%1)", oracle).
    sqlTemplate("varpdistinct", 1, "varp(distinct %1)", ms_sql).
    sqlTemplate("stdev", 1, "stdev(%1)", ms_sql).
    sqlTemplate("stdev", 1, "stddev(%1)", oracle).
    sqlTemplate("stdevdistinct", 1, "stdev(distinct %1)", ms_sql).
    sqlTemplate("stdevdistinct", 1, "stddev(distinct %1)", oracle).
    sqlTemplate("stdevp", 1, "stdevp(%1)", ms_sql).
    sqlTemplate("stdevp", 1, "stddev_pop(%1)", oracle).
    sqlTemplate("stdevpdistinct", 1, "stdevp(distinct %1)", ms_sql).

    % special function
    sqlTemplate("in", 2, "%1 in (%2)", both).
    sqlTemplate("inforvariables", 2, "%1 in %2", both).

    % aggregate functions
    sqlTemplate("avg", 1, "avg(%1)", both).
    sqlTemplate("count", 1, "count(%1)", both).
    sqlTemplate("distinct", 1, "distinct(%1)", both).
    sqlTemplate("max", 1, "max(%1)", both).
    sqlTemplate("min", 1, "min(%1)", both).
    sqlTemplate("sum", 1, "sum(%1)", both).
    sqlTemplate("string_agg", 1, "string_agg(%1),',')", ms_sql).
    sqlTemplate("string_agg", 1, "listagg(%1),',')", oracle).
    sqlTemplate("string_agg", 2, "string_agg(%1),%2)", ms_sql).
    sqlTemplate("string_agg", 2, "listagg(%1),%2)", oracle).

    % logical functions
    sqlTemplate("iif", 3, "iif(%1,%2,%3)", ms_sql).
    sqlTemplate("iif", 3, "case when (%1) then %2 else %3 end", oracle).
    sqlTemplate("ifthenendif", 2, "case when (%1) then %2 end", both).
    sqlTemplate("isnull", 2, "isNull(%1,%2)", ms_sql).
    sqlTemplate("isnull", 2, "NVL(%1,%2)", oracle).
    sqlTemplate("isnull", 1, " %1 is Null ", both).
    sqlTemplate("nullif", 2, "NULLIF(%1,%2)", both).
    sqlTemplate("and", 2, "(%1 AND %2)", both).
    sqlTemplate("or", 2, "(%1 OR %2)", both).

    % math functions
    sqlTemplate("abs", 1, "abs(%1)", both).
    sqlTemplate("ceiling", 1, "ceiling(%1)", ms_sql).
    sqlTemplate("ceiling", 1, "ceil(%1)", oracle).
    sqlTemplate("exp", 1, "exp(%1)", both).
    sqlTemplate("floor", 1, "floor(%1)", both).
    sqlTemplate("log", 1, "log(%1)", ms_sql).
    sqlTemplate("log", 1, "ln(%1)", oracle).
    sqlTemplate("log10", 1, "log10(%1)", ms_sql).
    sqlTemplate("log10", 1, "log(10, %1)", oracle).
    sqlTemplate("max", 2, "iif(%1>%2, %1, %2)", ms_sql).
    sqlTemplate("max", 2, "case when (%1>%2) then %1 else %2 end", oracle).
    sqlTemplate("min", 2, "iif(%1<%2, %1, %2)", ms_sql).
    sqlTemplate("min", 2, "case when (%1<%2) then %1 else %2 end", oracle).
    sqlTemplate("power", 2, "power(%1,%2)", both).
    sqlTemplate("rand", 0, "rand()", ms_sql).
    sqlTemplate("rand", 0, "DBMS_RANDOM.VALUE", oracle).
    sqlTemplate("round", 1, "round(%1, 0)", both).
    sqlTemplate("round", 2, "round(%1, %2)", both).
    sqlTemplate("sign", 1, "sign(%1)", both).
    sqlTemplate("sqrt", 1, "sqrt(%1)", both).
    sqlTemplate("tofloat", 1, "convert(float,%1)", ms_sql).
    sqlTemplate("tofloat", 1, "cast(%1 as float)", oracle).
    sqlTemplate("tofloatornull", 1, "try_convert(float,%1)", ms_sql).
    sqlTemplate("tofloatornull", 1, "case when regexp_like(%1, '^-?[[:digit:],.]+$') then cast(%1 as float) else NULL end", oracle).
    sqlTemplate("toint", 1, "convert(int,%1)", ms_sql).
    sqlTemplate("toint", 1, "cast(%1 as int)", oracle).

    % string functions
    sqlTemplate("ascii", 1, "ascii(%1)", both).
    sqlTemplate("char", 1, "char(%1)", ms_sql).
    sqlTemplate("char", 1, "chr(%1)", oracle).
    sqlTemplate("charindex", 2, "charIndex(%1,%2)", ms_sql).
    sqlTemplate("charindex", 2, "instr(%1,%2)", oracle).
    sqlTemplate("charindex", 3, "charIndex(%1,%2,%3)", ms_sql).
    sqlTemplate("charindex", 3, "instr(%1,%2,%3)", oracle).
    sqlTemplate("concat", 2, "concat(%1,%2)", ms_sql).
    sqlTemplate("concat", 2, "(%1 || %2)", oracle).
    sqlTemplate("concat", 3, "concat(%1,%2,%3)", ms_sql).
    sqlTemplate("concat", 3, "(%1 || %2 || %3)", oracle).
    sqlTemplate("concat", 4, "concat(%1,%2,%3,%4)", ms_sql).
    sqlTemplate("concat", 4, "(%1 || %2 || %3 || %4)", oracle).
    sqlTemplate("concat", 5, "concat(%1,%2,%3,%4,%5)", ms_sql).
    sqlTemplate("concat", 5, "(%1 || %2 || %3 || %4 || %5)", oracle).
    sqlTemplate("concat", 6, "concat(%1,%2,%3,%4,%5,%6)", ms_sql).
    sqlTemplate("concat", 6, "(%1 || %2 || %3 || %4 || %5 || %6)", oracle).
    sqlTemplate("concat", 7, "concat(%1,%2,%3,%4,%5,%6,%7)", ms_sql).
    sqlTemplate("concat", 7, "(%1 || %2 || %3 || %4 || %5 || %6 || %7)", oracle).
    sqlTemplate("concat", 8, "concat(%1,%2,%3,%4,%5,%6,%7,%8)", ms_sql).
    sqlTemplate("concat", 8, "(%1 || %2 || %3 || %4 || %5 || %6 || %7 || %8)", oracle).
    sqlTemplate("concat", 9, "concat(%1,%2,%3,%4,%5,%6,%7,%8,%9)", ms_sql).
    sqlTemplate("concat", 9, "(%1 || %2 || %3 || %4 || %5 || %6 || %7 || %8 || %9)", oracle).
    sqlTemplate("concat", 10, "concat(%1,%2,%3,%4,%5,%6,%7,%8,%9,%10)", ms_sql).
    sqlTemplate("concat", 10, "(%1 || %2 || %3 || %4 || %5 || %6 || %7 || %8 || %9 || %10)", oracle).
    sqlTemplate("contains", 2, "(case when (charIndex(%2, %1) != 0) then 1 else 0 end)", ms_sql).
    sqlTemplate("contains", 2, "(case when (instr(%1, %2) != 0) then 1 else 0 end)", oracle).
    sqlTemplate("converttovarsizestring", 1, "cast(%1 as NVARCHAR(MAX))", ms_sql).
    sqlTemplate("converttovarsizestring", 1, "to_clob(%1)", oracle).
    sqlTemplate("startswith", 2, "iif(charindex(%2, %1, 1)=1,1,0)", ms_sql).
    sqlTemplate("startswith", 2, "(case when (instr(%1, %2, 1) = 1) then 1 else 0 end)", oracle).
    sqlTemplate("endswith", 2, "iif(charIndex(%2, %1) + len(%2) - 1 = len(%1), 1, 0)", ms_sql).
    sqlTemplate("endswith", 2, "(case when (instr(%1, %2, length(%1)-length(%2)+1) = length(%1)-length(%2)+1) then 1 else 0 end)", oracle).
    sqlTemplate("insert", 3, "substring(%1, iif(%2=0,0,1), %2-1)+%3+substring(%1, %2, len(%1)-%2+1)", ms_sql).
    sqlTemplate("insert", 3, "(substr(%1, 1, %2 - 1) || %3 || substr(%1, %2, length(%1) - %2 + 1))", oracle).
    sqlTemplate("len", 1, "len(%1)", ms_sql).
    sqlTemplate("len", 1, "length(%1)", oracle).
    sqlTemplate("like", 2, "%1 like %2", both).
    sqlTemplate("lower", 1, "lower(%1)", both).
    sqlTemplate("maxlen", 2, "left(%1,%2)", ms_sql).
    sqlTemplate("maxlen", 2, "substr(%1,%2)", oracle).
    sqlTemplate("upper", 1, "upper(%1)", both).
    sqlTemplate("padleft", 2, "replicate(' ',%2-len(%1))+%1", ms_sql).
    sqlTemplate("padleft", 2, "lpad(%1, %2)", oracle).
    sqlTemplate("padleft", 3, "replicate(left(%3, 1), %2-len(%1))+%1", ms_sql).
    sqlTemplate("padleft", 3, "lpad(%1,%2,%3)", oracle).
    sqlTemplate("padright", 2, "concat(%1,replicate(' ', %2-len(%1)))", ms_sql).
    sqlTemplate("padright", 2, "rpad(%1,%2)", oracle).
    sqlTemplate("padright", 3, "concat(%1,replicate(left(%3, 1), %2 - len(%1)))", ms_sql).
    sqlTemplate("padright", 3, "rpad(%1,%2,%3)", oracle).
    sqlTemplate("remove", 2, "stuff(%1,%2,len(%1)+1-%2,'')", ms_sql).
    sqlTemplate("remove", 2, "concat(substr(%1,1, %2-1),substr(%1, %2+1, length(%1)-%2))", oracle).
    sqlTemplate("remove", 3, "stuff(%1,%2,%3,'')", ms_sql).
    sqlTemplate("remove", 3, "concat(substr(%1,1,%2-1), substr(%1, %2+%3, length(%1)-%2-%3+1))", oracle).
    sqlTemplate("replace", 3, "replace(%1,%2,%3)", both).
    sqlTemplate("reverse", 1, "reverse(%1)", both).
    sqlTemplate("substring", 2, "substring(%1, %2, len(%1)+1-%2)", ms_sql).
    sqlTemplate("substring", 2, "substr(%1, %2, length(%1)+1-%2)", oracle).
    sqlTemplate("substring", 3, "substring(%1, %2, %3)", ms_sql).
    sqlTemplate("substring", 3, "substr(%1, %2, %3)", oracle).
    sqlTemplate("tostr", 1, "convert(nvarchar,%1)", ms_sql).
    sqlTemplate("tostr", 1, "to_clob(%1)", oracle).
    sqlTemplate("trim", 1, "ltrim(rtrim(%1))", ms_sql).
    sqlTemplate("trim", 1, "trim(BOTH ' ' FROM %1)", oracle).
    sqlTemplate("lefttrim", 1, "ltrim(%1)", ms_sql).
    sqlTemplate("lefttrim", 1, "trim(LEADING ' ' FROM %1)", oracle).
    sqlTemplate("righttrim", 1, "rtrim(%1)", ms_sql).
    sqlTemplate("righttrim", 1, "trim(TRAILING ' ' FROM %1)", oracle).

    % date-time SQL templates
    sqlTemplate("addyears", 2, "dateadd(year,%1,%2)", ms_sql).
    sqlTemplate("addyears", 2, "add_months(%2,12*(%1))", oracle).
    sqlTemplate("addquarters", 2, "dateadd(quarter,%1,%2)", ms_sql).
    sqlTemplate("addquarters", 2, "add_months(%2,3*(%1))", oracle).
    sqlTemplate("addmonths", 2, "dateadd(month,%1,%2)", ms_sql).
    sqlTemplate("addmonths", 2, "add_months(%2,%1)", oracle).
    sqlTemplate("addweeks", 2, "dateadd(week,%1,%2)", ms_sql).
    sqlTemplate("addweeks", 2, "%2+7*(%1)", oracle).
    sqlTemplate("adddays", 2, "dateadd(day,%1,%2)", ms_sql).
    sqlTemplate("adddays", 2, "%2+(%1)", oracle).
    sqlTemplate("addhours", 2, "dateadd(hour,%1,%2)", ms_sql).
    sqlTemplate("addhours", 2, "%2+(%1/24)", oracle).
    sqlTemplate("addminutes", 2, "dateadd(minute,%1,%2)", ms_sql).
    sqlTemplate("addminutes", 2, "%2+(%1/1440)", oracle).
    sqlTemplate("addseconds", 2, "dateadd(second,%1,%2)", ms_sql).
    sqlTemplate("addseconds", 2, "%2+(%1/86400)", oracle).
    sqlTemplate("addmilliseconds", 2, "dateadd(millisecond,%1,%2)", ms_sql).
    sqlTemplate("addmilliseconds", 2, "%2+(%1/86400000)", oracle).
    sqlTemplate("datediffyears", 2, "datediff(year, %1, %2)", ms_sql).
    sqlTemplate("datediffyears", 2, "floor(months_between(%2, %1) /12)", oracle).
    sqlTemplate("datediffquarters", 2, "datediff(quarter, %1, %2)", ms_sql).
    sqlTemplate("datediffquarters", 2, "floor(months_between(%2, %1) /3)", oracle).
    sqlTemplate("datediffmonths", 2, "datediff(month, %1, %2)", ms_sql).
    sqlTemplate("datediffmonths", 2, "floor(months_between(%2, %1))", oracle).
    sqlTemplate("datediffweeks", 2, "datediff(week, %1, %2)", ms_sql).
    sqlTemplate("datediffweeks", 2, "floor((trunc(%2) - trunc(%1))/7)", oracle).
    sqlTemplate("datediffdays", 2, "datediff(day, %1, %2)", ms_sql).
    sqlTemplate("datediffdays", 2, "trunc(%2) - trunc(%1)", oracle).
    sqlTemplate("datediffhours", 2, "datediff(hour, %1, %2)", ms_sql).
    sqlTemplate("datediffhours", 2, "round((cast(%2 as date) - cast(%1 as date))*24)", oracle).
    sqlTemplate("datediffminutes", 2, "datediff(minute, %1, %2)", ms_sql).
    sqlTemplate("datediffminutes", 2, "round((cast(%2 as date) - cast(%1 as date))*1440)", oracle).
    sqlTemplate("datediffseconds", 2, "datediff(second, %1, %2)", ms_sql).
    sqlTemplate("datediffseconds", 2, "round((cast(%2 as date) - cast(%1 as date))*86400)", oracle).
    sqlTemplate("datediffmilliseconds", 2, "datediff(millisecond, %1, %2)", ms_sql).
    sqlTemplate("datediffmilliseconds", 2, "round((cast(%2 as date) - cast(%1 as date))*86400000)", oracle).
    sqlTemplate("getyear", 1, "datepart(year, %1)", ms_sql).
    sqlTemplate("getyear", 1, "extract(year from %1)", oracle).
    sqlTemplate("getquarter", 1, "datepart(quarter, %1)", ms_sql).
    sqlTemplate("getquarter", 1, "to_char(%1, 'Q')", oracle).
    sqlTemplate("getmonth", 1, "datepart(month, %1)", ms_sql).
    sqlTemplate("getmonth", 1, "extract(month from %1)", oracle).
    sqlTemplate("getweek", 1, "datepart(week, %1)", ms_sql).
    sqlTemplate("getweek", 1, "to_char(%1, 'WW')", oracle).
    sqlTemplate("getisoweek", 1, "((DATEPART(dy,DATEDIFF(dd,0,%1)/7*7+3)+6)/7)", ms_sql).
    sqlTemplate("getisoweek", 1, "to_char(%1, 'iw')", oracle).
    sqlTemplate("getday", 1, "datepart(day, %1)", ms_sql).
    sqlTemplate("getday", 1, "extract(day from %1)", oracle).
    sqlTemplate("getdayofweek", 1, "datepart(weekday, %1)", ms_sql).
    sqlTemplate("getdayofweek", 1, "to_char(%1, 'd')", oracle).
    sqlTemplate("getdayofyear", 1, "datepart(dayofyear, %1)", ms_sql).
    sqlTemplate("getdayofyear", 1, "to_char(%1, 'DDD')", oracle).
    sqlTemplate("gethour", 1, "datepart(hour, %1)", ms_sql).
    sqlTemplate("gethour", 1, "to_char(%1, 'hh24')", oracle).
    sqlTemplate("getminute", 1, "datepart(minute, %1)", ms_sql).
    sqlTemplate("getminute", 1, "to_char(%1, 'mi')", oracle).
    sqlTemplate("getsecond", 1, "datepart(second, %1)", ms_sql).
    sqlTemplate("getsecond", 1, "to_char(%1, 'ss')", oracle).
    sqlTemplate("getmillisecond", 1, "datepart(millisecond, %1)", ms_sql).
    sqlTemplate("getmillisecond", 1, "to_char(to_timestamp(%1), 'FF3')", oracle).
    sqlTemplate("utcnow", 0, "getutcdate()", ms_sql).
    sqlTemplate("now", 0, "getdate()", ms_sql).
    sqlTemplate("utcnow", 0, "sys_extract_utc(systimestamp)", oracle).
    sqlTemplate("now", 0, "current_timestamp", oracle).

    % date-time conversions
    sqlTemplate("gettime", 1, "convert(time,%1)", ms_sql).
    sqlTemplate("gettime", 1, "to_char(%1, 'HH24:MI:SS')", oracle).
    sqlTemplate("gettime", 2, "CAST(%1 AT TIME ZONE 'UTC' AT TIME ZONE %2 AS TIME)", ms_sql).
    sqlTemplate("getdate", 2, "CAST(%1 AT TIME ZONE 'UTC' AT TIME ZONE %2 AS DATE)", ms_sql).
    sqlTemplate("getdate", 1, "convert(date,%1)", ms_sql).
    sqlTemplate("getdate", 1, "to_char(%1, 'YYYY-MM-DD')", oracle).
    sqlTemplate("getdateora", 1, "to_date(%1, 'YYYY-MM-DD')", oracle).
    sqlTemplate("constructdatetime", 2,
            "datetimefromparts(year(%1), month(%1), day(%1), datepart(hour, %2), datepart(minute, %2), datepart(second, %2), datepart(millisecond, %2))",
            ms_sql).
    sqlTemplate("constructdatetime", 2, @"to_timestamp(extract(year from to_date(%1, 'YYYY-MM-DD')) || '-' ||
extract(month from to_date(%1, 'YYYY-MM-DD')) || '-' ||
extract(day from to_date(%1, 'YYYY-MM-DD')) || ' ' ||
to_char(to_date(%2, 'HH24:MI:SS'), 'HH24') || ':' ||
to_char(to_date(%2, 'HH24:MI:SS'), 'MI') || ':' ||
to_char(to_date(%2, 'HH24:MI:SS'), 'SS'), 'YYYY-MM-DD HH24:MI:SS')",
            oracle).
    sqlTemplate("todatetime", 1, "convert(datetime,%1)", ms_sql).
    sqlTemplate("todatetime", 1, "to_char(%1, 'YYYY-MM-DD HH24:MI:SS')", oracle).

    sqlTemplate("getdatestr", 1, "convert(nvarchar, convert(date,%1))", ms_sql).
    sqlTemplate("getdatestr", 1, "to_char(%1, 'YYYY-MM-DD')", oracle).

    sqlTemplate("gettimestr", 1, "convert(nvarchar, timefromparts(datepart(hour, %1), datepart(minute, %1), datepart(second, %1),0,0))", ms_sql).
    sqlTemplate("gettimestr", 1, "to_char(%1, 'HH24:MI:SS')", oracle).

    % special functions
    sqlTemplate("cumulativetotal", 2, "SUM(%1) OVER (order by %2)", both).
    sqlTemplate("cumulativetotalex", 3, "SUM(%1) OVER (partition by %2 order by %3 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)", both).

    %special conversion functions for StaffPlan
    sqlTemplate("do_date", 1, @"dbo.do_date(%1)", both).
    sqlTemplate("dt_minut_offset", 2, @"dbo.dt_minut_offset(dbo.to_timestamp(%1, 'YYYY-MM-DD HH24:MI:SS.FF3'),%2)", both).
    sqlTemplate("dt_minut_offset_end", 2, @"dbo.dt_minut_offset_end(dbo.to_timestamp(%1, 'YYYY-MM-DD HH24:MI:SS.FF3'),%2)", both).
    sqlTemplate("mo_date", 1, @"dbo.mo_date(%1)", both).

    %internal function
    sqlTemplate("getlocalizedtext", 2, @"dbo.fnGetMonoLanguageText(%1,%2)", ms_sql).

clauses
    getFuncReturnValueSize(FuncName) = 2097152 :-
        FuncName in ["getlocalizedtext", "striphtml", "converttovarsizestring"],
        !.
    getFuncReturnValueSize(_) = 0.

end implement exprRepository
