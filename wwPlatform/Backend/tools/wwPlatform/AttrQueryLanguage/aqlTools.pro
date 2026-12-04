% Copyright PDC

namespace wwPlatform

implement aqlTools
    open core, aql, dbmanagement, attribute

clauses
    attributeType2SQLType(datetime, ms_sql) = "datetime2".
    attributeType2SQLType(date, ms_sql) = "date".
    attributeType2SQLType(time, ms_sql) = "time".
    attributeType2SQLType(i, ms_sql) = "int".
    attributeType2SQLType(bigint, ms_sql) = "bigint".
    attributeType2SQLType(r, ms_sql) = "real".
    attributeType2SQLType(b, ms_sql) = "bit".
    attributeType2SQLType(s, ms_sql) = "nvarchar(max)".
    attributeType2SQLType(datetime, oracle) = "datetime".
    attributeType2SQLType(date, oracle) = "date".
    attributeType2SQLType(time, oracle) = "date".
    attributeType2SQLType(i, oracle) = "number".
    attributeType2SQLType(bigint, oracle) = "number".
    attributeType2SQLType(r, oracle) = "real".
    attributeType2SQLType(b, oracle) = "number".
    attributeType2SQLType(s, oracle) = "varchar2".
    attributeType2SQLType(datetime, postgresql) = "timestamp".
    attributeType2SQLType(date, postgresql) = "date".
    attributeType2SQLType(time, postgresql) = "time".
    attributeType2SQLType(i, postgresql) = "integer".
    attributeType2SQLType(bigint, postgresql) = "bigint".
    attributeType2SQLType(r, postgresql) = "real".
    attributeType2SQLType(b, postgresql) = "smallint".
    attributeType2SQLType(s, postgresql) = "text".

clauses
    getAQLTypeFromString("b") = wwPlatform\attribute::b :-
        !.
    getAQLTypeFromString("s") = wwPlatform\attribute::s :-
        !.
    getAQLTypeFromString("i") = wwPlatform\attribute::i :-
        !.
    getAQLTypeFromString("bigint") = wwPlatform\attribute::bigint :-
        !.
    getAQLTypeFromString("r") = wwPlatform\attribute::r :-
        !.
    getAQLTypeFromString("date") = wwPlatform\attribute::date :-
        !.
    getAQLTypeFromString("time") = wwPlatform\attribute::time :-
        !.
    getAQLTypeFromString("datetime") = wwPlatform\attribute::datetime :-
        !.
    getAQLTypeFromString(In) = _ :-
        serviceException::internalError("Internal error: SQL generation: getAQLTypeFromString('", In, "')").

clauses
    getUnitsInOneDay(day) = 1 :-
        !.
    getUnitsInOneDay(hour) = 24 :-
        !.
    getUnitsInOneDay(minute) = 1440 :-
        !.
    getUnitsInOneDay(second) = 86400 :-
        !.
    getUnitsInOneDay(millisecond) = 86400000 :-
        !.
    getUnitsInOneDay(_) = _ :-
        serviceException::frontendError("Unsupported interval type").

clauses
    getMonthsInDatePart(month) = 1 :-
        !.
    getMonthsInDatePart(quarter) = 3 :-
        !.
    getMonthsInDatePart(year) = 12 :-
        !.
    getMonthsInDatePart(_) = _ :-
        serviceException::frontendError("Unsupported interval type").

clauses
    calcAQLValueType(aql::null) = s.
    calcAQLValueType(s(_)) = s.
    calcAQLValueType(i(_)) = i.
    calcAQLValueType(bigint(_)) = bigint.
    calcAQLValueType(r(_)) = r.
    calcAQLValueType(b(_)) = b.
    calcAQLValueType(date(_)) = date.
    calcAQLValueType(datetime(_)) = datetime.
    calcAQLValueType(time(_)) = time.
    calcAQLValueType(list(ValueList)) = calcAQLValueListType(ValueList).

clauses
    calcAQLValueListType(ValueList) = Type :-
        TypeList = [ calcAQLValueType(V) || V in ValueList ],
        List1 = list::removeDuplicates(TypeList),
        if List1 = [Type] then
        elseif List1 = [r, i] or List1 = [i, r] then
            Type = r
        elseif List1 = [] then
            Type = s
        else
            exception::raise_definiteUser("Type of list cannot be calculated ")
        end if.

%=====================================================================================================
% Relation Operator.
%=====================================================================================================
clauses
    tryConvertStringTorelationOP(RelationOPInput) = RelationOp :-
        str_relationOP(RelationOPInput, RelationOp).

clauses
    convertStringTorelationOP(RelationOPInput) = RelationOp :-
        RelationOp = tryConvertStringTorelationOP(RelationOPInput)
        orelse
        serviceException::frontendError("Unknown Relation operator: ", RelationOPInput).

clauses
    convertRelationOPToString(Op) = String :-
        str_relationOP(String, Op).

class predicates
    str_relationOP : (string TimePartInput, relationOp) determ (i,o) procedure (o,i).
clauses
    str_relationOP("<", lt).
    str_relationOP("<=", le).
    str_relationOP("=", eq).
    str_relationOP("!=", ne) :-
        !.
    str_relationOP("<>", ne).
    str_relationOP(">=", ge).
    str_relationOP(">", gt).

%=====================================================================================================
% TimePartKind
%=====================================================================================================
clauses
    convertStringToTimepartKind(TimePartStr) = TimePartKind :-
        if str_TimePartKind(string::toLowerCase(TimePartStr), TimePartKind) then
        else
            serviceException::frontendError("Unknown Time part in relation Filter: ", TimePartStr)
        end if.

clauses
    convertTimepartKindToString(TimePartKind) = TimePartStr :-
        str_TimePartKind(TimePartStr, TimePartKind).

clauses
    str_TimePartKind("year", year).
    str_TimePartKind("yearfiscal", yearfiscal).
    str_TimePartKind("halfyear", halfyear).
    str_TimePartKind("halfyearfiscal", halfyearfiscal).
    str_TimePartKind("quarter", quarter).
    str_TimePartKind("quarterfiscal", quarterfiscal).
    str_TimePartKind("month", month).
    str_TimePartKind("week", week).
    str_TimePartKind("isoweek", isoweek).
    str_TimePartKind("dayofyear", dayofyear).
    str_TimePartKind("weekday", weekday).
    str_TimePartKind("day", day).
    str_TimePartKind("hour", hour).
    str_TimePartKind("minute", minute).
    str_TimePartKind("second", second).
    str_TimePartKind("millisecond", millisecond).

%=====================================================================================================
% Aggregation
%=====================================================================================================
clauses
    convertStringToAgregationSpec(AgregationString) = AgregationSpec :-
        if str_Aggregation(string::toLowerCase(AgregationString), AgregationSpec) then
        else
            serviceException::frontendError("Unknown Aggregation: ", AgregationString)
        end if.

clauses
    str_Aggregation("sum", aql::sum).
    str_Aggregation("sum distinct", aql::sum_distinct).
    str_Aggregation("min", aql::min).
    str_Aggregation("max", aql::max).
    str_Aggregation("avg", aql::avg).
    str_Aggregation("avg distinct", aql::avg_distinct).
    str_Aggregation("count", aql::count).
    str_Aggregation("count distinct", aql::count_distinct).
    str_Aggregation("count not null", aql::count_notnull).
    str_Aggregation("string_agg", aql::string_agg).
    str_Aggregation("limit", aql::limit).

%=====================================================================================================
%  AQL Value -  JSON Value
%=====================================================================================================
clauses
    convertJSONToAQLValue(ValASJSON) = Value :-
        if jsonValue_AQLValue(ValASJSON, Value) then
        else
            serviceException::frontendError("Wrong Value Type: ", ValASJSON)
        end if.

class predicates
    jsonValue_AQLValue : (json::jsonValue JSON, aql::value [out]) determ.
clauses
    jsonValue_AQLValue(json::r(R), Result) :-
        if math::fraction(R) = 0 and R < math::maximum_positive and R > math::minimum_negative then
            try
                Result = aql::i(math::round(R))
            catch _ do
                try
                    Result = aql::bigint(math::roundToInteger64(R))
                catch _ do
                    %
                    serviceException::frontendError("Invalid Value: ", R)
                end try
            end try
        else
            Result = aql::r(R)
        end if.
    jsonValue_AQLValue(json::s(S), Result) :-
        if iso8601::tryGetFromISO8601Time(S, _, _, _) then
            Result = aql::time(S)
        elseif iso8601::tryGetFromISO8601Date(S, _, _, _) then
            Result = aql::date(S)
        elseif DateTime = iso8601::tryGetFromISO8601DateTime(S) then
            Result = aql::datetime(DateTime)
        else
            Result = s(S)
        end if.
    jsonValue_AQLValue(json::f(), aql::b(false)).
    jsonValue_AQLValue(json::t(), aql::b(true)).
    jsonValue_AQLValue(json::n(), aql::null).
    jsonValue_AQLValue(json::a(JList), list(AList)) :-
        AList =
            [ A ||
                J in JList,
                jsonValue_AQLValue(J, A)
            ].

%=====================================================================================================
%  AQL Value -> JSON Value
%=====================================================================================================
clauses
    convertAQLValueToJSON(ValASAQL) = Value :-
        aqlValue_JSONValue(ValASAQL, Value).

class predicates
    aqlValue_JSONValue : (aql::value AQL, json::jsonValue [out]).
clauses
    aqlValue_JSONValue(aql::i(V), json::r(V)).
    aqlValue_JSONValue(aql::bigint(V), json::r(V)).
    aqlValue_JSONValue(aql::r(V), json::r(V)).
    aqlValue_JSONValue(aql::date(V), json::s(V)).
    aqlValue_JSONValue(aql::time(V), json::s(V)).
    aqlValue_JSONValue(aql::datetime(V), json::s(iso8601::formatAsISO8601DateTime(V))).
    aqlValue_JSONValue(aql::s(V), json::s(V)).
    aqlValue_JSONValue(aql::b(false), json::f()).
    aqlValue_JSONValue(aql::b(true), json::t()).
    aqlValue_JSONValue(aql::null, json::n()).
    aqlValue_JSONValue(list(AList), json::a(JList)) :-
        JList =
            [ J ||
                A in AList,
                aqlValue_JSONValue(A, J)
            ].

%=====================================================================================================
% General Expression conversion function
%=====================================================================================================
clauses
    convExpr(E, Func) = ConvertedExpr :-
        ConvertedExpr = Func(E),
        !.
    convExpr(attrRef(AR, AT), _) = attrRef(AR, AT).
    convExpr(value(Val), _) = value(Val).
    convExpr(parameter(ParmNo), _) = parameter(ParmNo).
    convExpr(colAlias(_), _) = _ :-
        serviceException::internalError().
    convExpr(function(Name, Expressions), Func) = function(Name, [ convExpr(E, Func) || E in Expressions ]).
    convExpr(aggregate(Kind, Expressions), Func) = aggregate(Kind, [ convExpr(E, Func) || E in Expressions ]).
    convExpr(timepart(E, Kind), Func) = timepart(convExpr(E, Func), Kind).
    convExpr(intervals(E, IntervalValues, ReturnValues), Func) = intervals(convExpr(E, Func), IntervalValues, ReturnValues).
    convExpr(regularNumberIntervals(E, IL, NV, P), Func) = regularNumberIntervals(convExpr(E, Func), IL, NV, P).
    convExpr(regularTimeIntervals(E, TPK, NP, ND, P), Func) = regularTimeIntervals(convExpr(E, Func), TPK, NP, ND, P).
    convExpr(calendarPeriods(E, TPK, P), Func) = calendarPeriods(convExpr(E, Func), TPK, P).
    convExpr(setTimeZoneForInnerOperations(E, TZS), Func) = setTimeZoneForInnerOperations(convExpr(E, Func), TZS).
    convExpr(setFirstWeekDayForInnerOperations(E, Val), Func) = setFirstWeekDayForInnerOperations(convExpr(E, Func), Val).
    convExpr(setFirstMonthOfFiscalYearForInnerOperations(E, Val), Func) = setFirstMonthOfFiscalYearForInnerOperations(convExpr(E, Func), Val).
    convExpr(periodFIlter(From, To, TimeParts, PeriodFilterControl, FromDate, ToDate), Func) =
        periodFilter(convExpr(From, Func), convExpr(To, Func), TimeParts, PeriodFilterControl, FromDate, ToDate).
    convExpr(relation(Left, Op, Right, DeepFiltering), Func) = relation(convExpr(Left, Func), OP, convExpr(Right, Func), DeepFiltering).
    convExpr(like(StrExpr, E, DeepFiltering), Func) = like(convExpr(StrExpr, Func), convExpr(E, Func), DeepFiltering).
    convExpr(isnull(E, DeepFiltering), Func) = isnull(convExpr(E, Func), DeepFiltering).
    convExpr(exists(E, DeepFiltering), Func) = exists(convExpr(E, Func), DeepFiltering).
    convExpr(in_(Left, Right, DeepFiltering), Func) = in_(convExpr(Left, Func), convExpr(Right, Func), DeepFiltering).
    convExpr(is_subnode_of(A, P, Val, DeepFiltering), Func) = is_subnode_of(convExpr(A, Func), convExpr(P, Func), convExpr(Val, Func), DeepFiltering).
    convExpr(and_(Expressions), Func) = and_([ convExpr(E, Func) || E in Expressions ]).
    convExpr(or_(Expressions), Func) = or_([ convExpr(E, Func) || E in Expressions ]).
    convExpr(if_then_else(C, E1, E2), Func) = if_then_else(convExpr(C, Func), convExpr(E1, Func), convExpr(E2, Func)).
    convExpr(not_(E), Func) = not_(convExpr(E, Func)).
    convExpr(aql::logicalExprWithReferencesOutsideDataSet(E, R), FUNC) = aql::logicalExprWithReferencesOutsideDataSet(convExpr(E, FUNC), R).
        % REVISIT:
    convExpr(over(Aggregation, PartitionByList, OrderByList, RowsRange), Func) =
        over(convExpr(Aggregation, Func), [ convExpr(Partition, Func) || Partition in PartitionByList ],
            [ convExpr(Order, Func) || Order in OrderByList ], convExpr(RowsRange, Func)).
    convExpr(asof(E, Timestamp), Func) = asof(convExpr(E, Func), convExpr(Timestamp, Func)).
    convExpr(all(E), Func) = all(convExpr(E, Func)).
    convExpr(containedin(E, FromDT, ToDT), Func) = containedin(convExpr(E, Func), convExpr(FromDT, Func), convExpr(ToDT, Func)).
    convExpr(aql::null, _) = aql::null.

%=====================================================================================================
% Check if given condition is fulfilled for an expression
%=====================================================================================================
clauses
    traverseExpr(E, Func) :-
        Func(E),
        !.
    traverseExpr(attrRef(_, _), _).
    traverseExpr(value(_), _).
    traverseExpr(parameter(_), _).
    traverseExpr(colAlias(_), _).
    traverseExpr(function(_, Expressions), Func) :-
        foreach E in Expressions do
            traverseExpr(E, Func)
        end foreach.
    traverseExpr(aggregate(_, Expressions), Func) :-
        foreach E in Expressions do
            traverseExpr(E, Func)
        end foreach.
    traverseExpr(timepart(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(intervals(E, _, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(regularNumberIntervals(E, _, _, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(regularTimeIntervals(E, _, _, _, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(calendarPeriods(E, _, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(setTimeZoneForInnerOperations(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(setFirstWeekDayForInnerOperations(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(setFirstMonthOfFiscalYearForInnerOperations(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(periodFIlter(From, To, _, _, _, _), Func) :-
        traverseExpr(From, Func),
        traverseExpr(To, Func).
    traverseExpr(relation(Left, _, Right, _), Func) :-
        traverseExpr(Left, Func),
        traverseExpr(Right, Func).
    traverseExpr(like(StrExpr, E, _), Func) :-
        traverseExpr(StrExpr, Func),
        traverseExpr(E, Func).
    traverseExpr(isnull(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(exists(E, _), Func) :-
        traverseExpr(E, Func).
    traverseExpr(in_(Left, Right, _), Func) :-
        traverseExpr(Left, Func),
        traverseExpr(Right, Func).
    traverseExpr(is_subnode_of(A, P, Val, _), Func) :-
        traverseExpr(A, Func),
        traverseExpr(P, Func),
        traverseExpr(Val, Func).
    traverseExpr(and_(Expressions), Func) :-
        foreach E in Expressions do
            traverseExpr(E, Func)
        end foreach.
    traverseExpr(or_(Expressions), Func) :-
        foreach E in Expressions do
            traverseExpr(E, Func)
        end foreach.
    traverseExpr(not_(E), Func) :-
        traverseExpr(E, Func).
    traverseExpr(if_then_else(C, E1, E2), Func) :-
        traverseExpr(C, Func),
        traverseExpr(E1, Func),
        traverseExpr(E2, Func).
    traverseExpr(aql::null, _).
    traverseExpr(aql::logicalExprWithReferencesOutsideDataSet(E, _), Func) :-
        traverseExpr(E, Func).
        % REVISIT: TODO:
    traverseExpr(aql::over(_Aggregation, _PartitionBy, _OrderBy, _RowsRange), _).
    traverseExpr(aql::asof(_E, _TimeStamp1), _).
    traverseExpr(aql::all(_E), _).
    traverseExpr(aql::containedin(_E, _, _), _).

%=====================================================================================================
% gen Param Type Map From Param Value Map
%=====================================================================================================
clauses
    genParamTypeMapFromParamValueMap(ParamValueMap) = ParamTypeMap :-
        ParamTypeMap = mapM_redBlack::new(),
        foreach tuple(ParamNo, Value) in ParamValueMap do
            ParamTypeMap:set(ParamNo, calcAQLValueType(Value))
        end foreach.

%=====================================================================================================
% gen Param Type Map From List
%=====================================================================================================
clauses
    createParamTypeMapFromList(ParamTypeList) = ParamTypeMap :-
        ParamTypeMap = mapM_redBlack::new(),
        foreach tuple(ParamNo, Type) in ParamTypeList do
            ParamTypeMap:set(ParamNo, Type)
        end foreach.

%=====================================================================================================
%  Convert Filter (Expression) with constant Values to Filter with Parameters instead
%
%2DO: Talk with Frontend Team about Parameterized SQL from Frontend
% Frontend should instead pass in proper values from Global FIlters in a Parameter List, and refer to Parm No
%
%2DO: We should be able to handle Lists as Parameters
%  Declare @list NVARCHAR(MAX) = 'Denmark,Belgium,Greece,United Kingdom'
%  SELECT value FROM STRING_SPLIT(@list, ',')
%=====================================================================================================
clauses
    convertFilterWithConstantValuesToFilterWithParmReferences(Filter, ContinousScroll, Parametrize, ParamValueMap, ParamInitNo) = Result :-
        if Parametrize = doParametrize then
            ParamCounter = varM_integer::new(ParamInitNo),
            FilterWithParmReferences = convertFilterWithConstantValuesToFilterWithParmReferences1(Filter, ParamValueMap, ParamCounter),
            if ContinousScroll = continousScrollSpec(value(OffSet), Fetch) then
                NewParamNo = ParamCounter:inc(),
                ParamValueMap:set(NewParamNo, OffSet),
                ContinousScrollWithParmReference = continousScrollSpec(parameter(NewParamNo), Fetch)
            else
                ContinousScrollWithParmReference = ContinousScroll
            end if,
            Result = tuple(FilterWithParmReferences, ContinousScrollWithParmReference)
        else
            Result = tuple(Filter, ContinousScroll)
        end if.

class predicates
    convertFilterWithConstantValuesToFilterWithParmReferences1 : (expression FilterWithConstantValues, mapM{integer, aql::value}, varM_integer)
        -> expression FilterWithParmReferences.
clauses
    convertFilterWithConstantValuesToFilterWithParmReferences1(Filter, ParamValueMap, IntegerCounter) =
        convExpr(Filter,
            { (EXPR) = Result :-
                % HACK to support Simulation for PDC Aviation
                % If the SimID is parameterized; then the SQL will be cached
                if EXPR = relation(attrRef(["simulation", "simid"], getLinkedValue), eq, value(_), _) then
                    Result = EXPR
                elseif EXPR = value(aql::null) then
                    Result = EXPR
                elseif EXPR = relation(Expr1, eq, value(aql::null), DeepFilter) then
                    ConvExpr1 = convertFilterWithConstantValuesToFilterWithParmReferences1(Expr1, ParamValueMap, IntegerCounter),
                    Result = relation(ConvExpr1, eq, value(aql::null), DeepFilter)
                elseif EXPR = relation(Expr1, ne, value(aql::null), DeepFilter) then
                    ConvExpr1 = convertFilterWithConstantValuesToFilterWithParmReferences1(Expr1, ParamValueMap, IntegerCounter),
                    Result = relation(ConvExpr1, ne, value(aql::null), DeepFilter)
                elseif EXPR = relation(value(aql::null), eq, Expr1, DeepFilter) then
                    ConvExpr1 = convertFilterWithConstantValuesToFilterWithParmReferences1(Expr1, ParamValueMap, IntegerCounter),
                    Result = relation(value(aql::null), eq, ConvExpr1, DeepFilter)
                elseif EXPR = relation(value(aql::null), eq, Expr1, DeepFilter) then
                    ConvExpr1 = convertFilterWithConstantValuesToFilterWithParmReferences1(Expr1, ParamValueMap, IntegerCounter),
                    Result = relation(value(aql::null), ne, ConvExpr1, DeepFilter)
                elseif EXPR = like(value(S), Expr1, DeepFilter) then
                    NewParamNo = IntegerCounter:inc(),
                    ParamValueMap:set(NewParamNo, S),
                    Result = like(parameter(NewParamNo), Expr1, DeepFilter)
                elseif EXPR = in_(Expr1, value(aql::list([V])), DeepFilter) then
                    ConvExpr1 = convertFilterWithConstantValuesToFilterWithParmReferences1(Expr1, ParamValueMap, IntegerCounter),
                    Result = in_(ConvExpr1, value(aql::list([V])), DeepFilter)
                elseif EXPR = value(Val) and not(Val = list(_)) then
                    if tuple(ParamNo, Val) in ParamValueMap:asList then
                        Result = parameter(ParamNo)
                    else
                        NewParamNo = IntegerCounter:inc(),
                        ParamValueMap:set(NewParamNo, Val),
                        Result = parameter(NewParamNo)
                    end if
                elseif EXPR = value(Val) and Val = list([Val1]) then
                    if tuple(ParamNo, Val1) in ParamValueMap:asList then
                        Result = parameter(ParamNo)
                    else
                        NewParamNo = IntegerCounter:inc(),
                        ParamValueMap:set(NewParamNo, Val1),
                        Result = parameter(NewParamNo)
                    end if
                else
                    fail
                end if
            }).

%=====================================================================================================
% Small utility Predicate
%=====================================================================================================
clauses
    tryDropLastListElem([E, _]) = [E] :-
        !.
    tryDropLastListElem([E | Rest]) = [E | tryDropLastListElem(Rest)].

clauses
    dropLastListElem(L) = Result :-
        if Result = tryDropLastListElem(L) then
        else
            serviceException::internalError()
        end if.

%=====================================================================================================
% Filter expression reduce
%=====================================================================================================
clauses
    reduce(aql::not_(E)) = aql::not_(reduce(E)) :-
        !.
    reduce(aql::and_(L)) = Result :-
        !,
        L1 =
            [ E2 ||
                E in L,
                E1 = reduce(E),
                if E1 = aql::and_(LL) then
                    E21 in LL,
                    E2 = reduce(E21)
                else
                    E2 = E1
                end if,
                E2 >< aql::null
            ],
        L2 = list::removeDuplicates(L1),
        Result = if L2 = [] then aql::null elseif L2 = [C] then C else aql::and_(L2) end if.
    reduce(aql::or_(L)) = Result :-
        !,
        L1 =
            [ E2 ||
                E in L,
                E1 = reduce(E),
                if E1 = aql::or_(LL) then
                    E21 in LL,
                    E2 = reduce(E21)
                else
                    E2 = E1
                end if
            ],
        L2 = list::removeDuplicates(L1),
        Result = if L2 = [] then aql::null elseif L2 = [C] then C else aql::or_(L2) end if.
    reduce(aql::logicalExprWithReferencesOutsideDataSet(E, [])) = E :-
        !.
    reduce(aql::logicalExprWithReferencesOutsideDataSet(E, L)) = logicalExprWithReferencesOutsideDataSet(reduce(E), L) :-
        !.
    reduce(X) = X.
%=====================================================================================================
% Small utility predicates for handling of Attribute Refferences Paths
%=====================================================================================================

clauses
    dropLastAttributeNameFromPath([]) = _ :-
        serviceException::internalError().
    dropLastAttributeNameFromPath([_]) = _ :-
        serviceException::internalError().
    dropLastAttributeNameFromPath([Entity, _LastAttributeName]) = [Entity] :-
        !.
    dropLastAttributeNameFromPath([Entity | Rest]) = [Entity | dropLastAttributeNameFromPath(Rest)].

clauses
    getEntityRefFromPath(Path) = EntityRef :-
        EntityRef =
            tryGetEntityRefFromPath(Path)
                otherwise serviceException::userError("Attribute reference missing (probably in filter). Check configuration.").

    tryGetEntityRefFromPath([Entity]) = [Entity] :-
        !.
    tryGetEntityRefFromPath([E | Path]) = dropLastAttributeNameFromPath([E | Path]).

clauses
    tryGetAttributeNameFromPath(AttributeRef) = LastAttributeName :-
        [_, _ | _] = AttributeRef,
        LastAttributeName = list::tryGetLast(AttributeRef).

clauses
    getAttributeNameFromPath(AttributeRef) = tryGetAttributeNameFromPath(AttributeRef) otherwise serviceException::internalError().

%=====================================================================================================
% Substitute @UserID in data permission filter
%=====================================================================================================
clauses
    substituteUserID(and_(List), U) =
            and_(
                [ ENew ||
                    E in List,
                    ENew = substituteUserID(E, U)
                ]) :-
        !.
    substituteUserID(or_(List), U) =
            or_(
                [ ENew ||
                    E in List,
                    ENew = substituteUserID(E, U)
                ]) :-
        !.
    substituteUserID(value(s("@UserID")), _) = parameter(0) :-
        !.
    substituteUserID(value(list(Values)), UserID) =
            value(
                list(
                    [ VNew ||
                        V in Values,
                        VNew = if V = s("@UserID") then i(UserID) else V end if
                    ])) :-
        !.
    substituteUserID(value(V), _) = value(V) :-
        !.
    substituteUserID(function(Name, Parms), U) =
            function(Name,
                [ NewParam ||
                    Param in Parms,
                    NewParam = substituteUserID(Param, U)
                ]) :-
        !.
    substituteUserID(aggregate(A, Parms), U) =
            aggregate(A,
                [ NewParam ||
                    Param in Parms,
                    NewParam = substituteUserID(Param, U)
                ]) :-
        !.
    substituteUserID(relation(Left, RelationOp, Right, DeepFiltering), U) =
            relation(substituteUserID(Left, U), RelationOp, substituteUserID(Right, U), DeepFiltering) :-
        !.
    substituteUserID(in_(Left, Right, DeepFiltering), U) = in_(substituteUserID(Left, U), substituteUserID(Right, U), DeepFiltering) :-
        !.
    substituteUserID(is_subnode_of(Attribute, ParentAttribute, Value, DeepFiltering), U) =
            is_subnode_of(substituteUserID(Attribute, U), substituteUserID(ParentAttribute, U), substituteUserID(Value, U), DeepFiltering) :-
        !.
    substituteUserID(not_(E), U) = not_(substituteUserID(E, U)) :-
        !.
    substituteUserID(logicalExprWithReferencesOutsideDataSet(E, ReferencesOutsideDataSet), U) =
            logicalExprWithReferencesOutsideDataSet(substituteUserID(E, U), ReferencesOutsideDataSet) :-
        !.
    substituteUserID(like(String, E, DeepFiltering), U) = like(String, substituteUserID(E, U), DeepFiltering) :-
        !.

    substituteUserID(X, _) = X.

%=====================================================================================================
% Parameters declarations for MS/Oracle SQL
%=====================================================================================================
clauses
    constructParamDeclarationOracle(_Str, V, SValue, ParamNo) = Declaration :-
        (V = aql::i(_) or V = aql::bigint(_) or V = aql::r(_)),
        !,
        Declaration = string::format("var Param%0.2d NUMBER;\nexec :Param%0.2d := %s;\n", ParamNo, ParamNo, SValue).

    constructParamDeclarationOracle(_Str, aql::s(_), SValue, ParamNo) = Declaration :-
        !,
        Declaration = string::format("var Param%0.2d varchar2(32767);\nexec :Param%0.2d := %s;\n\n", ParamNo, ParamNo, SValue).

    constructParamDeclarationOracle(_Str, aql::b(V), _SValue, ParamNo) = Declaration :-
        !,
        BoolStr = if V = true then "1" else "0" end if,
        Declaration = string::format("var Param%0.2d NUMBER;\nexec :Param%0.2d := %s;\n", ParamNo, ParamNo, BoolStr).

    constructParamDeclarationOracle(Str, aql::datetime(_), SValue, ParamNo) = Declaration :-
        !,
        ParamNoStr = string::format(":Param%0.2d", ParamNo),
        Declaration = string::format("var Param%0.2d varchar2(1024);\nexec %s := '%s';\n", ParamNo, ParamNoStr, SValue),
        Str:value := string::replaceAll(Str:value, ParamNoStr, string::format("to_timestamp(%s, 'YYYY-MM-DD hh24:mi:ss.FF')", ParamNoStr)).

    constructParamDeclarationOracle(Str, aql::date(_), SValue, ParamNo) = Declaration :-
        !,
        ParamNoStr = string::format(":Param%0.2d", ParamNo),
        Declaration = string::format("var Param%0.2d varchar2(1024);\nexec %s := '%s';\n", ParamNo, ParamNoStr, SValue),
        Str:value := string::replaceAll(Str:value, ParamNoStr, string::format("to_date(%s, 'YYYY-MM-DD')", ParamNoStr)).

    constructParamDeclarationOracle(Str, aql::time(_), SValue, ParamNo) = Declaration :-
        !,
        ParamNoStr = string::format(":Param%0.2d", ParamNo),
        Declaration = string::format("var Param%0.2d varchar2(1024);\nexec %s := '%s';\n", ParamNo, ParamNoStr, SValue),
        Str:value := string::replaceAll(Str:value, ParamNoStr, string::format("to_char(%s,'hh24:mi:ss')", ParamNoStr)).

    constructParamDeclarationOracle(_Str, _, _, _) = "".

clauses
    constructParamDeclarationMS(Str, V, SValue) = "" :-
        (V = aql::datetime(_) or V = aql::date(_) or V = aql::time(_)),
        !,
        ParamStr = string::concat("'", SValue, "'"),
        Str:value := string::replaceFirst(Str:value, "?", ParamStr).

    constructParamDeclarationMS(Str, aql::b(V), _SValue) = "" :-
        !,
        ParamStr = if V = true then "1" else "0" end if,
        Str:value := string::replaceFirst(Str:value, "?", ParamStr).

    constructParamDeclarationMS(Str, _, ParamStr) = "" :-
        Str:value := string::replaceFirst(Str:value, "?", ParamStr).

%=====================================================================================================
% Convert list of int/str/etc. to string and helpers (for parametrizing of <list> in the 'IN <List>' expression)
%=====================================================================================================
clauses
    tryConvertAQLListToString(aql::list(L)) = S :-
        LL =
            [ X ||
                Elem in L,
                X = tryConvertAQLToStr(Elem)
            ],
        % convertAQLToStr fails for the types it cannot represent, and the comprehension skips those
        % rather than rejecting them, so all-or-nothing is the only way to keep the list intact.
        list::length(LL) = list::length(L),
        !,
        SList = string::concatWithDelimiter(LL, ","),
        S = string::concat("[", SList, "]").

class predicates
    tryConvertAQLToStr : (aql::value V) -> string S determ.
clauses
    tryConvertAQLToStr(aql::null) = _ :-
        !,
        fail.
    tryConvertAQLToStr(aql::b(_)) = _ :-
        !,
        fail.
    tryConvertAQLToStr(aql::list(_)) = _ :-
        !,
        fail.
    tryConvertAQLToStr(aql::s(V)) = string::concat("\"", string::replaceAll(V, "\"", "\\\""), "\"") :-
        !.
    tryConvertAQLToStr(aql::date(V)) = string::concat("\"", V, "\"") :-
        !.
    tryConvertAQLToStr(aql::time(V)) = string::concat("\"", V, "\"") :-
        !.
        % Do not parametrize list of datetime (it is extremely rare)
    tryConvertAQLToStr(aql::datetime(_)) = _ :-
        !,
        fail.
    tryConvertAQLToStr(V) = aqlPrettyPrint::getStrFromValue(V).

end implement aqlTools
