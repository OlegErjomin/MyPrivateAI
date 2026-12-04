% Copyright PDC

namespace wwPlatform

implement parseInput
    open core, aql, attribute, json, math, aqlTools, iso8601

constants
    defaultFirstDayInWeek = 7.
    defaultFirstMonthInFiscalYear = 1.

%=====================================================================================================
% Retrieve the AQL query from the frontend input arguments
% Here we retrieve the parameters needed for generating the SQL Query
%=====================================================================================================
clauses
    getAQLQueryInput(ArgMap, ParametrizeSQL, DataSourceID, ColSpecs, QueryRootEntity, Filter, Limit, Distinct, SpecialMainGroupHandling,
            NullHandling, ContinousScrollSpec, QueryTimeZone, QueryFirstDayInWeek, QueryFirstMonthOfFiscalYear, ParamValueMap, ReturnSQLStatement,
            MinCacheTime, MaxCacheAgeInSeconds, SqlTimeOut, MaxNumberOfRecords, NoLock) :-
        DataSourceID = ArgMap:get_integer("dataSourceID"),
        ParamValueMap = mapM_redBlack::new(),
        ParamCounter = varM_integer::new(),
        ColSpecs = getColSpecs(ArgMap, some(tuple(ParamValueMap, ParamCounter, ParametrizeSQL))),
        QueryRootEntity = ArgMap:get_string_optional("queryRootEntity"),
        FilterWithConstantValues = getFilter(ArgMap, some(tuple(ParamValueMap, ParamCounter, ParametrizeSQL))),
        Limit = ArgMap:get_integer_default("limit", 0),
        Distinct = ArgMap:get_boolean_default("distinct", false),
        SpecialMainGroupHandling = ArgMap:get_boolean_default("specialMainGroupHandling", false),
        NullHandling = getNULLHandlingSpec(ArgMap),
        ContinousScrollSpecWithValues = getContinousScrollSpec(ArgMap, ColSpecs, Limit),
        QueryTimeZone = getTimeZone(ArgMap),
        QueryFirstDayInWeek = getFirstDayOfWeek(ArgMap),
        QueryFirstMonthOfFiscalYear = getFirstMonthOfFiscalYear(ArgMap),
        ReturnSQLStatement = ArgMap:get_boolean_default("returnSQL", false),
        MaxCacheAgeInSeconds = ArgMap:get_integer_default("maxCacheAge", 10),
        MinCacheTime = ArgMap:get_integer_default("minCacheTime", 3),
        SqlTimeOut = ArgMap:get_integer_default("sqlTimeOut", 60),
        MaxNumberOfRecords = ArgMap:get_integer_default("maxNumberOfRecords", 1000),
        NoLock = ArgMap:get_boolean_default("nolock", false),
        tuple(Filter, ContinousScrollSpec) =
            convertFilterWithConstantValuesToFilterWithParmReferences(FilterWithConstantValues, ContinousScrollSpecWithValues, ParametrizeSQL,
                ParamValueMap, ParamCounter:value).

%=====================================================================================================
% getFilterForGetEditValueSet
%=====================================================================================================
clauses
    getFilterForGetEditValueSet(ArgMap, ParametrizeSQL) = tuple(Filter, ParamValueMap) :-
        FilterWithConstantValues = getFilter(ArgMap),
        ParamValueMap = mapM_redBlack::new(),
        tuple(Filter, _) =
            convertFilterWithConstantValuesToFilterWithParmReferences(FilterWithConstantValues, aql::none, ParametrizeSQL, ParamValueMap, 0).

%=====================================================================================================
% Collect Colspecs and combination of Attribute References and Grouping Specs
%=====================================================================================================
class predicates
    getColSpecs : (jsonObject ArgMap, forParametrizing ExParams = core::none) -> colspec*.
clauses
    getColSpecs(ArgMap, ExParams) = list::sort(list::append(AttribRefs, GroupSpecs)) :-
        IntegerCollumnCounter = varM_integer::new(1000),
        GroupSpecs = parseInput::getGroupSpecs(ArgMap, IntegerCollumnCounter, ExParams),
        AttribRefs = parseInput::getAttribRefs(ArgMap, IntegerCollumnCounter, ExParams).

%=====================================================================================================
% Convert ArgMap structure to a list of attribute references
% Example:
%        "attrib_refs":[
%        {"attrib":["message","issue","title"]},
%        {"attrib":["message","product"]},
%        {"attrib":["message","time"],"agregate":"count"}
%        ],
%=====================================================================================================
class predicates
    getAttribRefs : (jsonObject ArgMap, varM_integer IntegerCollumnCounter, forParametrizing ExParams = core::none) -> aql::colspec*.
clauses
    getAttribRefs(ArgMap, IntegerCollumnCounter, ExParams) =
        if JSONAttribRefs = ArgMap:tryGet_array("attrib_refs") then
            [ col(ColNo, Expression, Aggregation, Sorting) ||
                JSONAttribRefValueElem in JSONAttribRefs,
                ColNo = IntegerCollumnCounter:inc(),
                JSONAttribRefElem = getJSONObject(JSONAttribRefValueElem, "attrib_refs"),
                Aggregation = getAggregateSpec(JSONAttribRefElem),
                Sorting = getSortSpec(JSONAttribRefElem),
                Expression = getColExpression(JSONAttribRefElem, ExParams)
            ]
        else
            []
        end if.

%=====================================================================================================
% Example:
%             "group_attribs":[{"attrib":["message","time"],"datetimeformat":"dddd"}]
%=====================================================================================================
class predicates
    getGroupSpecs : (jsonObject ArgMap, varM_integer IntegerCollumnCounter, forParametrizing ExParams = core::none) -> aql::colspec*.
clauses
    getGroupSpecs(ArgMap, IntegerCollumnCounter, ExParams) =
        if JSONGroupSpecList = ArgMap:tryGet_array("group_attribs") then
            [ col(ColNo, Expression, aql::group, Sorting) ||
                JSONAttribRefValueElem in JSONGroupSpecList,
                ColNo = IntegerCollumnCounter:inc(),
                JSONAttribRefElem = getJSONObject(JSONAttribRefValueElem, "group_attribs"),
                Sorting = getSortSpec(JSONAttribRefElem),
                Expression = getColExpression(JSONAttribRefElem, ExParams)
            ]
        else
            []
        end if.

%=====================================================================================================
% Get expressions from outher AQL
%=====================================================================================================
class predicates
    getColExpression : (jsonObject ArgMap, forParametrizing ExParams) -> aql::expression.
clauses
    getColExpression(ArgMap, ExParams) = Expression :-
        Expr1 = getAttribRefORExpression(ArgMap, ExParams),
        Expr2 = getIntervals(ArgMap, Expr1),
        Expression = getTimePartExpr(ArgMap, Expr2).

%=====================================================================================================
% We either get Atribute reference - OR Expression, like:
%      {
%        "attrib": ["issue","countmess"],
%        "agregate": "sum"
%      },
%      {
%        "syntaxTree": {
%          "binop": {
%            "left": {
% And then we also retrieve Intervals and TZSpec
%=====================================================================================================
class predicates
    getAttribRefORExpression : (jsonObject ArgMap, forParametrizing ExParams = core::none) -> aql::expression.
clauses
    getAttribRefORExpression(ArgMap, ExParams) = Expression :-
        if ExprObject = ArgMap:tryGet_object("syntaxTree") then
            Expression = getExpressionFromSyntaxTree(ExprObject, ExParams)
        elseif AttributeList = ArgMap:tryGet_array("attrib") then
            AttributeAccessKind = getAttributeAccessType(ArgMap),
            Expression = attrRef(getAttributeListFromArray(AttributeList), AttributeAccessKind)
        else
            serviceException::frontendError("Wrong value in attribute list: ", ArgMap)
        end if.

%=====================================================================================================
% getTimePart (As Expression)
% Example:
%        "timePart": "quarterFiscal",
%        "firstWeekDay": 1,
%        "timePeriodStartMonth": 5
% 2DO: Frontend should Pass TZ in the TimePart function call
%=====================================================================================================
class predicates
    getTimePartExpr : (jsonObject ArgMap, expression InnerExpression) -> expression.
clauses
    getTimePartExpr(ArgMap, InnerExpression) = Expression :-
        if TimePartString = ArgMap:tryGet_string("timePart") then
            TimePartKind = convertStringToTimepartKind(TimePartString),
            FirstDayInWeek = getFirstDayOfWeek(ArgMap),
            FirstMonthOfFiscalYear = getFirstMonthOfFiscalYear(ArgMap),
            Expression =
                setFirstMonthOfFiscalYearForInnerOperations(
                    setFirstWeekDayForInnerOperations(timepart(InnerExpression, TimePartKind), FirstDayInWeek), FirstMonthOfFiscalYear)
        else
            Expression = InnerExpression
        end if.

%=====================================================================================================
% Example:
%        "syntaxTree": {
%          "binop": {
%            "left": {
%              "attr": [
%                "issue",
%                "countmess"
%              ]
%            },
%            "op": "+",
%            "right": {
%              "number": 1
%            }
%          }
%        }
%=====================================================================================================
clauses
    getExpressionFromSyntaxTree(ArgMap, ExParams) = Expression :-
        if Number = ArgMap:tryGet_real("number") then
            %REVISIT: Expression = getValueOrParameter(ExParams, aql::i(Number))
            Expression = if Int = math::isInteger(Number) then value(aql::i(Int)) else value(aql::r(Number)) end if
        elseif Str = ArgMap:tryGet_string("str") then
            Expression = value(aql::s(Str))
        elseif Str = ArgMap:tryGet_string("strlist") then
            Expression = value(aql::s(Str))
        elseif Time = ArgMap:tryGet_string("time") then
            Expression = value(aql::time(Time))
        elseif Date = ArgMap:tryGet_string("date") then
            Expression = value(aql::date(Date))
        elseif AsString = ArgMap:tryGet_string("datetime") and DateTime = tryGetFromISO8601DateTime(AsString) then
            Expression = value(aql::datetime(DateTime))
        elseif Bool = ArgMap:tryGet_boolean("bool") then
            Expression = value(aql::b(Bool))
            %2DO: We should call the object 'attrib' like in other locations...
        elseif JSONAttributeReferenceList = ArgMap:tryGet_array("attr") then
            AttributeList = getAttributeListFromArray(JSONAttributeReferenceList),
            Expression = aql::attrRef(AttributeList, aql::getLinkedValue)
        elseif O = ArgMap:tryGet_object("in") then
            OExpr = O:get_object("exprValue"),
            LeftExpression = getExpressionFromSyntaxTree(OExpr, ExParams),
            JSONValueList = O:get_array("valList"),
            ValueSet = list(getValueList(JSONValueList)),
            RightExpression = getInExpression(ValueSet, ExParams),
            Expression = aql::in_(LeftExpression, RightExpression, true)
        elseif O = ArgMap:tryGet_object("issubnodeof") then
            if AttributeAttr = O:tryGet_array("attr") and ParentObj = O:tryGet_object("parent") and ParentAttr = ParentObj:tryGet_array("attr") and
                JSONValueList = O:tryGet_array("valList")
            then
                Attribute = getAttributeListFromArray(AttributeAttr),
                Parent = getAttributeListFromArray(ParentAttr),
                ValueList = getValueList(JSONValueList),
                Expression = aql::is_subnode_of(attrRef(Attribute, getKey), attrRef(Parent, getKey), aql::value(list(ValueList)), true)
            else
                serviceException::frontendError("Either attrib or attribParent properties are missing in is_subnode_of")
            end if
        elseif BinOp = ArgMap:tryGet_object("binop") then
            LeftObject = BinOp:get_object("left"),
            LeftExpr = getExpressionFromSyntaxTree(LeftObject, ExParams),
            RightObject = BinOp:get_object("right"),
            RightExpr = getExpressionFromSyntaxTree(RightObject, ExParams),
            OpStr = BinOp:get_string("op"),
            Expression = function(OpStr, [LeftExpr, RightExpr])
        elseif BinOp = ArgMap:tryGet_object("andop") then
            LeftObject = BinOp:get_object("left"),
            LeftExpr = getExpressionFromSyntaxTree(LeftObject, ExParams),
            RightObject = BinOp:get_object("right"),
            RightExpr = getExpressionFromSyntaxTree(RightObject, ExParams),
            OpStr = BinOp:get_string("op"),
            Expression = and_([LeftExpr, RightExpr])
        elseif Func = ArgMap:tryGet_Object("func") then
            FuncName = Func:get_string("name"),
            FunctionName = string::toLowerCase(FuncName),
            Params = Func:get_array("params"),
            Parameters =
                [ E ||
                    json::o(Param) in Params,
                    E = getExpressionFromSyntaxTree(Param, ExParams)
                ],
            if str_Aggregation(FunctionName, AggregationKind) then
                if AggregationKind = aql::count and Parameters = [function("distinct", SubParms)] then
                    Expression = aggregate(aql::count_distinct, SubParms)
                elseif AggregationKind in [aql::min, aql::max] and list::length(Parameters) = 2 then
                    Expression = function(FunctionName, Parameters)
                else
                    Expression = aggregate(AggregationKind, Parameters)
                end if
            elseif FunctionName = "=" and Parameters = [_, value(list(L))] and list::length(L) > 1 then
                Expression = function("inforvariables", Parameters)
            elseif RelationOP = tryConvertStringToRelationOP(FunctionName) and Parameters = [P1, P2] then
                DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
                Expression = relation(P1, RelationOp, P2, DeepFiltering)
            elseif FunctionName = "exists" and Parameters = [E] then
                Expression = exists(E, true)
            elseif FunctionName = "isnull" and Parameters = [E] then
                Expression = isnull(E, true)
            elseif FunctionName = "or" and Parameters = [P1, P2] then
                Expression = or_([P1, P2])
            elseif FunctionName = "and" and Parameters = [P1, P2] then
                Expression = and_([P1, P2])
            elseif FunctionName = "not" and Parameters = [E] then
                Expression = not_(E)
            elseif FunctionName = "iif" and Parameters = [C, E1, E2] then
                Expression = if_then_else(C, E1, E2)
            elseif FunctionName = "ifthenelseendif" then
                % OBSOLETE
                Expression = getIfThenElse(list::reverse(Parameters))
            elseif tuple(FuncArg, TimePartKind) = isTimePartExpression(function(FunctionName, Parameters)) then
                Expression = timepart(FuncArg, TimePartKind)
            elseif FunctionName = "settzforinneroperations" and Parameters = [E, value(aql::s(TZ))] then
                Expression = setTimeZoneForInnerOperations(E, TZ)
            elseif FunctionName = "setfirstweekdayforinneroperations" and Parameters = [E, Val] then
                FirstWeekDay =
                    if Val = value(aql::i(FD)) then FD elseif Val = value(aql::r(FD1)) then math::floor(FD1) else defaultFirstDayInWeek end if,
                Expression = setFirstWeekDayForInnerOperations(E, FirstWeekDay)
            elseif FunctionName = "setfirstmonthoffiscalyearforinneroperations" and Parameters = [E, Val] then
                FirstMonthOfFiscalYear =
                    if Val = value(aql::i(FM)) then FM elseif Val = value(aql::r(FM1)) then math::floor(FM1) else defaultFirstMonthInFiscalYear end if,
                Expression = setFirstMonthOfFiscalYearForInnerOperations(E, FirstMonthOfFiscalYear)
            else
                Expression = function(FunctionName, Parameters)
            end if
        elseif IfThenElse = ArgMap:tryGet_object("if_then_else") then
            ObjC = IfThenElse:get_object("condition"),
            C = getExpressionFromSyntaxTree(ObjC, ExParams),
            ObjE1 = IfThenElse:get_object("then"),
            E1 = getExpressionFromSyntaxTree(ObjE1, ExParams),
            E2 = if ObjE2 = IfThenElse:tryGet_object("else") then getExpressionFromSyntaxTree(ObjE2, ExParams) else aql::null end if,
            Expression = if_then_else(C, E1, E2)
        elseif JSONValue = ArgMap:tryGet("var") then
            if JSONValue = json::s("'@UserID'") then
                Expression = aql::parameter(0)
            elseif ExParams = some(tuple(ParamValueMap, ParamCounter, Parametrize)) and Parametrize = doParametrize and
                (JSONValue = a([V]) or JSONValue = V)
            then
                AQLValue = convertJSONToAQLValue(V),
                if AQLValue = list(L) then
                    Expression = value(AQLValue)
                elseif tuple(ParamNo, AQLValue) in ParamValueMap:asList then
                    Expression = parameter(ParamNo)
                else
                    ParamCounter:inc(),
                    Expression = parameter(ParamCounter:value),
                    ParamValueMap:set(ParamCounter:value, AQLValue)
                end if
            else
                Expression = value(convertJSONToAQLValue(JSONValue))
            end if
        elseif Over = ArgMap:tryGet_object("over") then
            FuncName = Over:get_string("aggrFunc"),
            % Security: the function name is concatenated directly into the generated SQL
            % (genSQL::genSQLExprFunction) and expressions nested in 'over' are not
            % type-checked (genSQL::calcExprType), so the name must be a plain identifier.
            FuncNameBadChars =
                [ 1 ||
                    Ch in string::toCharList(string::toLowerCase(FuncName)),
                    not(
                        Ch in
                            [
                                'a',
                                'b',
                                'c',
                                'd',
                                'e',
                                'f',
                                'g',
                                'h',
                                'i',
                                'j',
                                'k',
                                'l',
                                'm',
                                'n',
                                'o',
                                'p',
                                'q',
                                'r',
                                's',
                                't',
                                'u',
                                'v',
                                'w',
                                'x',
                                'y',
                                'z',
                                '0',
                                '1',
                                '2',
                                '3',
                                '4',
                                '5',
                                '6',
                                '7',
                                '8',
                                '9',
                                '_',
                                '.'
                            ])
                ],
            if FuncName = "" or FuncNameBadChars <> [] then
                exception::raise_definiteUser(string::format("Invalid aggregate function name in 'over': '%'", FuncName))
            end if,
            FuncParams =
                if AggregateAttr = Over:tryGet_object("aggregation") then [getExpressionFromSyntaxTree(AggregateAttr, ExParams)] else [] end if,
            FunctionExpr = function(FuncName, FuncParams),
            PartitionByExprList = varM{expression*}::new([]),
            if PartitionByObj = Over:tryGet_object("partitionBy") then
                PartitionByArray = PartitionByObj:get_array("explist"),
                foreach o(PartitionElem) in PartitionByArray do
                    PartitionExpr = getExpressionFromSyntaxTree(PartitionElem, ExParams),
                    PartitionByExprList:value := [PartitionExpr | PartitionByExprList:value]
                end foreach
            end if,
            OrderByExprList = varM{expression*}::new([]),
            if OrderByObj = Over:tryGet_object("orderBy") then
                OrderByArray = OrderByObj:get_array("explist"),
                foreach o(OrderElem) in OrderByArray do
                    OrderExpr = getExpressionFromSyntaxTree(OrderElem, ExParams),
                    OrderByExprList:value := [OrderExpr | OrderByExprList:value]
                end foreach
            end if,
            RowsRange =
                if RowsRangeObj = Over:tryGet_object("rowRange") then
                    getExpressionFromSyntaxTree(RowsRangeObj, ExParams)
                else
                    value(aql::s(""))
                end if,
            Expression = over(FunctionExpr, list::reverse(PartitionByExprList:value), list::reverse(OrderByExprList:value), RowsRange)
        elseif AsOfObj = ArgMap:tryGet_object("asof") and Left = getExpressionFromSyntaxTree(AsOfObj, ExParams) and
            Right = getExpressionFromSyntaxTree(AsOfObj:tryGet_object("dt"), ExParams)
        then
            Expression = asof(Left, Right)
        elseif AllObj = ArgMap:tryGet_object("all") and Left = getExpressionFromSyntaxTree(AllObj, ExParams) then
            Expression = all(Left)
        elseif ContainedInObj = ArgMap:tryGet_object("containedin") and Left = getExpressionFromSyntaxTree(ContainedInObj, ExParams) and
            From = getExpressionFromSyntaxTree(ContainedInObj:tryGet_object("fromdt"), ExParams) and
            To = getExpressionFromSyntaxTree(ContainedInObj:tryGet_object("todt"), ExParams)
        then
            Expression = containedin(Left, From, To)
        elseif ArgMap:isEmpty() then
            Expression = aql::null
        else
            serviceException::frontendError("Error in Parsing Expression")
        end if.

/* REVISIT:
class predicates
    getValueOrParameter : (forParametrizing ExParams, aql::value AQLValue) -> expression Expression.
clauses
    getValueOrParameter(ExParams, AQLValue) = Expression :-
        if ExParams = some(tuple(ParamValueMap, ParamCounter, Parametrize)) and Parametrize = doParametrize then
            ParamCounter:inc(),
            Expression = parameter(ParamCounter:value),
            ParamValueMap:set(ParamCounter:value, AQLValue)
        else
            Expression = value(AQLValue)
        end if.
*/
class predicates
    getValueList : (jsonValue* JSONValueList) -> aql::value* ValueList.
clauses
    getValueList(JSONValueList) =
        [ Value ||
            Obj in JSONValueList,
            if Obj = o(OOO) then
                Values = OOO:get("var"),
                if Values = json::a(VVV) then
                    V in VVV,
                    Value = convertJSONToAQLValue(V)
                else
                    Value = convertJSONToAQLValue(Values)
                end if
            else
                Value = convertJSONToAQLValue(Obj)
            end if
        ].

class predicates
    isTimePartExpression : (expression Expr) -> tuple{expression Result, timepartKind TimePartKind} determ.
clauses
    isTimePartExpression(function(Name, Arguments)) = tuple(Arg, TimePartKind) :-
        LowerCaseName = string::toLowerCase(Name),
        LowerCaseName in
            ["getyear", "getquarter", "getmonth", "getweek", "getisoweek", "getday", "gethour", "getminute", "getdayofweek", "getdayofyear"],
        TimePartKind = convertToTimePartKind(LowerCaseName),
        Arguments == [Arg | _].

class predicates
    convertToTimePartKind : (string FName) -> timepartKind TimePartKind.
clauses
    convertToTimePartKind("getyear") = year :-
        !.
    convertToTimePartKind("getquarter") = quarter :-
        !.
    convertToTimePartKind("getmonth") = month :-
        !.
    convertToTimePartKind("getweek") = week :-
        !.
    convertToTimePartKind("getisoweek") = isoweek :-
        !.
    convertToTimePartKind("getday") = day :-
        !.
    convertToTimePartKind("gethour") = hour :-
        !.
    convertToTimePartKind("getminute") = minute :-
        !.
    convertToTimePartKind("getdayofweek") = weekday :-
        !.
    convertToTimePartKind("getdayofyear") = dayofyear :-
        !.
    convertToTimePartKind(FName) = _ :-
        serviceException::frontendErrorf("Function % cannot be converted to the time part", FName).

class predicates
    % OBSOLETE
    getIfThenElse : (aql::expression* Expr) -> aql::expression Expr.
clauses
    getIfThenElse([E, C]) = if_then_else(C, E, aql::null) :-
        !.
    getIfThenElse([E2, E1, C]) = if_then_else(C, E1, E2) :-
        !.
    getIfThenElse(Parameters) = if_then_else(C, E1, if_then_else(C1, E11, E2)) :-
        if list::length(Parameters) mod 2 = 0 then
            Parameters == [E1, C | Rest],
            E2 = aql::null
        else
            Parameters == [E2, E1, C | Rest]
        end if,
        if if_then_else(C1, E11, _E12) = getIfThenElse(Rest) then
        else
            serviceException::frontendError("Error in Parsing if_then-else Expression")
        end if.

%=====================================================================================================
% Example:
%  "attrib":["message","time"]
%=====================================================================================================
class predicates
    getAttributeList : (jsonObject ArgMap) -> string* AttributeReference.
clauses
    getAttributeList(ArgMap) = AttributeList :-
        if JSONAttributeReferenceList = ArgMap:tryGet_array("attrib") then
            AttributeList = getAttributeListFromArray(JSONAttributeReferenceList)
        else
            AttributeList = []
        end if.

%=====================================================================================================
% Example:
%  ["message","time"]
%=====================================================================================================
clauses
    getAttributeListFromArray(JSONAttributeReferenceList) =
        [ Attib ||
            Val in JSONAttributeReferenceList,
            if Val = json::s(Attib) then
                succeed
            else
                serviceException::frontendError("Wrong value for attribute list: ", JSONAttributeReferenceList)
            end if
        ].

%=====================================================================================================
% Control over which Entities and Atributes should participate in PeriodFIltering
% PeriodFilterControl : [{attrib:"Issue"},{attrib:["Message","Time"],periodType:"event"}]
%=====================================================================================================
class predicates
    getPeriodFilterControl : (jsonObject ArgMap) -> periodFilterControl.
clauses
    getPeriodFilterControl(ArgMap) = periodFilterControl(Specs) :-
        JSONArray = ArgMap:tryGet_array("periodFilterControl"),
        Specs =
            [ Item ||
                JSONVal in JSONArray,
                if o(O) = JSONVal then
                    Item = getPeriodFilterItem(O)
                else
                    serviceException::frontendError("Wrong value for PeriodFilterControl Item: ", JSONVal)
                end if
            ],
        !.
    getPeriodFilterControl(_) = aql::none.

class predicates
    getPeriodFilterItem : (jsonObject ArgMap) -> periodFilterItem.
clauses
    getPeriodFilterItem(ArgMap) = entity(EntityName) :-
        [EntityName] = getAttributeList(ArgMap),
        !.
    getPeriodFilterItem(ArgMap) = attribute(EntityName, AttributeName, PeriodAttributeType) :-
        [EntityName, AttributeName] = getAttributeList(ArgMap),
        json::s(PeriodAttributeTypeStr) = ArgMap:tryGet("periodType"),
        str_PeriodAttributeType(PeriodAttributeTypeStr, PeriodAttributeType),
        !.
    getPeriodFilterItem(ArgMap) = _ :-
        serviceException::frontendError("Wrong value for PeriodFilterControl Item: ", ArgMap).

class predicates
    str_PeriodAttributeType : (string PeriodAttributeTypeinput, periodAttributeType [out]) determ.
clauses
    str_PeriodAttributeType("start", from_).
    str_PeriodAttributeType("end", to).
    str_PeriodAttributeType("event", event).

%=====================================================================================================
% Get filter
% Example:
%filter:[
%  {type:"period", from:"2013-12-10", to:"2013-12-31"},
%  {type:"relation", "entity":"message", attrib:"charge", "relation":">", val:"0" }
%  {type:"like", "entity":"customer", attrib:"name", val:"%da%"},
%  {type:"in", "entity":"customer", attrib:"name", list:["PDC","PDC Testcustomer"]}
%  {type:"isNull", attrib:["customer","name"]},
%  {type:"isNotNull", attrib:["customer","name"]},
%],
%=====================================================================================================
class predicates
    getFilter : (jsonObject ArgMap, forParametrizing ExParams = core::none) -> aql::expression.
clauses
    getFilter(ArgMap, ExParams) =
        if JSONFilterObject = ArgMap:tryGet_array("filter") then jsonFilter2AQLFilterExpression(JSONFilterObject, ExParams) else aql::null end if.

clauses
    jsonFilter2AQLFilterExpression(JSONFilterList, ExParams) = Result :-
        Filter =
            [ FilterElem ||
                JSONFilterValueElem in JSONFilterList,
                JSONFilterElem = getJSONObject(JSONFilterValueElem, "filter"),
                if Type = JSONFilterElem:tryGet_string("type") then
                    FilterElem = getFilterElem(Type, JSONFilterElem, ExParams)
                elseif JSONExprObj = JSONFilterElem:tryGet_object("expression") and Type = JSONExprObj:tryGet_string("rettype") then
                    FilterElem = getFilterElem(Type, JSONExprObj, ExParams)
                else
                    serviceException::frontendError("Invalid Filter")
                end if
            ],
        Result = if Filter = [] then aql::null else and_(Filter) end if.

class predicates
    getFilterElem : (string, jsonObject ArgMap, forParametrizing ExParams) -> aql::expression.
clauses
    % Parse: Filter as logical expression
    %{
    % filter:
    % "rettype" : "logical",
    % "syntaxTree" : {"func" : {"name" : "<", "params" : [{"attr" : ["WorkItem", "ID"]}, {"number" : 100000}]}},
    % "type" : "logical"}
    %}
    getFilterElem("logical", ArgMap, ExParams) = Result :-
        E = getAttribRefORExpression(ArgMap, ExParams),
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        if E = function(RelOpName, [Parm1, Parm2]) then
            if RelOpName = "and" then
                Result = and_([Parm1, Parm2])
            elseif RelOpName = "or" then
                Result = or_([Parm1, Parm2])
            elseif RelOpName = "not" then
                Result = not_(Parm1)
            elseif RelOpName = "like" then
                Result = E
            else
                RelationOp = convertStringTorelationOP(RelOpName),
                Expression = relation(Parm1, RelationOp, Parm2, DeepFiltering),
                Result = testForNulls(Expression)
            end if
        elseif E = in_(_, _, _)
            or E = like(_, _, _)
            or E = is_subnode_of(_, _, _, _)
            or E = exists(_, _)
            or E = isnull(_, _)
            or E = not_(_)
            or E = or_(_)
            or E = and_(_)
            or E = relation(_, _, _, _)
            or E = function("isnull", _)
        then
            Result = E
        else
            serviceException::frontendError("Invalid input to Logical expression")
        end if,
        !.

    % Parse: Timeperiod filter
    %{
    % "type": "period",
    % "from": "2019-01-01T00:00:00+01:00",
    % "to": "2019-05-31T00:00:00+02:00"
    %}
    getFilterElem("period", ArgMap, _) = periodFilter(From, To, TimePartFiltering, PeriodFilterControl, FromDate, ToDate) :-
        !,
        FromStr = ArgMap:get_string_default("from", ""),
        From = if FromTime = tryGetFromISO8601DateTime(FromStr) then value(datetime(FromTime)) else aql::null end if,
        FromDate =
            if tryParseDate(FromStr, FromYear, FromMonth, FromDay, _) then
                value(date(string::format("%d-%0.2d-%0.2d", FromYear, FromMonth, FromDay)))
            else
                aql::null
            end if,
        ToStr = ArgMap:get_string_default("to", ""),
        To = if ToTime = tryGetFromISO8601DateTime(ToStr) then value(datetime(ToTime)) else aql::null end if,
        ToDate =
            if tryParseDate(ToStr, ToYear, ToMonth, ToDay, _) then
                value(date(string::format("%d-%0.2d-%0.2d", ToYear, ToMonth, ToDay)))
            else
                aql::null
            end if,
        TimePartFiltering = getTimePartFilters(ArgMap),
        PeriodFilterControl = getPeriodFilterControl(ArgMap).

    %2DO: Hack to avoid combination of TimeParts and Expression
    getFilterElem("relation", ArgMap, _) = Result :-
        _ = ArgMap:tryGet_string("timePart"),
        _ = ArgMap:tryGet_object("syntaxTree"),
        !,
        LeftExpression = getAttribRefORExpression(ArgMap),
        RelationOp = getRelationOP(ArgMap),
        ValueOrVariable = getAQLValueOrVariable(ArgMap),
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        Expression = relation(LeftExpression, RelationOp, ValueOrVariable, DeepFiltering),
        Result = testForNulls(Expression).

    % Parse: relation WITH timepart ussage
    %{
    % "type": "relation",
    % "attrib": ["issue","createdate" ],
    % "val": 2018,
    % "relation": "=",
    % "timePart": "year",
    % "firstWeekDay": 1
    %},
    getFilterElem("relation", ArgMap, _) = Result :-
        _ = ArgMap:tryGet_string("timePart"),
        !,
        LeftInnerExpression = getAttribRefORExpression(ArgMap),
        LeftExpression = getTimePartExpr(ArgMap, LeftInnerExpression),
        RelationOp = getRelationOP(ArgMap),
        ValueOrVariable = getAQLValueOrVariable(ArgMap),
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        Expression = relation(LeftExpression, RelationOp, ValueOrVariable, DeepFiltering),
        Result = testForNulls(Expression).

    % Parse: relation without timepart ussage
    %{
    %  "type": "relation",
    %  "attrib": ["issue","hourstofirstanswer" ],
    %  "val": 1,
    %  "relation": ">"
    %},
    getFilterElem("relation", ArgMap, _) = Result :-
        !,
        LeftExpression = getAttribRefORExpression(ArgMap),
        RelationOp = getRelationOP(ArgMap),
        ValueOrVariable = getAQLValueOrVariable(ArgMap),
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        Expression = relation(LeftExpression, RelationOp, ValueOrVariable, DeepFiltering),
        Result = testForNulls(Expression).

    % Parse: like
    %{
    %  "type": "like",
    %  "attrib": ["issue","title" ],
    %  "val": "problem"
    %},
    getFilterElem("like", ArgMap, _) = like(value(aql::s(String)), Expression, DeepFiltering) :-
        !,
        Expression = getAttribRefORExpression(ArgMap),
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        if String = ArgMap:tryGet_string("val") then
        else
            serviceException::frontendError("Value missing in like")
        end if.

    getFilterElem("notlike", ArgMap, ExParams) = not_(getFilterElem("like", ArgMap, ExParams)) :-
        !.

    % Parse: isNull
    %{
    %  "type": "isNull",
    %  "attrib": ["issue", "customer", "Id" ]
    %},
    getFilterElem("isNull", ArgMap, _) = isnull(Expression, DeepFiltering) :-
        !,
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        Expression = getAttribRefORExpression(ArgMap).

    getFilterElem("isNotNull", ArgMap, ExParams) = not_(getFilterElem("isNull", ArgMap, ExParams)) :-
        !.

    % Parse: exists
    %{
    %  "type": "exists",
    %  "attrib": ["issue", "customer", "Id" ]
    %},
    getFilterElem("exists", ArgMap, _) = exists(attrRef(AttributeReference, getKey), DeepFiltering) :-
        !,
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        AttributeReference = getAttributeList(ArgMap).

    getFilterElem("notExists", ArgMap, ExParams) = not_(getFilterElem("exists", ArgMap, ExParams)) :-
        !.

    % Parse: in With TimePart ussage
    %{
    %  "type": "in",
    %  "attrib": ["issue","createdate"],
    %  "val": [1, 2,3],
    %  "timePart": "month",
    %  "firstWeekDay": 1
    %},
    getFilterElem("in", ArgMap, ExParams) = in_(LeftExpression, RightExpression, DeepFiltering) :-
        _ = ArgMap:tryGet_string("timePart"),
        !,
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        LeftInnerExpression = getAttribRefORExpression(ArgMap),
        LeftExpression = getTimePartExpr(ArgMap, LeftInnerExpression),
        ValueSet = getAQLValueSet(ArgMap),
        RightExpression = getInExpression(ValueSet, ExParams).
        % Parse: in
        %{
        %  "type": "in",
        %  "attrib": ["supporter"],
        %  "val": ["Amila Welikala","Vibeke Schou-Jensen"]
        %},
    getFilterElem("in", ArgMap, ExParams) = in_(LeftExpression, RightExpression, DeepFiltering) :-
        !,
        DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
        LeftExpression = getAttribRefORExpression(ArgMap),
        ValueSet = getAQLValueSet(ArgMap),
        RightExpression = getInExpression(ValueSet, ExParams).

    getFilterElem("notin", ArgMap, ExParams) = not_(getFilterElem("in", ArgMap, ExParams)) :-
        !.

    % Parse: is_subnode_of
    %{
    %  "type": "is_subnode_of",
    %  "attrib": ["WBS Node","ID"],
    %  "attribParent": ["WBS Node","Parent"]
    %  "val": 91020,
    %}
    getFilterElem("is_subnode_of", ArgMap, _) = is_subnode_of(attrRef(Attribute, getKey), attrRef(Parent, getKey), value(Value), DeepFiltering) :-
        !,
        if AttributeArr = ArgMap:tryGet_array("attrib") and ParentArr = ArgMap:tryGet_array("attribParent") then
            DeepFiltering = ArgMap:get_boolean_default("deepFiltering", true),
            Attribute = getAttributeListFromArray(AttributeArr),
            Parent = getAttributeListFromArray(ParentArr),
            Value = getAQLValue(ArgMap, "val")
        else
            serviceException::frontendError("Either attrib or attribParent properties are missing in is_subnode_of")
        end if.

    getFilterElem("is_not_subnode_of", ArgMap, ExParams) = not_(getFilterElem("is_subnode_of", ArgMap, ExParams)) :-
        !.

    % Input JSON for OR
    %"type": "or",
    %    "left": [
    %      {"attrib": ["issue","Priority"],
    %        "type": "relation",
    %        "val": "High",
    %        "relation": "="
    %      }
    %    ],
    %    "right": [
    %      {
    %        "attrib": ["issue","issuetype"],
    %        "type": "relation",
    %        "val": "BUG",
    %        "relation": "="
    %      }
    %    ]
    getFilterElem("or", ArgMap, ExParams) = or_([Left, Right]) :-
        LeftJSONFIlter = ArgMap:tryGet_array("left"),
        Left = jsonFilter2AQLFilterExpression(LeftJSONFIlter, ExParams),
        RightJSONFIlter = ArgMap:tryGet_array("right"),
        Right = jsonFilter2AQLFilterExpression(RightJSONFIlter, ExParams),
        !.

    getFilterElem(Operation, _, _) = _ :-
        serviceException::frontendErrorf("Invalid Filter type: %", Operation).

class predicates
    testForNulls : (expression) -> expression.
clauses
/*
    testForNulls(relation(Expression, _, value(aql::null), DeepFiltering)) = isnull(Expression, DeepFiltering) :-
        !.
*/
    testForNulls(E) = E.

%=====================================================================================================
% Get Optional TimePart filters as part of TImePeriod Spec
%  As part of the period Filter, we get: ... "year":[2015,2016],"month":[2,3] ....
%=====================================================================================================
class predicates
    getTimePartFilters : (jsonObject) -> timePartFilter*.
clauses
    getTimePartFilters(ArgMap) = TimePartFilters :-
        ArgMapLowerCaseKeys = jsonObject::new(),
        foreach Key = ArgMap:getKey_nd() do
            LowerCaseKey = string::toLowerCase(Key),
            Val = ArgMap:get(Key),
            ArgMapLowerCaseKeys:set(LowerCaseKey, Val)
        end foreach,
        TimePartFilters =
            [ timepartFilter(TimepartKind, TimePartList) ||
                str_TimePartKind(KindAsString, TimePartKind),
                JSONVal = ArgMapLowerCaseKeys:tryGet(KindAsString),
                if JSONVal = json::a(JSONTimePartsAsList) then
                    TimePartList = [ i(math::round(V)) || json::r(V) in JSONTimePartsAsList ]
                elseif JSONVal = json::r(V) then
                    TimePartList = [i(math::round(V))]
                else
                    fail
                end if
            ].

%=====================================================================================================
% Get Intervals specifications
%=====================================================================================================
class predicates
    getIntervals : (jsonObject, expression InnerExpression) -> aql::expression.
clauses
    % Regular Number Intervals
    getIntervals(ArgMap, InnerExpression) = aql::regularNumberIntervals(InnerExpression, IntervalLength, NormValue, Intervalpoint) :-
        JSONNumberINTERVALS = ArgMap:tryGet_object("numberIntervals"),
        !,
        IntervalLength = JSONNumberINTERVALS:get_real_default("intervalLength", 1),
        NormValue = JSONNumberINTERVALS:get_real_default("normValue", 0),
        Intervalpoint = getIntervalpoint(ArgMap).

    % User defined Intervals
    %{
    %  "attrib": ["issue","countmess"],
    %  "agregate": "sum",
    %  "intervals": {
    %    "labels": ["<0", "0", ">=1" ],
    %    "values": [0, 1 ]
    %  }
    %},
    getIntervals(ArgMap, InnerExpression) = aql::intervals(InnerExpression, Labels, Values) :-
        JSONINTERVALS = ArgMap:tryGet_object("intervals"),
        !,
        if JSONLabels = JSONINTERVALS:tryGet_array("labels") then
            Labels = [ aql::s(Label) || json::s(Label) in JSONLabels ]
        else
            serviceException::frontendError("Missing Labels in interval spec: ", ArgMap:asString())
        end if,
        if JSONValues = JSONINTERVALS:tryGet_array("values") then
            Values =
                [ Value ||
                    JSONValue in JSONValues,
                    if JSONValue = json::r(Real) then
                        Value = aql::r(Real)
                    elseif JSONValue = json::s(Str) then
                        if DT = wwPlatform\iso8601::tryGetFromISO8601DateTime(Str) then
                            Value = aql::datetime(DT)
                        elseif wwPlatform\iso8601::tryGetFromISO8601Date(Str) then
                            Value = aql::date(Str)
                        elseif wwPlatform\iso8601::tryGetFromISO8601Time(Str) then
                            Value = aql::time(Str)
                        else
                            Value = aql::s(Str)
                        end if
                    else
                        serviceException::frontendError("Wrong type in Intervals spec: ", JSONValue)
                    end if
                ]
        else
            serviceException::frontendError("Missing Values in interval spec: ", ArgMap:asString())
        end if.

    % Regular Time Intervals.
    % Works like numeric intervals where timePart just specifies the length of the interval
    %{
    %  "attrib": [ "issue","createdate"],
    %  "firstWeekDay": 1,
    %  "timeIntervals": {
    %    "timePart": "year",
    %    "intervalLength": 1,
    %    "normDate": "2000-01-01T00:00:00+01:00"
    %  }
    %}
    getIntervals(ArgMap, InnerExpression) = aql::regularTimeIntervals(InnerExpression, TimepartKind, NumberOfPeriods, NormTime, Intervalpoint) :-
        JSONDateINTERVALS = ArgMap:tryGet_object("timeIntervals"),
        !,
        NumberOfPeriods = JSONDateINTERVALS:get_Integer_default("intervalLength", 1),
        TimepartKind = getTimepartKind(JSONDateINTERVALS),
        if TimepartKind in [dayofyear, weekday, yearfiscal, halfyearfiscal, quarterfiscal] then
            serviceException::frontendError("Calendar TImeperiods does not support: Fiscal Periods, DayOfYear and WeekDay")
        end if,
        NormTimeStr = JSONDateINTERVALS:get_string_default("normDate", "2000-01-01T00:00:00Z"),
        if NormTime = tryGetFromISO8601DateTime(NormTimeStr) then
        elseif tryGetFromISO8601Date(NormTimeStr, Year, Month, Day) then
            T = time::newGMT(Year, Month, Day),
            NormTime = T:gmttimevalue
        elseif tryGetFromISO8601Time(NormTimeStr, Hour, Minute, Second) then
            T = time::newGMT(1900, 1, 1, Hour, Minute, Second),
            NormTime = T:gmttimevalue
        else
            serviceException::frontendError("Error in Norm Time value: ", NormTimeStr)
        end if,
        Intervalpoint = getIntervalpoint(ArgMap).

    % Calendar Periods (Depends on TimeZone, Weeks depends on culture, fiscal periods depends on 'Companny'
    %"timePeriods": {
    % "timePeriod": "halfYearFiscal",
    % "timePeriodStartMonth": 1,
    %  "timeZone": "Europe/Copenhagen"
    %}
    getIntervals(ArgMap, InnerExpression) = Expression :-
        JSONTimePeriods = ArgMap:tryGet_object("timePeriods"),
        !,
        TimepartKind = getTimepartKind(JSONTimePeriods),
        if TimepartKind in [dayofyear, weekday] then
            serviceException::frontendError("Calendar TImeperiods does not support DayOfYear and WeekDay")
        end if,
        Intervalpoint = getIntervalpoint(ArgMap),
        TimeZone = getTimeZone(JSONTimePeriods),
        Expr0 = calendarPeriods(InnerExpression, TimepartKind, IntervalPoint),
        Expr1 = if TimeZone = JSONTimePeriods:tryGet_string("timeZone") then setTimeZoneForInnerOperations(Expr0, TimeZone) else Expr0 end if,
        Expr2 =
            if FirstWeekDay = JSONTimePeriods:tryGet_integer("firstWeekDay") then
                setFirstWeekDayForInnerOperations(Expr1, FirstWeekDay)
            elseif FirstWeekDay1 = ArgMap:tryGet_integer("firstWeekDay") then
                setFirstWeekDayForInnerOperations(Expr1, FirstWeekDay1)
            else
                Expr1
            end if,
        Expression =
            if FirstMonthOfFiscalYear = JSONTimePeriods:tryGet_integer("timePeriodStartMonth") then
                setFirstMonthOfFiscalYearForInnerOperations(Expr2, FirstMonthOfFiscalYear)
            else
                Expr2
            end if.

    getIntervals(_, InnerExpression) = InnerExpression.

%=====================================================================================================
%  Get Parameter list for SQL query
%=====================================================================================================
/*
class predicates
    getParamsList : (jsonObject) -> paramValueMap ParamValueMap.
clauses
    getParamsList(ArgMap) = ParamValueMap :-
        ParamValueMap = mapM_redBlack::new(),
        if JSONList = ArgMap:tryGet_array("params") then
            foreach JSONObject in JSONList do
                J = getJSONObject(JSONObject, ""),
                ParamNo = J:tryGet_integer("paramno") otherwise serviceException::frontendError("Expected Param 'paramno'"),
                Value = getAQLValue(ArgMap, "val"),
                ParamValueMap:set(ParamNo, Value)
            end foreach
        end if.
*/
%=====================================================================================================
%  Get Value or Variable from ArgMap
%=====================================================================================================
class predicates
    getAQLValueOrVariable : (jsonObject ArgMap) -> aql::expression.
clauses
    getAQLValueOrVariable(ArgMap) = Result :-
        if ValASJSON = ArgMap:tryGet("val") then
            Result = value(convertJSONToAQLValue(ValASJSON))
        elseif VarName = ArgMap:tryGet_string("variable") and VarName = "@UserID" then
            Result = aql::parameter(0)
        else
            serviceException::frontendError("Value expected")
        end if.

%=====================================================================================================
%  Get Value from ArgMap
%=====================================================================================================
class predicates
    getAQLValue : (jsonObject ArgMap, string JSONAttrNameName) -> aql::value.
clauses
    getAQLValue(ArgMap, JSONAttrNameName) = Value :-
        if ValASJSON = ArgMap:tryGet(JSONAttrNameName) then
            Value = convertJSONToAQLValue(ValASJSON)
        else
            serviceException::frontendError("Value expected")
        end if.

%=====================================================================================================
%  Get Value Set from JSON
%=====================================================================================================
class predicates
    getAQLValueSet : (jsonObject ArgMap) -> aql::value.
clauses
    getAQLValueSet(ArgMap) = ValueSet :-
        if JSONValueSet = ArgMap:tryGet_array("val") then
            ValueSet =
                aql::list(
                    [ Value ||
                        JSONValue in JSONValueSet,
                        Value = convertJSONToAQLValue(JSONValue)
                    ])
        else
            serviceException::frontendError("Value expected")
        end if.

%=====================================================================================================
%  Get "in" expression (right part of IN: X IN (<list>))
%=====================================================================================================
class predicates
    getInExpression : (aql::value ValueSet, forParametrizing ExParams) -> expression InExpression.
clauses
    getInExpression(ValueSet, ExParams) = InExpression :-
        if ExParams = some(tuple(ParamValueMap, ParamCounter, Parametrize)) and Parametrize = doParametrize and
            InListAsString = tryConvertAQLListToString(ValueSet)
        then
            ParamCounter:inc(),
            ParamValueMap:set(ParamCounter:value, aql::s(InListAsString)),
            InExpression = parameter(ParamCounter:value)
        else
            InExpression = value(ValueSet)
        end if.

%=====================================================================================================
%  Get NULL handling spec
%=====================================================================================================
class predicates
    getAttributeAccessType : (jsonObject ArgMap) -> attributeAccessKind AttributeAccessKind.
clauses
    getAttributeAccessType(ArgMap) = AttributeAccessKind :-
        if AccessTypeStr = ArgMap:tryGet_string("lookupType") then
            S = string::toLowerCase(AccessTypeStr),
            if S = "getkey" then
                AttributeAccessKind = aql::getKey
            elseif S = "getlinkedvalue" then
                AttributeAccessKind = aql::getLinkedValue
            else
                serviceException::frontendError("Unknown lookupType: ", S)
            end if
        else
            AttributeAccessKind = aql::getLinkedValue
        end if.

%=====================================================================================================
%  Get Interval Point
%=====================================================================================================
class predicates
    getIntervalPoint : (jsonObject ArgMap) -> intervalPoint IntervalPoint.
clauses
    getIntervalPoint(ArgMap) = IntervalPoint :-
        if IntervalPointStr = ArgMap:tryGet_string("periodPoint") then
            S = string::toLowerCase(IntervalPointStr),
            if S = "start" then
                IntervalPoint = aql::start
            elseif S = "end" then
                IntervalPoint = aql::end_
            elseif S = "middle" then
                IntervalPoint = aql::middle
            else
                serviceException::frontendError("Unknown IntervalPoint Type: ", S)
            end if
        else
            IntervalPoint = aql::middle
        end if.

%=====================================================================================================
%  Get NULL handling spec
%=====================================================================================================
constants
    constErrorIfNulls = 0.
    constIgnoreNulls = 1.
    constRetunNulls = 2.

class predicates
    getNULLHandlingSpec : (jsonObject) -> nullHandling NullHandling.
clauses
    getNULLHandlingSpec(ArgMap) = getNULLHandlingRulesInner(ArgMap:get_integer_default("nullHandling", constErrorIfNulls)).

class predicates
    getNULLHandlingRulesInner : (integer NULLsHandlingInput) -> nullHandling NullHandling.
clauses
    getNULLHandlingRulesInner(constRetunNulls) = returnNulls :-
        !.
    getNULLHandlingRulesInner(constIgnoreNulls) = ignoreNulls :-
        !.
    getNULLHandlingRulesInner(_) = errorIfNulls.

%=====================================================================================================
%  Get ContinousScrollSpec
%  To be used in ex.: OFFSET 1000 ROWS FETCH NEXT 50 ROWS
%=====================================================================================================
class predicates
    getContinousScrollSpec : (jsonObject, colspec* ColSpecs, integer Limit) -> continousScrollSpec Rules.
clauses
    getContinousScrollSpec(ArgMap, ColSpecs, Limit) = continousScrollSpec(value(i(OffSet)), Fetch) :-
        Offset = ArgMap:tryGet_integer("offset"),
        Fetch = ArgMap:tryGet_integer("fetch"),
        !,
        if Limit >< 0 then
            serviceException::frontendError("Limit cannot be used in combination with offset and fetch")
        end if,
        if not(aql::col(_, _, _, sortSpec(_, _, _)) in ColSpecs) then
            serviceException::frontendError("When using offset and fetch sorting MUST be applied on at least one Attribute")
        end if.
    getContinousScrollSpec(_, _, _) = aql::none.

%=====================================================================================================
% Get TZ Specification
%=====================================================================================================
clauses
    getTimeZone(ArgMap) = TZName :-
        TZName = ArgMap:get_string_default("timeZone", "").

%=====================================================================================================
% Get First Month in Fiscal Year
%=====================================================================================================
class predicates
    getFirstMonthOfFiscalYear : (jsonObject ArgMap) -> integer FirstMonthOfFiscalYear.
clauses
    getFirstMonthOfFiscalYear(ArgMap) = FirstMonthOfFiscalYear :-
        FirstMonthOfFiscalYear = ArgMap:get_integer_default("timePeriodStartMonth", defaultFirstMonthInFiscalYear),
        validateMonth(FirstMonthOfFiscalYear).

%=====================================================================================================
% validateMonth
%=====================================================================================================
class predicates
    validateMonth : (integer FirstMonthOfFiscalYear).
clauses
    validateMonth(FirstMonthOfFiscalYear) :-
        if FirstMonthOfFiscalYear < 1 or FirstMonthOfFiscalYear > 12 then
            serviceException::frontendError("Wrong first month for fiscal year: ", FirstMonthOfFiscalYear)
        end if.

%=====================================================================================================
% Get First Day Of Week
%=====================================================================================================
class predicates
    getFirstDayOfWeek : (jsonObject ArgMap) -> integer FirstDayOfWeek.
clauses
    getFirstDayOfWeek(ArgMap) = FirstDayOfWeek :-
        FirstDayOfWeek = ArgMap:get_integer_default("firstWeekDay", defaultFirstDayInWeek),
        if FirstDayOfWeek < 1 or FirstDayOfWeek > 7 then
            serviceException::frontendError("Wrong First Day Of Week: ", FirstDayOfWeek)
        end if.

%=====================================================================================================
% Get Sorting Spec
%=====================================================================================================
class predicates
    getSortSpec : (jsonObject ArgMap) -> sortSpec.
clauses
    getSortSpec(ArgMap) =
        if SortAsReal = ArgMap:tryGet_real("sort") then
            aql::sortspec(math::round(SortAsReal), ArgMap:get_boolean_default("sort_desc", false), ArgMap:get_boolean_default("sort_values", false))
        else
            aql::none
        end if.

%=====================================================================================================
% Get Aggregation
%=====================================================================================================
class predicates
    getAggregateSpec : (jsonObject ArgMap) -> aggregationKind.
clauses
    getAggregateSpec(ArgMap) =
        if AgregationString = ArgMap:tryGet_string("agregate") then convertStringToAgregationSpec(AgregationString) else aql::none end if.

%=====================================================================================================
% Get TimePartKind
%=====================================================================================================
class predicates
    getTimePartKind : (jsonObject ArgMap) -> timepartKind.
clauses
    getTimePartKind(ArgMap) = TimePartKind :-
        if TimePartString = ArgMap:tryGet_string("timePart") or TimePartString = ArgMap:tryGet_string("timePeriod") then
            TimePartKind = convertStringToTimepartKind(TimePartString)
        else
            serviceException::frontendError("Missing Timepart Kind")
        end if.

%=====================================================================================================
% Get Relation Operator.
%=====================================================================================================
class predicates
    getRelationOP : (jsonObject ArgMap) -> relationOp.
clauses
    getRelationOP(ArgMap) = RelationOp :-
        if RelationOPInput = ArgMap:tryGet_string("relation") then
            RelationOp = convertStringTorelationOP(RelationOPInput)
        else
            serviceException::frontendError("Relation operator Expected")
        end if.

%=====================================================================================================
% Retrieve Object from ArgMap otherwise give error
%=====================================================================================================
class predicates
    getJSONObject : (json::jsonValue, string Comment) -> jsonObject.
clauses
    getJSONObject(o(O), _) = O :-
        !.
    getJSONObject(Object, Comment) = _ :-
        Error = string::format("Error in AQL section '%s'. JSON object expected instead of ", Comment),
        serviceException::frontendError(Error, Object).

end implement parseInput
