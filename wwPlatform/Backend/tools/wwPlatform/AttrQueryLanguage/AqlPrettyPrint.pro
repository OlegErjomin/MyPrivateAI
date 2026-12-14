% Copyright PDC

namespace wwPlatform

implement aqlPrettyPrint
    open core, aql

%=====================================================================================================
% AQL Query pretty print
%=====================================================================================================
clauses
    ppAQL(S, AQLQuery, OutputTypeList) :-
        PP = ppStream::new(S),
        ppAQL_pp(PP, AQLQuery, OutputTypeList),
        PP:flush().

class predicates
    ppAQL_pp : (ppStream PP, aqlQuery AQLQuery, attribute::attributetype* OutputTypeList).
clauses
    ppAQL_pp(PP, AQLQuery, OutputTypeList) :-
        AQLQuery =
            aqlQuery(ColSpecs, QueryRootEntity, Filter, Limit, Distinct, NullHandling, ContinousScrollSpec, TimeZone, FirstDayInWeek,
                FirstMonthOfFiscalYear, ParamTypeList, MainGroupHandling, NoLock, _ReturnKeyValuePairForEditing),
        PP:start(ppStream::allOrNone, false),
        % Dataset
        PP:write("Dataset"),
        PP:start(ppStream::all, true),
        PP:nl,
        foreach col(_ColNo, ColExpression, Aggregation, Sorting) in ColSpecs do
            ppColSpec_pp(PP, ColExpression, Aggregation, Sorting)
        end foreach,
        PP:stop(),
        % Filter
        if Filter <> aql::null then
            PP:write("Filter"),
            PP:start(ppStream::all, true),
            PP:nl,
            ppExpression_pp(PP, Filter),
            PP:stop(),
            PP:nl
        end if,
        PP:write("Options"),
        PP:start(ppStream::all, true),
        PP:nl,
        ppQueryParams_pp(PP, QueryRootEntity, Limit, Distinct, NullHandling, ContinousScrollSpec, TimeZone, FirstDayInWeek, FirstMonthOfFiscalYear,
            MainGroupHandling, NoLock),
        PP:stop(),
        PP:write("Input Param Types"),
        PP:start(ppStream::all, true),
        PP:nl,
        ppInputParamTypeList_pp(PP, ParamTypeList),
        PP:stop(),
        PP:nl,
        PP:write("Output Types"),
        PP:start(ppStream::all, true),
        PP:nl,
        ppAttribList_pp(PP, OutputTypeList),
        PP:stop(),
        PP:stop().

class predicates
    ppColSpec_pp : (ppStream PP, expression ColExpression, aggregationKind Aggregation, sortSpec Sorting).
clauses
    ppColSpec_pp(PP, ColExpression, AggregationKind, Sorting) :-
        ppExpression_pp(PP, ColExpression),
        Aggregation = if AggregationKind = aql::none then "" else string::toUpperCase(toString(AggregationKind)) end if,
        Sort =
            if Sorting = sortSpec(_ColOrderNo, SortDesc, SortOnValues) and true = SortOnValues then
                if SortDesc = true then
                    "DESC"
                else
                    "ASC"
                end if
            else
                ""
            end if,
        PP:writef("  %  %\n", Aggregation, Sort).

class predicates
    ppExpression_pp : (ppStream PP, expression Expression).
clauses
    ppExpression_pp(PP, aql::asof(Attr, DT)) :-
        PP:write(Attr),
        PP:write(" ASOF "),
        PP:write(DT).
    ppExpression_pp(PP, aql::all(Attr)) :-
        PP:write(Attr),
        PP:write(" ALL ").
    ppExpression_pp(PP, aql::containedin(Attr, FromDT, ToDT)) :-
        PP:write(Attr),
        PP:write(" CONTAINED IN "),
        PP:write(FromDT),
        PP:write(","),
        PP:write(ToDT).

    ppExpression_pp(PP, aql::attrRef(AttrRefList, _)) :-
        AttrRefListNorm =
            [ AttrNorm ||
                AttrRef in AttrRefList,
                AttrNorm = if _ = string::search(AttrRef, " ") then string::concat("[", AttrRef, "]") else AttrRef end if
            ],
        Attr = string::concatWithDelimiter(AttrRefListNorm, "."),
        PP:writef(Attr).

    ppExpression_pp(PP, aql::value(Value)) :-
        PP:writef("%", getStrFromValue(Value)).

    ppExpression_pp(_, aql::colAlias(_)) :-
        serviceException::internalError().

    ppExpression_pp(PP, aql::parameter(ParmNo)) :-
        PP:writef("parm(%)", ParmNo).

    ppExpression_pp(PP, aql::function(Name, Parms)) :-
        if Name in ["<", "<=", "=", ">", ">=", "<>", "!=", "+", "-", "*", "/", "^", "|", "&", "like"] then
            if list::length(Parms) < 2 then
                Parms == [P1 | _],
                PP:writef("%", Name),
                ppExpression_pp(PP, P1)
            else
                Parms == [P1, P2 | _],
                ppExpression_pp(PP, P1),
                if Name = "like" then
                    PP:writef(" % ", Name)
                else
                    PP:writef("%", Name)
                end if,
                ppExpression_pp(PP, P2)
            end if
        else
            PP:writef("%(", Name),
            Len = list::length(Parms),
            Idx = varM_integer::new(0),
            PP:start(ppStream::all, true),
            foreach Param in Parms do
                ppExpression_pp(PP, Param),
                if Idx:value < Len - 1 then
                    PP:write(",\n")
                end if,
                Idx:inc()
            end foreach,
            PP:stop(),
            PP:write(")")
        end if.

    ppExpression_pp(PP, aql::aggregate(Aggregation, Parms)) :-
        PP:writef("%(", toString(Aggregation)),
        Len = list::length(Parms),
        Idx = varM_integer::new(0),
        PP:start(ppStream::all, true),
        foreach Param in Parms do
            ppExpression_pp(PP, Param),
            if Idx:value < Len - 1 then
                PP:write(",")
            end if,
            Idx:inc()
        end foreach,
        PP:stop(),
        PP:write(")").

    ppExpression_pp(PP, aql::intervals(E, ReturnValues, IntervalValues)) :-
        ppExpression_pp(PP, E),
        PP:start(ppStream::all, true),
        PP:write("\nReturn Values: "),
        SReturnValues = [ getStrFromValue(ReturnValue) || ReturnValue in ReturnValues ],
        PP:writef(" %", string::concatWithDelimiter(SReturnValues, ",")),
        PP:write("\nInterval Values: "),
        SIntervalValues = [ getStrFromValue(IntervalValue) || IntervalValue in IntervalValues ],
        PP:writef(" % ", string::concatWithDelimiter(SIntervalValues, ",")),
        PP:stop().

    ppExpression_pp(PP, aql::regularNumberIntervals(E, IntervalLength, NormValue, Point)) :-
        ppExpression_pp(PP, E),
        PP:start(ppStream::all, true),
        PP:writef("\nNumber Interval Length: %", toString(IntervalLength)),
        PP:writef("\nNorm Value: %", toString(NormValue)),
        PP:writef("\nPoint: %", toString(Point)),
        PP:stop().

    ppExpression_pp(PP, aql::regularTimeIntervals(E, TimepartKind, NumberOfPeriods, NormDateTime, Point)) :-
        ppExpression_pp(PP, E),
        PP:start(ppStream::all, true),
        PP:writef("\nRegular Time Intervals: %", toString(TimepartKind)),
        PP:writef("\nNumber of periods:: %", toString(NumberOfPeriods)),
        PP:writef("\nNorm date/time: %", iso8601::formatAsISO8601DateTime(NormDateTime)),
        PP:writef("\nPoint: %", toString(Point)),
        PP:stop().

    ppExpression_pp(PP, aql::calendarPeriods(E, TimepartKind, Point)) :-
        ppExpression_pp(PP, E),
        PP:start(ppStream::all, true),
        PP:writef("\nCalendar Periods: %", toString(TimepartKind)),
        PP:writef("\nPoint: %", toString(Point)),
        PP:stop().

    ppExpression_pp(PP, aql::timepart(E, TimepartKind)) :-
        PP:writef("%(", string::toUpperCase(toString(TimePartKind))),
        ppExpression_pp(PP, E),
        PP:write(")").

    ppExpression_pp(PP, aql::setTimeZoneForInnerOperations(E, Val)) :-
        PP:writef("TimeZone: % : ", Val),
        ppExpression_pp(PP, E).
    ppExpression_pp(PP, aql::setFirstWeekDayForInnerOperations(E, Val)) :-
        PP:writef("FirstWeekDay: % : ", Val),
        ppExpression_pp(PP, E).
    ppExpression_pp(PP, aql::setFirstMonthOfFiscalYearForInnerOperations(E, Val)) :-
        PP:writef("FirstMonthOfFiscalYear: % : ", Val),
        ppExpression_pp(PP, E).

    ppExpression_pp(PP, aql::periodFIlter(From, To, TimePartFilterList, PeriodFilterControl, _, _)) :-
        PP:write("TimePeriod Filter: "),
        ppExpression_pp(PP, From),
        PP:write(" "),
        ppExpression_pp(PP, To),
        if TimePartFilterList <> [] then
            PP:nl(),
            PP:start(ppStream::all, true),
            PP:write("\nTimePart Filter: "),
            foreach TimePartFilter in TimePartFilterList do
                TimePartFilter = timepartFilter(TimePartKind, TimePartValues),
                L = [ toString(Value) || Value in TimePartValues ],
                SValues = string::concatWithDelimiter(L, ","),
                PP:writef("% :%", toString(TimePartKind), SValues)
            end foreach,
            PP:stop()
        end if,
        if PeriodFilterControl = aql::periodFilterControl(PeriodFilterItemList) then
            L =
                [ FilterItem ||
                    Item in PeriodFilterItemList,
                    if Item = aql::entity(EntityName) then
                        FilterItem = EntityName
                    else
                        Item = aql::attribute(EntityName, AttrName, PeriodAttrType),
                        FilterItem = string::format("%s.%s: %s", EntityName, AttrName, toString(PeriodAttrType))
                    end if
                ],
            SPeriodFilterControl = string::concatWithDelimiter(L, ","),
            PP:nl,
            PP:writef("PeriodFilterControl: %\n", SPeriodFilterControl)
        end if.

    ppExpression_pp(PP, aql::relation(Left, RelationOp, Right, DeepFiltering)) :-
        ppExpression_pp(PP, Left),
        str_relationOP(StrRelationOp, RelationOp),
        PP:writef(" % ", StrRelationOp),
        ppExpression_pp(PP, Right),
        ppBoolean_pp(PP, "Deep Filtering:", DeepFiltering, true).

    ppExpression_pp(PP, aql::like(S, E, DeepFiltering)) :-
        ppExpression_pp(PP, E),
        PP:writef(" LIKE %", S),
        ppBoolean_pp(PP, "Deep Filtering:", DeepFiltering, true).

    ppExpression_pp(PP, aql::isnull(E, DeepFiltering)) :-
        PP:write("ISNULL("),
        ppExpression_pp(PP, E),
        PP:write(")"),
        ppBoolean_pp(PP, "Deep Filtering:", DeepFiltering, true).

    ppExpression_pp(PP, aql::exists(E, DeepFiltering)) :-
        PP:write("EXISTS("),
        ppExpression_pp(PP, E),
        PP:write(")"),
        ppBoolean_pp(PP, "Deep Filtering:", DeepFiltering, true).

    ppExpression_pp(PP, aql::in_(Left, Right, DeepFiltering)) :-
        ppExpression_pp(PP, Left),
        PP:write(" IN("),
        ppExpression_pp(PP, Right),
        PP:write(")"),
        ppBoolean_pp(PP, "Deep Filtering: ", DeepFiltering, true).

    ppExpression_pp(PP, aql::is_subnode_of(Attribute, ParentAttribute, Value, DeepFiltering)) :-
        ppExpression_pp(PP, Attribute),
        PP:start(ppStream::all, true),
        PP:write("\nParent Attribute: "),
        ppExpression_pp(PP, ParentAttribute),
        PP:write("\nIs subnode of:"),
        ppExpression_pp(PP, Value),
        ppBoolean_pp(PP, "Deep Filtering:", DeepFiltering, true),
        PP:stop().

    ppExpression_pp(PP, aql::and_(EList)) :-
        foreach E in EList do
            ppExpression_pp(PP, E),
            PP:write("\n")
        end foreach.

    ppExpression_pp(PP, aql::or_(EList)) :-
        if Last = list::tryGetLast(Elist) then
            PP:write("("),
            foreach E in EList do
                ppExpression_pp(PP, E),
                if Last <> E then
                    PP:write(" OR "),
                    PP:nl
                end if,
                PP:write("\n")
            end foreach,
            PP:write(")")
        end if.

    ppExpression_pp(PP, aql::not_(E)) :-
        PP:write("NOT("),
        ppExpression_pp(PP, E),
        PP:write(")").

    ppExpression_pp(PP, aql::if_then_else(C, E1, E2)) :-
        PP:write("if "),
        ppExpression_pp(PP, C),
        PP:write(" then"),
        if E1 >< aql::null then
            PP:start(ppStream::all, true),
            PP:nl,
            ppExpression_pp(PP, E1),
            PP:stop()
        end if,
        if E2 >< aql::null then
            PP:nl,
            PP:write("else"),
            PP:start(ppStream::all, true),
            PP:nl,
            ppExpression_pp(PP, E2),
            PP:stop()
        end if,
        PP:nl,
        PP:write("end").

    ppExpression_pp(PP, aql::null) :-
        PP:write("null").

    ppExpression_pp(PP, logicalExprWithReferencesOutsideDataSet(E, _)) :-
        ppExpression_pp(PP, E).

    ppExpression_pp(PP, aql::over(Aggregation, PartitionByList, OrderByList, RowsRange)) :-
        ppExpression_pp(PP, Aggregation),
        PP:write("\nOVER(\n"),
        if PartitionByList <> [] then
            PP:write("PARTITION BY "),
            foreach PartitionBy in PartitionByList do
                ppExpression_pp(PP, PartitionBy),
                PP:write(" ")
            end foreach
        end if,
        if OrderByList <> [] then
            PP:write("\n"),
            PP:write("ORDER BY "),
            foreach OrderBy in OrderByList do
                if OrderBy <> aql::null then
                    ppExpression_pp(PP, OrderBy),
                    PP:write(" ")
                end if
            end foreach
        end if,
        if RowsRange <> aql::null then
            if RowsRange = value(s(S)) and S <> "" then
                PP:write("\n"),
                ppExpression_pp(PP, RowsRange)
            end if
        end if,
        PP:write("\n)").

class predicates
    ppBoolean_pp : (ppStream PP, string Name, boolean Value, boolean Default).
clauses
    ppBoolean_pp(PP, Name, Value, Default) :-
        if Value <> Default then
            PP:writef(" %: %", Name, toString(Value))
        end if.

class predicates
    ppQueryParams_pp : (ppStream PP, core::optional{string} QueryRootEntity, integer Limit, boolean Distinct, nullHandling NullHandling,
        continousScrollSpec, timeZone, integer FirstDayInWeek, integer FirstMonthOfFiscalYear, boolean SpecialMainGroupHandling, boolean NoLock).
clauses
    ppQueryParams_pp(PP, QueryRootEntity, Limit, Distinct, NullHandling, ContinousScrollSpec, TimeZone, FirstDayInWeek, FirstMonthOfFiscalYear,
            MainGroupHandling, NoLock) :-
        if Limit <> 0 then
            PP:writef("Limit: %\n", toString(Limit))
        end if,
        if Distinct = true then
            PP:writef("Distinct: true\n")
        end if,
        if ContinousScrollSpec = aql::continousScrollSpec(E, Fetch) then
            PP:write("Continuous Scroll Spec: "),
            ppExpression_pp(PP, E),
            PP:writef(" Fetch=%", Fetch)
        end if,
        PP:write("\n"),
        if some(RootEntity) = QueryRootEntity then
            PP:writef("Query Root Entity: %\n", RootEntity)
        end if,
        PP:writef("NULL handling: %\n", toString(NullHandling)),
        PP:writef("TimeZone: %\n", TimeZone),
        PP:writef("FirstDayInWeek: %\n", FirstDayInWeek),
        PP:writef("FirstMonthOfFiscalYear: %\n", FirstMonthOfFiscalYear),
        PP:writef("SpecialMainGroupHandling: %\n",
            if MainGroupHandling = true then
                "true"
            else
                "false"
            end if),
        if NoLock = true then
            PP:writef("NoLock: true\n")
        end if.

class predicates
    ppInputParamTypeList_pp : (ppStream PP, paramType*).
clauses
    ppInputParamTypeList_pp(PP, ParamTypeList) :-
        ParamL =
            [ Elem ||
                tuple(ParmNo, AttrType) in ParamTypeList,
                Elem = string::format("%:%", ParmNo, toString(AttrType))
            ],
        SParamTypeList = string::concatWithDelimiter(ParamL, " "),
        PP:writef("%", SParamTypeList).

%=====================================================================================================
% Parameter list pretty print
%=====================================================================================================
clauses
    ppParamList(S, ParamList) :-
        PP = ppStream::new(S),
        ppParamList_pp(PP, ParamList),
        PP:flush().

class predicates
    ppParamList_pp : (ppStream PP, paramValue* ParamList).
clauses
    ppParamList_pp(PP, ParamList) :-
        PP:start(ppStream::allOrNone, false),
%        PP:write("Parameters\n"),
        PP:start(ppStream::all, true),
        PP:nl,
        L =
            [ X ||
                tuple(ParmNo, Value) in ParamList,
                X = string::format("%:%", ParmNo, getStrFromValue(Value))
            ],
        SParamList = string::concatWithDelimiter(L, ", "),
        PP:write(SParamList),
        PP:stop(),
        PP:stop().

%=====================================================================================================
% Attribute type list pretty print
%=====================================================================================================
class predicates
    ppAttribList_pp : (ppStream PP, attribute::attributetype* AttrTypeList).
clauses
    ppAttribList_pp(PP, AttrTypeList) :-
        L = [ toString(Type) || Type in AttrTypeList ],
        SAttrList = string::concatWithDelimiter(L, ", "),
        PP:write(SAttrList).

%=====================================================================================================
% Helpers
%=====================================================================================================
constants
    max_len : integer = 80.

clauses
    getStrFromValue(aql::null) = "NULL".
    getStrFromValue(s(Value)) = string::concat("'", Value, "'").
    getStrFromValue(i(Value)) = toString(Value).
    getStrFromValue(bigint(Value)) = toString(Value).
    getStrFromValue(r(Value)) = toString(Value).
    getStrFromValue(b(Value)) = if true = Value then "true" else "false" end if.
    getStrFromValue(date(Value)) = Value.
    getStrFromValue(time(Value)) = Value.
    getStrFromValue(datetime(GmtTimeValue)) = iso8601::formatAsISO8601DateTime(GmtTimeValue).
    getStrFromValue(list(VList)) = string::concat("[", Result, "]") :-
        Temp =
            string::concatWithDelimiter(
                [ SValue ||
                    Value in VList,
                    SValue = getStrFromValue(Value)
                ],
                ","),
        Result = if string::tryFront(Temp, max_len, Front, _) then string::concat(Front, "...") else Temp end if.

class predicates
    str_relationOP : (string TimePartInput [out], relationOp).
clauses
    str_relationOP("<", lt).
    str_relationOP("<=", le).
    str_relationOP("=", eq).
    str_relationOP("!=", ne).
    str_relationOP(">=", ge).
    str_relationOP(">", gt).

%=====================================================================================================
% AQL JSON Query pretty print
%=====================================================================================================
clauses
    ppAQLJsonObj(S, AQLQuery) :-
        PP = ppStream::new(S),
        PP:start(ppStream::allOrNone, false),
        ppObject_pp(PP, AQLQuery, true),
        PP:stop(),
        PP:flush().

class predicates
    ppObject_pp : (ppStream PP, jsonObject Object, boolean NewLine).
    ppValue_pp : (ppStream PP, json::jsonValue Value, boolean NewLine).
    ppArray_pp : (ppStream PP, json::jsonValue* Array, boolean NewLine).

clauses
    ppValue_pp(PP, json::n, _) :-
        PP:write("null").

    ppValue_pp(PP, json::f, _) :-
        PP:write("false").

    ppValue_pp(PP, json::t, _) :-
        PP:write("true").

    ppValue_pp(PP, json::r(Value), _) :-
        PP:write(Value).

    ppValue_pp(PP, json::s(String), _) :-
        PP:write(toString(String)).

    ppValue_pp(PP, json::a(Array), NewLine) :-
        ppArray_pp(PP, Array, NewLine).

    ppValue_pp(PP, json::o(Object), NewLine) :-
        ppObject_pp(PP, Object, NewLine).

clauses
    ppObject_pp(PP, Object, _) :-
        Object:isEmpty(),
        !,
        PP:write("{}").

    ppObject_pp(PP, Object, NL) :-
        PP:write("{"),
        if NL = true then
            PP:start(ppStream::all, true),
            PP:nl
        end if,
        First = varM_boolean::new(true),
        foreach tuple(K, V) in Object do
            if true = First:value then
                First:setFalse()
            else
                S = if NL = true then ", \n" else ", " end if,
                PP:write(S)
            end if,
            PP:start(ppStream::allOrNone, true),
            PP:writef("%:", toString(K)),
            NewLine = if K in ["attrib_refs", "filter", "group_attribs"] then true else false end if,
            ppValue_pp(PP, V, NewLine),
            PP:stop()
        end foreach,
        if NL = true then
            PP:stop(),
            PP:write("\n")
        end if,
        PP:write("}").

clauses
    ppArray_pp(PP, [], _) :-
        !,
        PP:write("[]").

    ppArray_pp(PP, Array, NewLine) :-
        PP:start(ppStream::allOrNone, false),
        PP:write("["),
        PP:start(ppStream::all, true),
        if NewLine = true then
            PP:nl
        end if,
        First = varM_boolean::new(true),
        foreach V in Array do
            if true = First:value then
                First:setFalse()
            elseif NewLine = true then
                PP:write(", \n")
            else
                PP:write(", ")
            end if,
            ppValue_pp(PP, V, false)
        end foreach,
        PP:stop(),
        if NewLine = true then
            PP:write("\n")
        end if,
        PP:write("]"),
        PP:stop().

end implement aqlPrettyPrint
